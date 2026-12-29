export type NotificationLanguageCode = "en" | "it";

type NotificationMessages = {
  dateLocale: string;
  scheduledTitle: string;
  dueByDate: string;
  dueAtOdometer: string;
  scheduleFallback: string;
  detailPrefix: string;
  detailSuffix: string;
  detailSeparator: string;
  odometerTitle: string;
  odometerBody: string;
};

const messages: Record<NotificationLanguageCode, NotificationMessages> = {
  en: {
    dateLocale: "en-US",
    scheduledTitle: "Reminder due: {category}",
    dueByDate: "by {date}",
    dueAtOdometer: "at {odometer} km",
    scheduleFallback: "It is time to schedule this service.",
    detailPrefix: " (",
    detailSuffix: ")",
    detailSeparator: " / ",
    odometerTitle: "Update your odometer",
    odometerBody: "{vehicle} has not had a mileage update in over a week.",
  },
  it: {
    dateLocale: "it-IT",
    scheduledTitle: "Promemoria in scadenza: {category}",
    dueByDate: "entro il {date}",
    dueAtOdometer: "a {odometer} km",
    scheduleFallback: "È ora di programmare questo intervento.",
    detailPrefix: " (",
    detailSuffix: ")",
    detailSeparator: " / ",
    odometerTitle: "Aggiorna il chilometraggio",
    odometerBody:
      "Non aggiorni il chilometraggio di {vehicle} da più di una settimana.",
  },
};

export function scheduledReminderCopy(
  languageCode: NotificationLanguageCode,
  schedule: {
    category: string;
    note: string;
    dueDate: string | null;
    dueOdometer: number | null;
  },
): { title: string; body: string } {
  const translation = messages[languageCode];
  const thresholds = [
    ...(schedule.dueDate
      ? [
        interpolate(translation.dueByDate, {
          date: new Date(schedule.dueDate).toLocaleDateString(
            translation.dateLocale,
          ),
        }),
      ]
      : []),
    ...(schedule.dueOdometer !== null
      ? [
        interpolate(translation.dueAtOdometer, {
          odometer: schedule.dueOdometer,
        }),
      ]
      : []),
  ];
  const details = thresholds.length
    ? `${translation.detailPrefix}${
      thresholds.join(
        translation.detailSeparator,
      )
    }${translation.detailSuffix}`
    : "";
  const note = schedule.note.trim();

  return {
    title: interpolate(translation.scheduledTitle, {
      category: schedule.category,
    }),
    body: `${note || translation.scheduleFallback}${details}`,
  };
}

export function odometerReminderCopy(
  languageCode: NotificationLanguageCode,
  vehicleName: string,
): { title: string; body: string } {
  const translation = messages[languageCode];
  return {
    title: translation.odometerTitle,
    body: interpolate(translation.odometerBody, { vehicle: vehicleName }),
  };
}

function interpolate(
  template: string,
  values: Record<string, string | number>,
): string {
  return template.replace(/\{(\w+)\}/g, (placeholder, key: string) => {
    const value = values[key];
    if (value === undefined) {
      throw new Error(`Missing notification translation value: ${key}`);
    }
    return String(value);
  });
}
