// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get addFuelLog => 'Aggiungi rifornimento';

  @override
  String fuelLogTitle(String date, String litres) {
    return '$date · $litres L';
  }

  @override
  String fuelLogOdometer(int value) {
    return 'Chilometraggio: $value';
  }

  @override
  String get noFuelLogsYet => 'Nessun rifornimento registrato';

  @override
  String get addFuelFillUpHint =>
      'Aggiungi un rifornimento per iniziare a monitorare i consumi.';

  @override
  String get couldNotLoadFuelLogs => 'Impossibile caricare i rifornimenti.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String couldNotSaveFuelLog(String error) {
    return 'Impossibile salvare il rifornimento: $error';
  }

  @override
  String get addFuelLogTitle => 'Aggiungi rifornimento';

  @override
  String get currentOdometer => 'Chilometraggio attuale';

  @override
  String get amountOfLitres => 'Quantità di litri';

  @override
  String get totalCost => 'Costo totale';

  @override
  String get currencyCode => 'Codice valuta';

  @override
  String get saveFuelLog => 'Salva rifornimento';

  @override
  String get enterValidNumber => 'Inserisci un numero valido.';

  @override
  String get enterValueGreaterThanZero =>
      'Inserisci un valore maggiore di zero.';

  @override
  String get enterNonNegativeValue => 'Inserisci un valore non negativo.';

  @override
  String get authenticationErrorTitle => 'Errore di autenticazione';

  @override
  String couldNotSignIn(String error) {
    return 'Impossibile accedere: $error';
  }

  @override
  String get signedInSuccessfully => 'Accesso eseguito correttamente.';

  @override
  String get signInTitle => 'Accedi';

  @override
  String get welcomeBack => 'Bentornato';

  @override
  String get username => 'Nome utente';

  @override
  String get enterUsername => 'Inserisci il nome utente.';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Inserisci la password.';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get onboardingTitle => 'La tua auto, sotto controllo';

  @override
  String get onboardingDescription =>
      'Tieni tutti i dettagli del veicolo, i rifornimenti e la cronologia della manutenzione in un unico posto.';

  @override
  String get logIn => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get createAccountTitle => 'Crea account';

  @override
  String get createYourAccount => 'Crea il tuo account';

  @override
  String get email => 'Email';

  @override
  String get enterEmail => 'Inserisci il tuo indirizzo email.';

  @override
  String get registrationToken => 'Token di registrazione';

  @override
  String get enterRegistrationToken => 'Inserisci un token di registrazione.';

  @override
  String get invalidRegistrationToken => 'Token di registrazione non valido.';

  @override
  String get confirmPassword => 'Conferma password';

  @override
  String get confirmYourPassword => 'Conferma la password.';

  @override
  String get passwordsDoNotMatch => 'Le password non corrispondono.';

  @override
  String get accountCreatedMessage => 'Account creato. Ora puoi accedere.';

  @override
  String couldNotCreateAccount(String error) {
    return 'Impossibile creare l\'account: $error';
  }

  @override
  String get profileTitle => 'Profilo';

  @override
  String get defaultCurrencySaved => 'Valuta predefinita salvata.';

  @override
  String couldNotSaveCurrency(String error) {
    return 'Impossibile salvare la valuta: $error';
  }

  @override
  String couldNotLogOut(String error) {
    return 'Impossibile uscire: $error';
  }

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get accountDeletionUnavailable =>
      'L\'eliminazione dell\'account non è ancora disponibile perché richiede un servizio sicuro lato server. Nessun dato dell\'account verrà eliminato.';

  @override
  String get close => 'Chiudi';

  @override
  String get settings => 'Impostazioni';

  @override
  String get appLanguage => 'Lingua dell\'app';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get appearance => 'Aspetto';

  @override
  String get themeModeLabel => 'Tema';

  @override
  String get themeModeDescription =>
      'Scegli l\'aspetto di RoadWorth su questo dispositivo.';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get themeModeLight => 'Chiaro';

  @override
  String get themeModeDark => 'Scuro';

  @override
  String couldNotSaveThemeMode(String error) {
    return 'Impossibile salvare la preferenza del tema: $error';
  }

  @override
  String get defaultCurrency => 'Valuta predefinita';

  @override
  String get defaultCurrencyHint => 'Scegli la valuta preferita.';

  @override
  String get saveCurrency => 'Salva valuta';

  @override
  String get loggingOut => 'Disconnessione in corso...';

  @override
  String get logOut => 'Esci';

  @override
  String get vehiclesTitle => 'Veicoli';

  @override
  String get schedulesTitle => 'Programmi';

  @override
  String get refreshSchedules => 'Aggiorna programmi';

  @override
  String get profileTooltip => 'Profilo';

  @override
  String get refreshVehicles => 'Aggiorna veicoli';

  @override
  String get notificationsTitle => 'Notifiche';

  @override
  String get refreshNotifications => 'Aggiorna notifiche';

  @override
  String get noNotifications => 'Nessuna notifica';

  @override
  String get notificationsEmptyHint =>
      'Qui appariranno i promemoria programmati e di chilometraggio.';

  @override
  String get couldNotLoadNotifications => 'Impossibile caricare le notifiche.';

  @override
  String notificationActionFailed(String error) {
    return 'Impossibile aprire la notifica: $error';
  }

  @override
  String notificationMaintenanceTitle(String category) {
    return 'Promemoria in scadenza: $category';
  }

  @override
  String notificationMaintenanceBody(String vehicle) {
    return 'Veicolo: $vehicle';
  }

  @override
  String get notificationOdometerTitle => 'Aggiorna il chilometraggio';

  @override
  String notificationOdometerBody(String vehicle) {
    return 'Non aggiorni il chilometraggio di $vehicle da più di una settimana.';
  }

  @override
  String get addVehicle => 'Aggiungi veicolo';

  @override
  String couldNotSaveVehicle(String error) {
    return 'Impossibile salvare il veicolo: $error';
  }

  @override
  String get make => 'Marca';

  @override
  String get model => 'Modello';

  @override
  String get year => 'Anno';

  @override
  String get plate => 'Targa';

  @override
  String get vin => 'VIN';

  @override
  String get startingOdometer => 'Chilometraggio iniziale';

  @override
  String get nicknameOptional => 'Soprannome (facoltativo)';

  @override
  String get saveVehicle => 'Salva veicolo';

  @override
  String get thisFieldIsRequired => 'Questo campo è obbligatorio.';

  @override
  String get enterWholeNumber => 'Inserisci un numero intero.';

  @override
  String enterFieldValue(String field) {
    return 'Inserisci $field.';
  }

  @override
  String get noVehiclesYet => 'Nessun veicolo';

  @override
  String get vehiclesEmptyHint => 'I tuoi veicoli appariranno qui.';

  @override
  String get couldNotLoadVehicles => 'Impossibile caricare i veicoli.';

  @override
  String vehicleListSubtitle(int year, String plate, int odometer) {
    return '$year · $plate\nChilometraggio iniziale: $odometer';
  }

  @override
  String get vehicleDetails => 'Dettagli del veicolo';

  @override
  String get vehicleNotFound => 'Veicolo non trovato.';

  @override
  String get couldNotLoadVehicleDetails =>
      'Impossibile caricare i dettagli del veicolo.';

  @override
  String get vehicleTab => 'Veicolo';

  @override
  String get fuelLogsTab => 'Rifornimenti';

  @override
  String get maintenanceTab => 'Manutenzione';

  @override
  String get timelineTab => 'Attività';

  @override
  String get couldNotLoadVehicleTimeline =>
      'Impossibile caricare le attività del veicolo.';

  @override
  String get addOdometerLog => 'Aggiungi rilevazione del chilometraggio';

  @override
  String couldNotSaveOdometerLog(String error) {
    return 'Impossibile salvare la rilevazione del chilometraggio: $error';
  }

  @override
  String get odometerValue => 'Chilometraggio';

  @override
  String get enterOdometerValue => 'Inserisci il chilometraggio.';

  @override
  String get saveOdometerLog => 'Salva rilevazione';

  @override
  String get fuelStatistics => 'Statistiche sui consumi';

  @override
  String get timelineDateRange => 'Intervallo di date';

  @override
  String get timelineLast30Days => 'Ultimi 30 giorni';

  @override
  String get timelineLast90Days => 'Ultimi 90 giorni';

  @override
  String get timelineLastYear => 'Ultimi 12 mesi';

  @override
  String get timelineAllTime => 'Sempre';

  @override
  String get timelineActivityTypes => 'Tipi di attività';

  @override
  String get timelineSearch => 'Cerca attività';

  @override
  String get timelineSearchHint => 'Cerca note, categorie o documenti';

  @override
  String get timelineFuelFilter => 'Carburante';

  @override
  String get timelineOdometerFilter => 'Chilometraggio';

  @override
  String get timelineMaintenanceFilter => 'Manutenzione';

  @override
  String get timelineReminderFilter => 'Promemoria';

  @override
  String get timelineDocumentFilter => 'Documenti';

  @override
  String get timelineNoActivity => 'Nessuna attività per i filtri selezionati.';

  @override
  String get timelineFuelEntry => 'Rifornimento';

  @override
  String get timelineOdometerEntry => 'Aggiornamento chilometraggio';

  @override
  String timelineReminderEntry(String category) {
    return 'Promemoria: $category';
  }

  @override
  String timelineDocumentSubtitle(String category) {
    return 'Documento per $category';
  }

  @override
  String timelineFuelDetails(String litres, String cost, int odometer) {
    return '$litres L · $cost · Chilometraggio: $odometer km';
  }

  @override
  String timelineOdometerDetails(int value) {
    return '$value km';
  }

  @override
  String timelineMaintenanceDetails(String note, String cost) {
    return '$note · $cost';
  }

  @override
  String timelineScheduleDetails(String date, String odometer) {
    return 'Scadenza: $date · Chilometraggio: $odometer';
  }

  @override
  String get totalFuelUsed => 'Carburante totale utilizzato';

  @override
  String litresValue(String value) {
    return '$value L';
  }

  @override
  String get fuelConsumption => 'Consumo di carburante';

  @override
  String litresPerKilometerValue(String value) {
    return '$value L/km';
  }

  @override
  String get fuelEfficiency => 'Efficienza dei consumi';

  @override
  String kilometersPerLitreValue(String value) {
    return '$value km/L';
  }

  @override
  String get fuelCostPerKilometer => 'Costo del carburante per km';

  @override
  String get notAvailable => 'Non disponibile';

  @override
  String get addMaintenanceRecord => 'Aggiungi intervento di manutenzione';

  @override
  String maintenanceHistorySubtitle(String date, String note) {
    return '$date · $note';
  }

  @override
  String get noMaintenanceRecordsYet => 'Nessun intervento di manutenzione';

  @override
  String get maintenanceEmptyHint =>
      'Aggiungi un intervento per tenere traccia della manutenzione del veicolo.';

  @override
  String get couldNotLoadMaintenanceHistory =>
      'Impossibile caricare la cronologia della manutenzione.';

  @override
  String couldNotSaveMaintenanceRecord(String error) {
    return 'Impossibile salvare l\'intervento di manutenzione: $error';
  }

  @override
  String get category => 'Categoria';

  @override
  String get note => 'Nota';

  @override
  String get cost => 'Costo';

  @override
  String get saveMaintenanceRecord => 'Salva intervento';

  @override
  String get enterCategory => 'Inserisci una categoria.';

  @override
  String get enterNote => 'Inserisci una nota.';

  @override
  String get enterValidCost => 'Inserisci un costo valido.';

  @override
  String get enterNonNegativeCost => 'Inserisci un costo non negativo.';

  @override
  String get date => 'Data';

  @override
  String get attachments => 'Allegati';

  @override
  String get noAttachments => 'Nessun allegato';

  @override
  String get addMaintenanceDocument => 'Aggiungi documento';

  @override
  String get chooseAnotherDocument => 'Scegli un altro file';

  @override
  String get retryDocumentUpload => 'Riprova caricamento';

  @override
  String get deleteMaintenanceDocument => 'Elimina documento';

  @override
  String get uploadingMaintenanceDocument => 'Caricamento documento...';

  @override
  String get maintenanceDocumentsPrivate =>
      'PDF e immagini fino a 50 MB. I documenti sono archiviati in modo privato.';

  @override
  String maintenanceDocumentSize(String value) {
    return '$value KB';
  }

  @override
  String get couldNotLoadMaintenanceDocuments =>
      'Impossibile caricare i documenti.';

  @override
  String couldNotUploadMaintenanceDocument(String error) {
    return 'Impossibile caricare il documento: $error';
  }

  @override
  String couldNotDeleteMaintenanceDocument(String error) {
    return 'Impossibile eliminare il documento: $error';
  }

  @override
  String couldNotOpenMaintenanceDocument(String error) {
    return 'Impossibile aprire il documento: $error';
  }

  @override
  String get maintenanceDocumentTooLarge =>
      'Il file selezionato è vuoto o supera i 50 MB.';

  @override
  String get maintenanceDocumentUnavailable =>
      'Impossibile leggere il file selezionato.';

  @override
  String get maintenanceDocumentUnsupportedType =>
      'Scegli un file PDF, JPG, PNG o WebP.';

  @override
  String confirmDeleteMaintenanceDocument(String fileName) {
    return 'Eliminare $fileName?';
  }

  @override
  String get maintenanceSchedulesTab => 'Programmi';

  @override
  String get maintenanceHistoryTab => 'Cronologia';

  @override
  String get addMaintenanceSchedule => 'Aggiungi programma';

  @override
  String get editMaintenanceSchedule => 'Modifica programma';

  @override
  String get deleteMaintenanceSchedule => 'Elimina programma';

  @override
  String deleteMaintenanceSchedulePrompt(String category) {
    return 'Eliminare il programma per $category?';
  }

  @override
  String get noMaintenanceSchedules => 'Nessun programma';

  @override
  String get maintenanceScheduleHint =>
      'Programma manutenzione, bollo, assicurazione e altri promemoria per il veicolo.';

  @override
  String get scheduleVehicle => 'Veicolo';

  @override
  String get scheduleType => 'Tipo di promemoria';

  @override
  String get scheduleName => 'Titolo del promemoria';

  @override
  String get scheduleTypeMaintenance => 'Manutenzione';

  @override
  String get scheduleTypeVehicleTax => 'Bollo auto';

  @override
  String get scheduleTypeInsurance => 'Assicurazione';

  @override
  String get scheduleTypeCustom => 'Altro';

  @override
  String get scheduleRepeatMonths => 'Ripeti ogni (mesi)';

  @override
  String get scheduleNeedsVehicle => 'Seleziona un veicolo per il programma.';

  @override
  String get scheduleNeedsDueDate =>
      'Imposta una data di scadenza per questo promemoria.';

  @override
  String scheduleCompletionPrompt(String category) {
    return 'Segnare $category come completato?';
  }

  @override
  String get maintenanceDueDate => 'Data prevista';

  @override
  String get maintenanceDueOdometer => 'Chilometraggio previsto (km)';

  @override
  String get noDueDate => 'Non impostata';

  @override
  String get clearDate => 'Rimuovi data';

  @override
  String get maintenanceRepeatHint =>
      'Lascia vuoti gli intervalli per un promemoria singolo. Bollo e assicurazione vengono impostati annualmente.';

  @override
  String get maintenanceRepeatDays => 'Ripeti ogni (giorni)';

  @override
  String get maintenanceRepeatOdometer => 'Ripeti ogni (km)';

  @override
  String get maintenanceScheduleNeedsThreshold =>
      'Imposta una data, un chilometraggio o entrambi.';

  @override
  String get maintenanceRepeatNeedsDate =>
      'La ripetizione per giorni richiede una data prevista.';

  @override
  String get maintenanceRepeatNeedsOdometer =>
      'La ripetizione per chilometraggio richiede un valore previsto.';

  @override
  String get saveMaintenanceSchedule => 'Salva programma';

  @override
  String get maintenanceDue => 'Scaduta';

  @override
  String get maintenanceScheduled => 'Programmata';

  @override
  String get maintenanceCompleted => 'Completata';

  @override
  String get recurringMaintenance => 'Ricorrente';

  @override
  String get completeMaintenance => 'Segna come completata';

  @override
  String get couldNotLoadMaintenanceSchedules =>
      'Impossibile caricare i programmi.';

  @override
  String maintenanceScheduleActionFailed(String error) {
    return 'Impossibile aggiornare il programma: $error';
  }

  @override
  String get webPushNotificationsTitle => 'Notifiche del browser';

  @override
  String get webPushNotificationsDescription =>
      'Ricevi promemoria di manutenzione anche quando questa scheda è chiusa.';

  @override
  String get enableWebPushNotifications => 'Attiva notifiche';

  @override
  String get disableWebPushNotifications => 'Disattiva notifiche';

  @override
  String get webPushEnabled => 'Notifiche del browser attivate.';

  @override
  String get webPushDisabled => 'Notifiche del browser disattivate.';

  @override
  String webPushActionFailed(String error) {
    return 'Impossibile aggiornare le notifiche del browser: $error';
  }

  @override
  String get dataExportTitle => 'Esporta i tuoi dati';

  @override
  String get dataExportDescription =>
      'Scarica i dati dei veicoli in formato JSON o CSV. I file dei documenti non sono inclusi.';

  @override
  String get exportDataJson => 'Esporta JSON';

  @override
  String get exportDataCsv => 'Esporta CSV';

  @override
  String get exportDataDialogTitle => 'Salva l\'esportazione RoadWorth';

  @override
  String get exportingData => 'Preparazione dell\'esportazione...';

  @override
  String get dataExportSaved => 'Esportazione dei dati salvata.';

  @override
  String couldNotExportData(String error) {
    return 'Impossibile esportare i dati: $error';
  }
}
