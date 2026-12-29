// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addFuelLog => 'Add fuel log';

  @override
  String fuelLogTitle(String date, String litres) {
    return '$date · $litres L';
  }

  @override
  String fuelLogOdometer(int value) {
    return 'Odometer: $value';
  }

  @override
  String get noFuelLogsYet => 'No fuel logs yet';

  @override
  String get addFuelFillUpHint => 'Add a fill-up to start tracking fuel usage.';

  @override
  String get couldNotLoadFuelLogs => 'Could not load fuel logs.';

  @override
  String get tryAgain => 'Try again';

  @override
  String couldNotSaveFuelLog(String error) {
    return 'Could not save fuel log: $error';
  }

  @override
  String get addFuelLogTitle => 'Add fuel log';

  @override
  String get currentOdometer => 'Current odometer';

  @override
  String get amountOfLitres => 'Amount of litres';

  @override
  String get totalCost => 'Total cost';

  @override
  String get currencyCode => 'Currency code';

  @override
  String get saveFuelLog => 'Save fuel log';

  @override
  String get enterValidNumber => 'Enter a valid number.';

  @override
  String get enterValueGreaterThanZero => 'Enter a value greater than zero.';

  @override
  String get enterNonNegativeValue => 'Enter a non-negative value.';

  @override
  String get authenticationErrorTitle => 'Authentication error';

  @override
  String couldNotSignIn(String error) {
    return 'Could not sign in: $error';
  }

  @override
  String get signedInSuccessfully => 'Signed in successfully.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get username => 'Username';

  @override
  String get enterUsername => 'Enter your username.';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Enter your password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get onboardingTitle => 'Your car, under control';

  @override
  String get onboardingDescription =>
      'Keep your vehicle details, fuel logs, and maintenance history together in one place.';

  @override
  String get logIn => 'Log in';

  @override
  String get createAccount => 'Create account';

  @override
  String get createAccountTitle => 'Create account';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get email => 'Email';

  @override
  String get enterEmail => 'Enter your email.';

  @override
  String get registrationToken => 'Registration token';

  @override
  String get enterRegistrationToken => 'Enter a registration token.';

  @override
  String get invalidRegistrationToken => 'Invalid registration token.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmYourPassword => 'Confirm your password.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get accountCreatedMessage => 'Account created. You can now sign in.';

  @override
  String couldNotCreateAccount(String error) {
    return 'Could not create account: $error';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get defaultCurrencySaved => 'Default currency saved.';

  @override
  String couldNotSaveCurrency(String error) {
    return 'Could not save currency: $error';
  }

  @override
  String couldNotLogOut(String error) {
    return 'Could not log out: $error';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get accountDeletionUnavailable =>
      'Account deletion is not available yet because it requires a secure server-side service. No account data will be deleted.';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get appLanguage => 'App language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeModeLabel => 'Theme';

  @override
  String get themeModeDescription =>
      'Choose how RoadWorth looks on this device.';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String couldNotSaveThemeMode(String error) {
    return 'Could not save theme preference: $error';
  }

  @override
  String get defaultCurrency => 'Default currency';

  @override
  String get defaultCurrencyHint => 'Choose your preferred currency.';

  @override
  String get saveCurrency => 'Save currency';

  @override
  String get loggingOut => 'Logging out...';

  @override
  String get logOut => 'Log out';

  @override
  String get vehiclesTitle => 'Vehicles';

  @override
  String get schedulesTitle => 'Schedules';

  @override
  String get refreshSchedules => 'Refresh schedules';

  @override
  String get profileTooltip => 'Profile';

  @override
  String get refreshVehicles => 'Refresh vehicles';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get refreshNotifications => 'Refresh notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get notificationsEmptyHint =>
      'Scheduled and mileage reminders will appear here.';

  @override
  String get couldNotLoadNotifications => 'Could not load notifications.';

  @override
  String notificationActionFailed(String error) {
    return 'Could not open notification: $error';
  }

  @override
  String notificationMaintenanceTitle(String category) {
    return 'Reminder due: $category';
  }

  @override
  String notificationMaintenanceBody(String vehicle) {
    return 'Vehicle: $vehicle';
  }

  @override
  String get notificationOdometerTitle => 'Update your odometer';

  @override
  String notificationOdometerBody(String vehicle) {
    return '$vehicle has not had a mileage update in over a week.';
  }

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String couldNotSaveVehicle(String error) {
    return 'Could not save vehicle: $error';
  }

  @override
  String get make => 'Make';

  @override
  String get model => 'Model';

  @override
  String get year => 'Year';

  @override
  String get plate => 'Plate';

  @override
  String get vin => 'VIN';

  @override
  String get startingOdometer => 'Starting odometer';

  @override
  String get nicknameOptional => 'Nickname (optional)';

  @override
  String get saveVehicle => 'Save vehicle';

  @override
  String get thisFieldIsRequired => 'This field is required.';

  @override
  String get enterWholeNumber => 'Enter a whole number.';

  @override
  String enterFieldValue(String field) {
    return 'Enter $field.';
  }

  @override
  String get noVehiclesYet => 'No vehicles yet';

  @override
  String get vehiclesEmptyHint => 'Your vehicles will appear here.';

  @override
  String get couldNotLoadVehicles => 'Could not load vehicles.';

  @override
  String vehicleListSubtitle(int year, String plate, int odometer) {
    return '$year · $plate\nStarting odometer: $odometer';
  }

  @override
  String get vehicleDetails => 'Vehicle details';

  @override
  String get vehicleNotFound => 'Vehicle not found.';

  @override
  String get couldNotLoadVehicleDetails => 'Could not load vehicle details.';

  @override
  String get vehicleTab => 'Vehicle';

  @override
  String get fuelLogsTab => 'Fuel logs';

  @override
  String get maintenanceTab => 'Maintenance';

  @override
  String get timelineTab => 'Activity';

  @override
  String get couldNotLoadVehicleTimeline => 'Could not load vehicle activity.';

  @override
  String get addOdometerLog => 'Add odometer log';

  @override
  String couldNotSaveOdometerLog(String error) {
    return 'Could not save odometer log: $error';
  }

  @override
  String get odometerValue => 'Odometer value';

  @override
  String get enterOdometerValue => 'Enter an odometer value.';

  @override
  String get saveOdometerLog => 'Save odometer log';

  @override
  String get fuelStatistics => 'Fuel statistics';

  @override
  String get timelineDateRange => 'Date range';

  @override
  String get timelineLast30Days => 'Last 30 days';

  @override
  String get timelineLast90Days => 'Last 90 days';

  @override
  String get timelineLastYear => 'Last 12 months';

  @override
  String get timelineAllTime => 'All time';

  @override
  String get timelineActivityTypes => 'Activity types';

  @override
  String get timelineSearch => 'Search activity';

  @override
  String get timelineSearchHint => 'Search notes, categories, or documents';

  @override
  String get timelineFuelFilter => 'Fuel';

  @override
  String get timelineOdometerFilter => 'Odometer';

  @override
  String get timelineMaintenanceFilter => 'Maintenance';

  @override
  String get timelineReminderFilter => 'Reminders';

  @override
  String get timelineDocumentFilter => 'Documents';

  @override
  String get timelineNoActivity => 'No activity for the selected filters.';

  @override
  String get timelineFuelEntry => 'Fuel log';

  @override
  String get timelineOdometerEntry => 'Odometer update';

  @override
  String timelineReminderEntry(String category) {
    return 'Reminder: $category';
  }

  @override
  String timelineDocumentSubtitle(String category) {
    return 'Document for $category';
  }

  @override
  String timelineFuelDetails(String litres, String cost, int odometer) {
    return '$litres L · $cost · Odometer: $odometer km';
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
    return 'Due: $date · Odometer: $odometer';
  }

  @override
  String get totalFuelUsed => 'Total fuel used';

  @override
  String litresValue(String value) {
    return '$value L';
  }

  @override
  String get fuelConsumption => 'Fuel consumption';

  @override
  String litresPerKilometerValue(String value) {
    return '$value L/km';
  }

  @override
  String get fuelEfficiency => 'Fuel efficiency';

  @override
  String kilometersPerLitreValue(String value) {
    return '$value km/L';
  }

  @override
  String get fuelCostPerKilometer => 'Fuel cost per km';

  @override
  String get notAvailable => 'Not available';

  @override
  String get addMaintenanceRecord => 'Add maintenance record';

  @override
  String maintenanceHistorySubtitle(String date, String note) {
    return '$date · $note';
  }

  @override
  String get noMaintenanceRecordsYet => 'No maintenance records yet';

  @override
  String get maintenanceEmptyHint =>
      'Add a record to keep track of vehicle maintenance.';

  @override
  String get couldNotLoadMaintenanceHistory =>
      'Could not load maintenance history.';

  @override
  String couldNotSaveMaintenanceRecord(String error) {
    return 'Could not save maintenance record: $error';
  }

  @override
  String get category => 'Category';

  @override
  String get note => 'Note';

  @override
  String get cost => 'Cost';

  @override
  String get saveMaintenanceRecord => 'Save maintenance record';

  @override
  String get enterCategory => 'Enter a category.';

  @override
  String get enterNote => 'Enter a note.';

  @override
  String get enterValidCost => 'Enter a valid cost.';

  @override
  String get enterNonNegativeCost => 'Enter a non-negative cost.';

  @override
  String get date => 'Date';

  @override
  String get attachments => 'Attachments';

  @override
  String get noAttachments => 'No attachments';

  @override
  String get addMaintenanceDocument => 'Add document';

  @override
  String get chooseAnotherDocument => 'Choose another file';

  @override
  String get retryDocumentUpload => 'Retry upload';

  @override
  String get deleteMaintenanceDocument => 'Delete document';

  @override
  String get uploadingMaintenanceDocument => 'Uploading document...';

  @override
  String get maintenanceDocumentsPrivate =>
      'PDF and image files up to 50 MB. Documents are stored privately.';

  @override
  String maintenanceDocumentSize(String value) {
    return '$value KB';
  }

  @override
  String get couldNotLoadMaintenanceDocuments => 'Could not load documents.';

  @override
  String couldNotUploadMaintenanceDocument(String error) {
    return 'Could not upload document: $error';
  }

  @override
  String couldNotDeleteMaintenanceDocument(String error) {
    return 'Could not delete document: $error';
  }

  @override
  String couldNotOpenMaintenanceDocument(String error) {
    return 'Could not open document: $error';
  }

  @override
  String get maintenanceDocumentTooLarge =>
      'The selected file is empty or larger than 50 MB.';

  @override
  String get maintenanceDocumentUnavailable =>
      'The selected file could not be read.';

  @override
  String get maintenanceDocumentUnsupportedType =>
      'Choose a PDF, JPG, PNG, or WebP file.';

  @override
  String confirmDeleteMaintenanceDocument(String fileName) {
    return 'Delete $fileName?';
  }

  @override
  String get maintenanceSchedulesTab => 'Schedules';

  @override
  String get maintenanceHistoryTab => 'History';

  @override
  String get addMaintenanceSchedule => 'Add schedule';

  @override
  String get editMaintenanceSchedule => 'Edit schedule';

  @override
  String get deleteMaintenanceSchedule => 'Delete schedule';

  @override
  String deleteMaintenanceSchedulePrompt(String category) {
    return 'Delete the schedule for $category?';
  }

  @override
  String get noMaintenanceSchedules => 'No schedules yet';

  @override
  String get maintenanceScheduleHint =>
      'Schedule maintenance, tax, insurance, and other vehicle reminders.';

  @override
  String get scheduleVehicle => 'Vehicle';

  @override
  String get scheduleType => 'Reminder type';

  @override
  String get scheduleName => 'Reminder title';

  @override
  String get scheduleTypeMaintenance => 'Maintenance';

  @override
  String get scheduleTypeVehicleTax => 'Vehicle tax';

  @override
  String get scheduleTypeInsurance => 'Insurance';

  @override
  String get scheduleTypeCustom => 'Other';

  @override
  String get scheduleRepeatMonths => 'Repeat every (months)';

  @override
  String get scheduleNeedsVehicle => 'Select a vehicle for this schedule.';

  @override
  String get scheduleNeedsDueDate => 'Set a due date for this reminder.';

  @override
  String scheduleCompletionPrompt(String category) {
    return 'Mark $category as completed?';
  }

  @override
  String get maintenanceDueDate => 'Due date';

  @override
  String get maintenanceDueOdometer => 'Due odometer (km)';

  @override
  String get noDueDate => 'Not set';

  @override
  String get clearDate => 'Clear date';

  @override
  String get maintenanceRepeatHint =>
      'Leave repeat intervals blank for a one-time reminder. Tax and insurance default to annual.';

  @override
  String get maintenanceRepeatDays => 'Repeat every (days)';

  @override
  String get maintenanceRepeatOdometer => 'Repeat every (km)';

  @override
  String get maintenanceScheduleNeedsThreshold =>
      'Set a due date, odometer value, or both.';

  @override
  String get maintenanceRepeatNeedsDate =>
      'A repeat-by-days interval requires a due date.';

  @override
  String get maintenanceRepeatNeedsOdometer =>
      'A repeat-by-odometer interval requires a due odometer.';

  @override
  String get saveMaintenanceSchedule => 'Save schedule';

  @override
  String get maintenanceDue => 'Due';

  @override
  String get maintenanceScheduled => 'Scheduled';

  @override
  String get maintenanceCompleted => 'Completed';

  @override
  String get recurringMaintenance => 'Recurring';

  @override
  String get completeMaintenance => 'Mark complete';

  @override
  String get couldNotLoadMaintenanceSchedules => 'Could not load schedules.';

  @override
  String maintenanceScheduleActionFailed(String error) {
    return 'Could not update schedule: $error';
  }

  @override
  String get webPushNotificationsTitle => 'Browser notifications';

  @override
  String get webPushNotificationsDescription =>
      'Get maintenance reminders even when this tab is closed.';

  @override
  String get enableWebPushNotifications => 'Enable notifications';

  @override
  String get disableWebPushNotifications => 'Disable notifications';

  @override
  String get webPushEnabled => 'Browser notifications enabled.';

  @override
  String get webPushDisabled => 'Browser notifications disabled.';

  @override
  String webPushActionFailed(String error) {
    return 'Could not update browser notifications: $error';
  }

  @override
  String get dataExportTitle => 'Export your data';

  @override
  String get dataExportDescription =>
      'Download your vehicle records as JSON or CSV. Document files are not included.';

  @override
  String get exportDataJson => 'Export JSON';

  @override
  String get exportDataCsv => 'Export CSV';

  @override
  String get exportDataDialogTitle => 'Save RoadWorth data export';

  @override
  String get exportingData => 'Preparing export...';

  @override
  String get dataExportSaved => 'Data export saved.';

  @override
  String couldNotExportData(String error) {
    return 'Could not export data: $error';
  }
}
