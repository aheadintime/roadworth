import { createClient } from "npm:@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

type VehicleRow = {
  id: string;
  owner_id: string;
  nickname: string;
  make: string;
  model: string;
  starting_odometer: number;
  created_at: string;
};

type ReadingRow = {
  vehicle_id: string;
  date: string;
  created_at: string;
  value: number;
};

type ScheduleRow = {
  id: string;
  owner_id: string;
  vehicle_id: string;
  category: string;
  note: string;
  due_date: string | null;
  due_odometer: number | null;
};

type SubscriptionRow = {
  endpoint: string;
  p256dh: string;
  auth: string;
  language_code: "en" | "it";
};

type PushPayload = {
  title: string;
  body: string;
  tag: string;
  url: string;
};

const supabaseUrl = requiredEnv("SUPABASE_URL");
const serviceRoleKey = requiredEnv("SUPABASE_SERVICE_ROLE_KEY");
const vapidPublicKey = requiredEnv("VAPID_PUBLIC_KEY");
const vapidPrivateKey = requiredEnv("VAPID_PRIVATE_KEY");
const vapidSubject = requiredEnv("VAPID_SUBJECT");
const supabase = createClient(supabaseUrl, serviceRoleKey);

webpush.setVapidDetails(vapidSubject, vapidPublicKey, vapidPrivateKey);

const sevenDaysMs = 7 * 24 * 60 * 60 * 1000;

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return new Response("Method not allowed.", { status: 405 });
  }
  if (!isServiceRoleRequest(request)) {
    return new Response("Unauthorized.", { status: 401 });
  }

  try {
    const now = new Date();
    const [vehiclesResult, schedulesResult, odometerResult, fuelResult] =
      await Promise.all([
        supabase
          .from("vehicles")
          .select(
            "id,owner_id,nickname,make,model,starting_odometer,created_at",
          ),
        supabase
          .from("maintenance_schedules")
          .select(
            "id,owner_id,vehicle_id,category,note,due_date,due_odometer",
          )
          .eq("is_active", true),
        supabase
          .from("odometer_logs")
          .select("vehicle_id,date,created_at,odometer_value"),
        supabase
          .from("fuel_logs")
          .select("vehicle_id,date,created_at,current_odometer_value"),
      ]);

    for (
      const result of [
        vehiclesResult,
        schedulesResult,
        odometerResult,
        fuelResult,
      ]
    ) {
      if (result.error) {
        throw result.error;
      }
    }

    const vehicles = (vehiclesResult.data ?? []) as VehicleRow[];
    const schedules = (schedulesResult.data ?? []) as ScheduleRow[];
    const odometerReadings = (odometerResult.data ?? []).map((row) => ({
      ...row,
      value: row.odometer_value,
    })) as ReadingRow[];
    const fuelReadings = (fuelResult.data ?? []).map((row) => ({
      ...row,
      value: row.current_odometer_value,
    })) as ReadingRow[];
    const readingsByVehicle = groupReadings([
      ...odometerReadings,
      ...fuelReadings,
    ]);
    const vehiclesById = new Map(
      vehicles.map((vehicle) => [vehicle.id, vehicle]),
    );
    let sent = 0;

    for (const schedule of schedules) {
      const vehicle = vehiclesById.get(schedule.vehicle_id);
      if (!vehicle) {
        continue;
      }
      const readings = readingsByVehicle.get(vehicle.id) ?? [];
      const currentOdometer = readings.length
        ? readings[readings.length - 1].value
        : vehicle.starting_odometer;
      const dueByDate = schedule.due_date !== null &&
        new Date(schedule.due_date).getTime() <= now.getTime();
      const dueByOdometer = schedule.due_odometer !== null &&
        schedule.due_odometer <= currentOdometer;
      if (!dueByDate && !dueByOdometer) {
        continue;
      }

      const dedupeKey = `maintenance:${schedule.id}:` +
        `${schedule.due_date ?? ""}:${schedule.due_odometer ?? ""}`;
      const result = await deliverOnce({
        ownerId: schedule.owner_id,
        vehicleId: vehicle.id,
        scheduleId: schedule.id,
        type: "maintenance_due",
        dedupeKey,
        buildPayload: (languageCode) => ({
          title: languageCode === "it"
            ? `Promemoria in scadenza: ${schedule.category}`
            : `Reminder due: ${schedule.category}`,
          body: maintenanceBody(schedule, languageCode),
          tag: dedupeKey,
          url: appUrl(),
        }),
      });
      if (result) {
        sent++;
      }
    }

    for (const vehicle of vehicles) {
      const readings = readingsByVehicle.get(vehicle.id) ?? [];
      const latestReadingActivity = readings.reduce<number | null>(
        (latest, reading) => {
          const createdAt = new Date(reading.created_at).getTime();
          return latest === null ? createdAt : Math.max(latest, createdAt);
        },
        null,
      );
      const lastActivity = latestReadingActivity ??
        new Date(vehicle.created_at).getTime();
      const inactiveFor = now.getTime() - lastActivity;
      if (inactiveFor < sevenDaysMs) {
        continue;
      }

      const reminderWeek = Math.floor(
        (inactiveFor - sevenDaysMs) / sevenDaysMs,
      );
      const dedupeKey =
        `odometer:${vehicle.id}:${new Date(lastActivity).toISOString()}:` +
        `${reminderWeek}`;
      const vehicleName = vehicle.nickname.trim() ||
        `${vehicle.make} ${vehicle.model}`;
      const result = await deliverOnce({
        ownerId: vehicle.owner_id,
        vehicleId: vehicle.id,
        scheduleId: null,
        type: "odometer_inactive",
        dedupeKey,
        buildPayload: (languageCode) => ({
          title: languageCode === "it"
            ? "Aggiorna il chilometraggio"
            : "Update your odometer",
          body: languageCode === "it"
            ? `Non aggiorni il chilometraggio di ${vehicleName} da più di una settimana.`
            : `${vehicleName} has not had a mileage update in over a week.`,
          tag: dedupeKey,
          url: appUrl(),
        }),
      });
      if (result) {
        sent++;
      }
    }

    return Response.json({ checked: schedules.length + vehicles.length, sent });
  } catch (error) {
    console.error("Maintenance notification dispatch failed:", error);
    return Response.json(
      { error: "Maintenance notification dispatch failed." },
      { status: 500 },
    );
  }
});

