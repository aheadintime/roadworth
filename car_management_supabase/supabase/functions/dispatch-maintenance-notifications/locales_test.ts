import { odometerReminderCopy, scheduledReminderCopy } from "./locales.ts";

Deno.test("localizes scheduled reminder titles and thresholds", () => {
  const schedule = {
    category: "Annual road tax",
    note: "",
    dueDate: "2027-01-02T00:00:00.000Z",
    dueOdometer: 25000,
  };

  const english = scheduledReminderCopy("en", schedule);
  const italian = scheduledReminderCopy("it", schedule);

  if (english.title !== "Reminder due: Annual road tax") {
    throw new Error(`Unexpected English title: ${english.title}`);
  }
  if (!english.body.startsWith("It is time to schedule this service. (by ")) {
    throw new Error(`Unexpected English body: ${english.body}`);
  }
  if (!english.body.endsWith(" / at 25000 km)")) {
    throw new Error(`Unexpected English odometer text: ${english.body}`);
  }
  if (italian.title !== "Promemoria in scadenza: Annual road tax") {
    throw new Error(`Unexpected Italian title: ${italian.title}`);
  }
  if (
    !italian.body.startsWith(
      "È ora di programmare questo intervento. (entro il ",
    )
  ) {
    throw new Error(`Unexpected Italian body: ${italian.body}`);
  }
  if (!italian.body.endsWith(" / a 25000 km)")) {
    throw new Error(`Unexpected Italian odometer text: ${italian.body}`);
  }
});

Deno.test("localizes odometer reminder copy and vehicle placeholder", () => {
  const english = odometerReminderCopy("en", "Comet");
  const italian = odometerReminderCopy("it", "Comet");

  if (
    english.title !== "Update your odometer" ||
    english.body !== "Comet has not had a mileage update in over a week."
  ) {
    throw new Error(
      `Unexpected English odometer copy: ${JSON.stringify(english)}`,
    );
  }
  if (
    italian.title !== "Aggiorna il chilometraggio" ||
    italian.body !==
      "Non aggiorni il chilometraggio di Comet da più di una settimana."
  ) {
    throw new Error(
      `Unexpected Italian odometer copy: ${JSON.stringify(italian)}`,
    );
  }
});
