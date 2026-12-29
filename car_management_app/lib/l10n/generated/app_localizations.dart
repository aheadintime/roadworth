import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @addFuelLog.
  ///
  /// In en, this message translates to:
  /// **'Add fuel log'**
  String get addFuelLog;

  /// No description provided for @fuelLogTitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · {litres} L'**
  String fuelLogTitle(String date, String litres);

  /// No description provided for @fuelLogOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer: {value}'**
  String fuelLogOdometer(int value);

  /// No description provided for @noFuelLogsYet.
  ///
  /// In en, this message translates to:
  /// **'No fuel logs yet'**
  String get noFuelLogsYet;

  /// No description provided for @addFuelFillUpHint.
  ///
  /// In en, this message translates to:
  /// **'Add a fill-up to start tracking fuel usage.'**
  String get addFuelFillUpHint;

  /// No description provided for @couldNotLoadFuelLogs.
  ///
  /// In en, this message translates to:
  /// **'Could not load fuel logs.'**
  String get couldNotLoadFuelLogs;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @couldNotSaveFuelLog.
  ///
  /// In en, this message translates to:
  /// **'Could not save fuel log: {error}'**
  String couldNotSaveFuelLog(String error);

  /// No description provided for @addFuelLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add fuel log'**
  String get addFuelLogTitle;

  /// No description provided for @currentOdometer.
  ///
  /// In en, this message translates to:
  /// **'Current odometer'**
  String get currentOdometer;

  /// No description provided for @amountOfLitres.
  ///
  /// In en, this message translates to:
  /// **'Amount of litres'**
  String get amountOfLitres;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCost;

  /// No description provided for @currencyCode.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get currencyCode;

  /// No description provided for @saveFuelLog.
  ///
  /// In en, this message translates to:
  /// **'Save fuel log'**
  String get saveFuelLog;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get enterValidNumber;

  /// No description provided for @enterValueGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a value greater than zero.'**
  String get enterValueGreaterThanZero;

  /// No description provided for @enterNonNegativeValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative value.'**
  String get enterNonNegativeValue;

  /// No description provided for @authenticationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Authentication error'**
  String get authenticationErrorTitle;

  /// No description provided for @couldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in: {error}'**
  String couldNotSignIn(String error);

  /// No description provided for @signedInSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully.'**
  String get signedInSuccessfully;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get enterUsername;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get enterPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your car, under control'**
  String get onboardingTitle;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep your vehicle details, fuel logs, and maintenance history together in one place.'**
  String get onboardingDescription;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountTitle;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get enterEmail;

  /// No description provided for @registrationToken.
  ///
  /// In en, this message translates to:
  /// **'Registration token'**
  String get registrationToken;

  /// No description provided for @enterRegistrationToken.
  ///
  /// In en, this message translates to:
  /// **'Enter a registration token.'**
  String get enterRegistrationToken;

  /// No description provided for @invalidRegistrationToken.
  ///
  /// In en, this message translates to:
  /// **'Invalid registration token.'**
  String get invalidRegistrationToken;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password.'**
  String get confirmYourPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @accountCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Account created. You can now sign in.'**
  String get accountCreatedMessage;

  /// No description provided for @couldNotCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not create account: {error}'**
  String couldNotCreateAccount(String error);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @defaultCurrencySaved.
  ///
  /// In en, this message translates to:
  /// **'Default currency saved.'**
  String get defaultCurrencySaved;

  /// No description provided for @couldNotSaveCurrency.
  ///
  /// In en, this message translates to:
  /// **'Could not save currency: {error}'**
  String couldNotSaveCurrency(String error);

  /// No description provided for @couldNotLogOut.
  ///
  /// In en, this message translates to:
  /// **'Could not log out: {error}'**
  String couldNotLogOut(String error);

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @accountDeletionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account deletion is not available yet because it requires a secure server-side service. No account data will be deleted.'**
  String get accountDeletionUnavailable;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeModeLabel;

  /// No description provided for @themeModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how RoadWorth looks on this device.'**
  String get themeModeDescription;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @couldNotSaveThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Could not save theme preference: {error}'**
  String couldNotSaveThemeMode(String error);

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get defaultCurrency;

  /// No description provided for @defaultCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred currency.'**
  String get defaultCurrencyHint;

  /// No description provided for @saveCurrency.
  ///
  /// In en, this message translates to:
  /// **'Save currency'**
  String get saveCurrency;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out...'**
  String get loggingOut;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @vehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehiclesTitle;

  /// No description provided for @schedulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get schedulesTitle;

  /// No description provided for @refreshSchedules.
  ///
  /// In en, this message translates to:
  /// **'Refresh schedules'**
  String get refreshSchedules;

  /// No description provided for @profileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTooltip;

  /// No description provided for @refreshVehicles.
  ///
  /// In en, this message translates to:
  /// **'Refresh vehicles'**
  String get refreshVehicles;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @refreshNotifications.
  ///
  /// In en, this message translates to:
  /// **'Refresh notifications'**
  String get refreshNotifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @notificationsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Scheduled and mileage reminders will appear here.'**
  String get notificationsEmptyHint;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get couldNotLoadNotifications;

  /// No description provided for @notificationActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open notification: {error}'**
  String notificationActionFailed(String error);

  /// No description provided for @notificationMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder due: {category}'**
  String notificationMaintenanceTitle(String category);

  /// No description provided for @notificationMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'Vehicle: {vehicle}'**
  String notificationMaintenanceBody(String vehicle);

  /// No description provided for @notificationOdometerTitle.
  ///
  /// In en, this message translates to:
  /// **'Update your odometer'**
  String get notificationOdometerTitle;

  /// No description provided for @notificationOdometerBody.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} has not had a mileage update in over a week.'**
  String notificationOdometerBody(String vehicle);

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicle;

  /// No description provided for @couldNotSaveVehicle.
  ///
  /// In en, this message translates to:
  /// **'Could not save vehicle: {error}'**
  String couldNotSaveVehicle(String error);

  /// No description provided for @make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get make;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @plate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get plate;

  /// No description provided for @vin.
  ///
  /// In en, this message translates to:
  /// **'VIN'**
  String get vin;

  /// No description provided for @startingOdometer.
  ///
  /// In en, this message translates to:
  /// **'Starting odometer'**
  String get startingOdometer;

  /// No description provided for @nicknameOptional.
  ///
  /// In en, this message translates to:
  /// **'Nickname (optional)'**
  String get nicknameOptional;

  /// No description provided for @saveVehicle.
  ///
  /// In en, this message translates to:
  /// **'Save vehicle'**
  String get saveVehicle;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get thisFieldIsRequired;

  /// No description provided for @enterWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get enterWholeNumber;

  /// No description provided for @enterFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Enter {field}.'**
  String enterFieldValue(String field);

  /// No description provided for @noVehiclesYet.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet'**
  String get noVehiclesYet;

  /// No description provided for @vehiclesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your vehicles will appear here.'**
  String get vehiclesEmptyHint;

  /// No description provided for @couldNotLoadVehicles.
  ///
  /// In en, this message translates to:
  /// **'Could not load vehicles.'**
  String get couldNotLoadVehicles;

  /// No description provided for @vehicleListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{year} · {plate}\nStarting odometer: {odometer}'**
  String vehicleListSubtitle(int year, String plate, int odometer);

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get vehicleDetails;

  /// No description provided for @vehicleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found.'**
  String get vehicleNotFound;

  /// No description provided for @couldNotLoadVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load vehicle details.'**
  String get couldNotLoadVehicleDetails;

  /// No description provided for @vehicleTab.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleTab;

  /// No description provided for @fuelLogsTab.
  ///
  /// In en, this message translates to:
  /// **'Fuel logs'**
  String get fuelLogsTab;

  /// No description provided for @maintenanceTab.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenanceTab;

  /// No description provided for @timelineTab.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get timelineTab;

  /// No description provided for @couldNotLoadVehicleTimeline.
  ///
  /// In en, this message translates to:
  /// **'Could not load vehicle activity.'**
  String get couldNotLoadVehicleTimeline;

  /// No description provided for @addOdometerLog.
  ///
  /// In en, this message translates to:
  /// **'Add odometer log'**
  String get addOdometerLog;

  /// No description provided for @couldNotSaveOdometerLog.
  ///
  /// In en, this message translates to:
  /// **'Could not save odometer log: {error}'**
  String couldNotSaveOdometerLog(String error);

  /// No description provided for @odometerValue.
  ///
  /// In en, this message translates to:
  /// **'Odometer value'**
  String get odometerValue;

  /// No description provided for @enterOdometerValue.
  ///
  /// In en, this message translates to:
  /// **'Enter an odometer value.'**
  String get enterOdometerValue;

  /// No description provided for @saveOdometerLog.
  ///
  /// In en, this message translates to:
  /// **'Save odometer log'**
  String get saveOdometerLog;

  /// No description provided for @fuelStatistics.
  ///
  /// In en, this message translates to:
  /// **'Fuel statistics'**
  String get fuelStatistics;

  /// No description provided for @timelineDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get timelineDateRange;

  /// No description provided for @timelineLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get timelineLast30Days;

  /// No description provided for @timelineLast90Days.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get timelineLast90Days;

  /// No description provided for @timelineLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get timelineLastYear;

  /// No description provided for @timelineAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get timelineAllTime;

  /// No description provided for @timelineActivityTypes.
  ///
  /// In en, this message translates to:
  /// **'Activity types'**
  String get timelineActivityTypes;

  /// No description provided for @timelineSearch.
  ///
  /// In en, this message translates to:
  /// **'Search activity'**
  String get timelineSearch;

  /// No description provided for @timelineSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories, or documents'**
  String get timelineSearchHint;

  /// No description provided for @timelineFuelFilter.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get timelineFuelFilter;

  /// No description provided for @timelineOdometerFilter.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get timelineOdometerFilter;

  /// No description provided for @timelineMaintenanceFilter.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get timelineMaintenanceFilter;

  /// No description provided for @timelineReminderFilter.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get timelineReminderFilter;

  /// No description provided for @timelineDocumentFilter.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get timelineDocumentFilter;

  /// No description provided for @timelineNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity for the selected filters.'**
  String get timelineNoActivity;

  /// No description provided for @timelineFuelEntry.
  ///
  /// In en, this message translates to:
  /// **'Fuel log'**
  String get timelineFuelEntry;

  /// No description provided for @timelineOdometerEntry.
  ///
  /// In en, this message translates to:
  /// **'Odometer update'**
  String get timelineOdometerEntry;

  /// No description provided for @timelineReminderEntry.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {category}'**
  String timelineReminderEntry(String category);

  /// No description provided for @timelineDocumentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Document for {category}'**
  String timelineDocumentSubtitle(String category);

  /// No description provided for @timelineFuelDetails.
  ///
  /// In en, this message translates to:
  /// **'{litres} L · {cost} · Odometer: {odometer} km'**
  String timelineFuelDetails(String litres, String cost, int odometer);

  /// No description provided for @timelineOdometerDetails.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String timelineOdometerDetails(int value);

  /// No description provided for @timelineMaintenanceDetails.
  ///
  /// In en, this message translates to:
  /// **'{note} · {cost}'**
  String timelineMaintenanceDetails(String note, String cost);

  /// No description provided for @timelineScheduleDetails.
  ///
  /// In en, this message translates to:
  /// **'Due: {date} · Odometer: {odometer}'**
  String timelineScheduleDetails(String date, String odometer);

  /// No description provided for @totalFuelUsed.
  ///
  /// In en, this message translates to:
  /// **'Total fuel used'**
  String get totalFuelUsed;

  /// No description provided for @litresValue.
  ///
  /// In en, this message translates to:
  /// **'{value} L'**
  String litresValue(String value);

  /// No description provided for @fuelConsumption.
  ///
  /// In en, this message translates to:
  /// **'Fuel consumption'**
  String get fuelConsumption;

  /// No description provided for @litresPerKilometerValue.
  ///
  /// In en, this message translates to:
  /// **'{value} L/km'**
  String litresPerKilometerValue(String value);

  /// No description provided for @fuelEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Fuel efficiency'**
  String get fuelEfficiency;

  /// No description provided for @kilometersPerLitreValue.
  ///
  /// In en, this message translates to:
  /// **'{value} km/L'**
  String kilometersPerLitreValue(String value);

  /// No description provided for @fuelCostPerKilometer.
  ///
  /// In en, this message translates to:
  /// **'Fuel cost per km'**
  String get fuelCostPerKilometer;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @addMaintenanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Add maintenance record'**
  String get addMaintenanceRecord;

  /// No description provided for @maintenanceHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · {note}'**
  String maintenanceHistorySubtitle(String date, String note);

  /// No description provided for @noMaintenanceRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No maintenance records yet'**
  String get noMaintenanceRecordsYet;

  /// No description provided for @maintenanceEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add a record to keep track of vehicle maintenance.'**
  String get maintenanceEmptyHint;

  /// No description provided for @couldNotLoadMaintenanceHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load maintenance history.'**
  String get couldNotLoadMaintenanceHistory;

  /// No description provided for @couldNotSaveMaintenanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Could not save maintenance record: {error}'**
  String couldNotSaveMaintenanceRecord(String error);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @saveMaintenanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Save maintenance record'**
  String get saveMaintenanceRecord;

  /// No description provided for @enterCategory.
  ///
  /// In en, this message translates to:
  /// **'Enter a category.'**
  String get enterCategory;

  /// No description provided for @enterNote.
  ///
  /// In en, this message translates to:
  /// **'Enter a note.'**
  String get enterNote;

  /// No description provided for @enterValidCost.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cost.'**
  String get enterValidCost;

  /// No description provided for @enterNonNegativeCost.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-negative cost.'**
  String get enterNonNegativeCost;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @noAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get noAttachments;

  /// No description provided for @addMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get addMaintenanceDocument;

  /// No description provided for @chooseAnotherDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get chooseAnotherDocument;

  /// No description provided for @retryDocumentUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get retryDocumentUpload;

  /// No description provided for @deleteMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get deleteMaintenanceDocument;

  /// No description provided for @uploadingMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Uploading document...'**
  String get uploadingMaintenanceDocument;

  /// No description provided for @maintenanceDocumentsPrivate.
  ///
  /// In en, this message translates to:
  /// **'PDF and image files up to 50 MB. Documents are stored privately.'**
  String get maintenanceDocumentsPrivate;

  /// No description provided for @maintenanceDocumentSize.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String maintenanceDocumentSize(String value);

  /// No description provided for @couldNotLoadMaintenanceDocuments.
  ///
  /// In en, this message translates to:
  /// **'Could not load documents.'**
  String get couldNotLoadMaintenanceDocuments;

  /// No description provided for @couldNotUploadMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Could not upload document: {error}'**
  String couldNotUploadMaintenanceDocument(String error);

  /// No description provided for @couldNotDeleteMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Could not delete document: {error}'**
  String couldNotDeleteMaintenanceDocument(String error);

  /// No description provided for @couldNotOpenMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Could not open document: {error}'**
  String couldNotOpenMaintenanceDocument(String error);

  /// No description provided for @maintenanceDocumentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The selected file is empty or larger than 50 MB.'**
  String get maintenanceDocumentTooLarge;

  /// No description provided for @maintenanceDocumentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be read.'**
  String get maintenanceDocumentUnavailable;

  /// No description provided for @maintenanceDocumentUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF, JPG, PNG, or WebP file.'**
  String get maintenanceDocumentUnsupportedType;

  /// No description provided for @confirmDeleteMaintenanceDocument.
  ///
  /// In en, this message translates to:
  /// **'Delete {fileName}?'**
  String confirmDeleteMaintenanceDocument(String fileName);

  /// No description provided for @maintenanceSchedulesTab.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get maintenanceSchedulesTab;

  /// No description provided for @maintenanceHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get maintenanceHistoryTab;

  /// No description provided for @addMaintenanceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add schedule'**
  String get addMaintenanceSchedule;

  /// No description provided for @editMaintenanceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Edit schedule'**
  String get editMaintenanceSchedule;

  /// No description provided for @deleteMaintenanceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Delete schedule'**
  String get deleteMaintenanceSchedule;

  /// No description provided for @deleteMaintenanceSchedulePrompt.
  ///
  /// In en, this message translates to:
  /// **'Delete the schedule for {category}?'**
  String deleteMaintenanceSchedulePrompt(String category);

  /// No description provided for @noMaintenanceSchedules.
  ///
  /// In en, this message translates to:
  /// **'No schedules yet'**
  String get noMaintenanceSchedules;

  /// No description provided for @maintenanceScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Schedule maintenance, tax, insurance, and other vehicle reminders.'**
  String get maintenanceScheduleHint;

  /// No description provided for @scheduleVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get scheduleVehicle;

  /// No description provided for @scheduleType.
  ///
  /// In en, this message translates to:
  /// **'Reminder type'**
  String get scheduleType;

  /// No description provided for @scheduleName.
  ///
  /// In en, this message translates to:
  /// **'Reminder title'**
  String get scheduleName;

  /// No description provided for @scheduleTypeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get scheduleTypeMaintenance;

  /// No description provided for @scheduleTypeVehicleTax.
  ///
  /// In en, this message translates to:
  /// **'Vehicle tax'**
  String get scheduleTypeVehicleTax;

  /// No description provided for @scheduleTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get scheduleTypeInsurance;

  /// No description provided for @scheduleTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get scheduleTypeCustom;

  /// No description provided for @scheduleRepeatMonths.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (months)'**
  String get scheduleRepeatMonths;

  /// No description provided for @scheduleNeedsVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select a vehicle for this schedule.'**
  String get scheduleNeedsVehicle;

  /// No description provided for @scheduleNeedsDueDate.
  ///
  /// In en, this message translates to:
  /// **'Set a due date for this reminder.'**
  String get scheduleNeedsDueDate;

  /// No description provided for @scheduleCompletionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Mark {category} as completed?'**
  String scheduleCompletionPrompt(String category);

  /// No description provided for @maintenanceDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get maintenanceDueDate;

  /// No description provided for @maintenanceDueOdometer.
  ///
  /// In en, this message translates to:
  /// **'Due odometer (km)'**
  String get maintenanceDueOdometer;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get noDueDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @maintenanceRepeatHint.
  ///
  /// In en, this message translates to:
  /// **'Leave repeat intervals blank for a one-time reminder. Tax and insurance default to annual.'**
  String get maintenanceRepeatHint;

  /// No description provided for @maintenanceRepeatDays.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (days)'**
  String get maintenanceRepeatDays;

  /// No description provided for @maintenanceRepeatOdometer.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (km)'**
  String get maintenanceRepeatOdometer;

  /// No description provided for @maintenanceScheduleNeedsThreshold.
  ///
  /// In en, this message translates to:
  /// **'Set a due date, odometer value, or both.'**
  String get maintenanceScheduleNeedsThreshold;

  /// No description provided for @maintenanceRepeatNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'A repeat-by-days interval requires a due date.'**
  String get maintenanceRepeatNeedsDate;

  /// No description provided for @maintenanceRepeatNeedsOdometer.
  ///
  /// In en, this message translates to:
  /// **'A repeat-by-odometer interval requires a due odometer.'**
  String get maintenanceRepeatNeedsOdometer;

  /// No description provided for @saveMaintenanceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get saveMaintenanceSchedule;

  /// No description provided for @maintenanceDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get maintenanceDue;

  /// No description provided for @maintenanceScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get maintenanceScheduled;

  /// No description provided for @maintenanceCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get maintenanceCompleted;

  /// No description provided for @recurringMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringMaintenance;

  /// No description provided for @completeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get completeMaintenance;

  /// No description provided for @couldNotLoadMaintenanceSchedules.
  ///
  /// In en, this message translates to:
  /// **'Could not load schedules.'**
  String get couldNotLoadMaintenanceSchedules;

  /// No description provided for @maintenanceScheduleActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update schedule: {error}'**
  String maintenanceScheduleActionFailed(String error);

  /// No description provided for @webPushNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications'**
  String get webPushNotificationsTitle;

  /// No description provided for @webPushNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Get maintenance reminders even when this tab is closed.'**
  String get webPushNotificationsDescription;

  /// No description provided for @enableWebPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableWebPushNotifications;

  /// No description provided for @disableWebPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Disable notifications'**
  String get disableWebPushNotifications;

  /// No description provided for @webPushEnabled.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications enabled.'**
  String get webPushEnabled;

  /// No description provided for @webPushDisabled.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications disabled.'**
  String get webPushDisabled;

  /// No description provided for @webPushActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update browser notifications: {error}'**
  String webPushActionFailed(String error);

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export your data'**
  String get dataExportTitle;

  /// No description provided for @dataExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Download your vehicle records as JSON or CSV. Document files are not included.'**
  String get dataExportDescription;

  /// No description provided for @exportDataJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportDataJson;

  /// No description provided for @exportDataCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportDataCsv;

  /// No description provided for @exportDataDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save RoadWorth data export'**
  String get exportDataDialogTitle;

  /// No description provided for @exportingData.
  ///
  /// In en, this message translates to:
  /// **'Preparing export...'**
  String get exportingData;

  /// No description provided for @dataExportSaved.
  ///
  /// In en, this message translates to:
  /// **'Data export saved.'**
  String get dataExportSaved;

  /// No description provided for @couldNotExportData.
  ///
  /// In en, this message translates to:
  /// **'Could not export data: {error}'**
  String couldNotExportData(String error);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