function requiredEnv(name: string): string {
  const value = Deno.env.get(name);
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

function isServiceRoleRequest(request: Request): boolean {
  const authorization = request.headers.get("authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return false;
  }

  const tokenParts = authorization.slice("Bearer ".length).split(".");
  if (tokenParts.length !== 3 || !tokenParts[1]) {
    return false;
  }

  const payload = tokenParts[1].replace(/-/g, "+").replace(/_/g, "/");
  const paddedPayload = payload.padEnd(
    Math.ceil(payload.length / 4) * 4,
    "=",
  );
  let claims: unknown;
  try {
    // Supabase's gateway validates the signature when verify_jwt is enabled.
    claims = JSON.parse(atob(paddedPayload));
  } catch {
    return false;
  }

  return typeof claims === "object" &&
    claims !== null &&
    "role" in claims &&
    claims.role === "service_role";
}

function groupReadings(readings: ReadingRow[]) {
  const grouped = new Map<string, ReadingRow[]>();
  for (const reading of readings) {
    const current = grouped.get(reading.vehicle_id) ?? [];
    current.push(reading);
    grouped.set(reading.vehicle_id, current);
  }
  for (const values of grouped.values()) {
    values.sort((first, second) => {
      const dateOrder = new Date(first.date).getTime() -
        new Date(second.date).getTime();
      return dateOrder || first.value - second.value;
    });
  }
  return grouped;
}

function maintenanceBody(
  schedule: ScheduleRow,
  languageCode: SubscriptionRow["language_code"],
): string {
  const thresholds = [
    ...(schedule.due_date
      ? [
        languageCode === "it"
          ? `entro il ${
            new Date(schedule.due_date).toLocaleDateString("it-IT")
          }`
          : `by ${new Date(schedule.due_date).toLocaleDateString("en-US")}`,
      ]
      : []),
    ...(schedule.due_odometer !== null
      ? [
        languageCode === "it"
          ? `a ${schedule.due_odometer} km`
          : `at ${schedule.due_odometer} km`,
      ]
      : []),
  ];
  const details = thresholds.length ? ` (${thresholds.join(" / ")})` : "";
  const note = schedule.note.trim();
  return languageCode === "it"
    ? `${note || "È ora di programmare questo intervento."}${details}`
    : `${note || "It is time to schedule this service."}${details}`;
}

function appUrl(): string {
  return Deno.env.get("APP_URL") ?? "https://aheadintime.github.io/roadworth/";
}

async function deliverOnce({
  ownerId,
  vehicleId,
  scheduleId,
  type,
  dedupeKey,
  buildPayload,
}: {
  ownerId: string;
  vehicleId: string;
  scheduleId: string | null;
  type: "maintenance_due" | "odometer_inactive";
  dedupeKey: string;
  buildPayload: (languageCode: SubscriptionRow["language_code"]) => PushPayload;
}): Promise<boolean> {
  const { data: subscriptions, error: subscriptionError } = await supabase
    .from("web_push_subscriptions")
    .select("endpoint,p256dh,auth,language_code")
    .eq("owner_id", ownerId);
  if (subscriptionError) {
    throw subscriptionError;
  }
  if (!subscriptions?.length) {
    return false;
  }

  const { data: claimed, error: claimError } = await supabase.rpc(
    "claim_notification_delivery",
    {
      p_owner_id: ownerId,
      p_vehicle_id: vehicleId,
      p_schedule_id: scheduleId,
      p_notification_type: type,
      p_dedupe_key: dedupeKey,
    },
  );
  if (claimError) {
    throw claimError;
  }
  if (claimed !== true) {
    return false;
  }

  let delivered = false;
  let failed = false;
  for (const subscription of subscriptions as SubscriptionRow[]) {
    try {
      await webpush.sendNotification(
        {
          endpoint: subscription.endpoint,
          keys: { p256dh: subscription.p256dh, auth: subscription.auth },
        },
        JSON.stringify(buildPayload(subscription.language_code)),
      );
      delivered = true;
    } catch (error) {
      if (isExpiredSubscription(error)) {
        const { error: deleteError } = await supabase
          .from("web_push_subscriptions")
          .delete()
          .eq("endpoint", subscription.endpoint);
        if (deleteError) {
          throw deleteError;
        }
      } else {
        failed = true;
        console.error("Could not send maintenance push notification:", error);
      }
    }
  }

  const status = delivered && !failed ? "sent" : "failed";
  const { error: updateError } = await supabase
    .from("notification_deliveries")
    .update({
      status,
      sent_at: status === "sent" ? new Date().toISOString() : null,
    })
    .eq("owner_id", ownerId)
    .eq("dedupe_key", dedupeKey);
  if (updateError) {
    throw updateError;
  }
  return status === "sent";
}

function isExpiredSubscription(error: unknown): boolean {
  if (typeof error !== "object" || error === null || !("statusCode" in error)) {
    return false;
  }
  const statusCode = error.statusCode;
  return statusCode === 404 || statusCode === 410;
}
