import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('cs'),
    Locale('en'),
  ];

  /// The title of the application
  ///
  /// In cs, this message translates to:
  /// **'Pub Dashboard'**
  String get appTitle;

  /// Loading message for dashboard
  ///
  /// In cs, this message translates to:
  /// **'Načítám dashboard...'**
  String get loadingDashboard;

  /// Error message when data fails to load
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se načíst data'**
  String get failedToLoadData;

  /// Retry button text
  ///
  /// In cs, this message translates to:
  /// **'Zkusit znovu'**
  String get retry;

  /// Authorization token dialog title
  ///
  /// In cs, this message translates to:
  /// **'Heslo'**
  String get authorizationToken;

  /// Hint text for auth token input
  ///
  /// In cs, this message translates to:
  /// **'Zadejte heslo'**
  String get enterAuthToken;

  /// Error message for invalid password
  ///
  /// In cs, this message translates to:
  /// **'Neplatné heslo'**
  String get invalidPassword;

  /// Cancel button text
  ///
  /// In cs, this message translates to:
  /// **'Zrušit'**
  String get cancel;

  /// Save button text
  ///
  /// In cs, this message translates to:
  /// **'Uložit'**
  String get save;

  /// Pan Botka chat screen title
  ///
  /// In cs, this message translates to:
  /// **'Pan Botka'**
  String get aiChat;

  /// Empty state title for chat
  ///
  /// In cs, this message translates to:
  /// **'Pozdravte Pana Botku'**
  String get startConversation;

  /// Empty state subtitle for chat
  ///
  /// In cs, this message translates to:
  /// **'Zeptejte se ho na cokoliv o hospodě'**
  String get askAiAboutPub;

  /// Authentication required dialog title
  ///
  /// In cs, this message translates to:
  /// **'Vyžadována autorizace'**
  String get authenticationRequired;

  /// Message asking user to set auth token
  ///
  /// In cs, this message translates to:
  /// **'Pro chat s Panem Botkou nastavte prosím heslo v dashboardu.'**
  String get setAuthTokenMessage;

  /// OK button text
  ///
  /// In cs, this message translates to:
  /// **'OK'**
  String get ok;

  /// Hint text for message input
  ///
  /// In cs, this message translates to:
  /// **'Napište zprávu...'**
  String get typeMessage;

  /// Pub open status
  ///
  /// In cs, this message translates to:
  /// **'OTEVŘENO'**
  String get open;

  /// Pub closed status
  ///
  /// In cs, this message translates to:
  /// **'ZAVŘENO'**
  String get closed;

  /// Current time indicator
  ///
  /// In cs, this message translates to:
  /// **'Teď'**
  String get now;

  /// Label for beers remaining
  ///
  /// In cs, this message translates to:
  /// **'{count, plural, =1{pivo} few{piva} other{piv}}'**
  String beersLeft(int count);

  /// Low stock warning
  ///
  /// In cs, this message translates to:
  /// **'Docházejí zásoby!'**
  String get lowStock;

  /// Keg size label
  ///
  /// In cs, this message translates to:
  /// **'{size} L'**
  String kegLabel(int size);

  /// Scale info card title
  ///
  /// In cs, this message translates to:
  /// **'Info o váze'**
  String get scaleInfo;

  /// Weight label
  ///
  /// In cs, this message translates to:
  /// **'Váha'**
  String get weight;

  /// Last pour label
  ///
  /// In cs, this message translates to:
  /// **'Poslední pivo'**
  String get lastPour;

  /// Signal label
  ///
  /// In cs, this message translates to:
  /// **'Signál'**
  String get signal;

  /// Unknown value
  ///
  /// In cs, this message translates to:
  /// **'Neznámé'**
  String get unknown;

  /// Just now time indicator
  ///
  /// In cs, this message translates to:
  /// **'Právě teď'**
  String get justNow;

  /// Time ago format
  ///
  /// In cs, this message translates to:
  /// **'{time} zpět'**
  String timeAgo(String time);

  /// Warehouse card title
  ///
  /// In cs, this message translates to:
  /// **'Sklad'**
  String get warehouse;

  /// Total beers count
  ///
  /// In cs, this message translates to:
  /// **'{count} piv'**
  String beersCount(int count);

  /// Bank card title
  ///
  /// In cs, this message translates to:
  /// **'Banka'**
  String get bank;

  /// Recent transactions section header
  ///
  /// In cs, this message translates to:
  /// **'Poslední transakce'**
  String get recentTransactions;

  /// Beer history chart title
  ///
  /// In cs, this message translates to:
  /// **'Historie piv'**
  String get beerHistory;

  /// Error message for chart loading
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se načíst graf'**
  String get failedToLoadChart;

  /// No data message
  ///
  /// In cs, this message translates to:
  /// **'Žádná data'**
  String get noDataAvailable;

  /// Chart tooltip format
  ///
  /// In cs, this message translates to:
  /// **'{count} piv\n{label}'**
  String beersTooltip(int count, String label);

  /// PanBotka pairing dialog title
  ///
  /// In cs, this message translates to:
  /// **'Párování PanBotka'**
  String get panBotkaPairing;

  /// Searching for device message
  ///
  /// In cs, this message translates to:
  /// **'Hledám zařízení...'**
  String get searchingForDevice;

  /// Connecting message
  ///
  /// In cs, this message translates to:
  /// **'Připojuji...'**
  String get connecting;

  /// Connected message
  ///
  /// In cs, this message translates to:
  /// **'Připojeno'**
  String get connected;

  /// Instructions for pairing
  ///
  /// In cs, this message translates to:
  /// **'Klepnutím na tlačítko níže vyhledáte a spárujete své zařízení PanBotka.'**
  String get pairDeviceInstructions;

  /// Instructions to hold icon to start pairing
  ///
  /// In cs, this message translates to:
  /// **'Přidržte ikonu Bluetooth pro zahájení párování'**
  String get holdToStartPairing;

  /// Instructions to tap icon to start pairing
  ///
  /// In cs, this message translates to:
  /// **'Klepněte pro zahájení párování'**
  String get tapToStartPairing;

  /// Info about needing to be in pub
  ///
  /// In cs, this message translates to:
  /// **'Musíte být v hospodě.'**
  String get needToBeInPub;

  /// Pairing request title
  ///
  /// In cs, this message translates to:
  /// **'Potvrďte požadavek na párování'**
  String get acceptPairingRequest;

  /// Info about pairing dialog
  ///
  /// In cs, this message translates to:
  /// **'Mělo by se zobrazit systémové okno s žádostí o spárování s PanBotka.'**
  String get pairingDialogInfo;

  /// Pairing success message
  ///
  /// In cs, this message translates to:
  /// **'Párování úspěšné!'**
  String get pairingSuccessful;

  /// Device paired message
  ///
  /// In cs, this message translates to:
  /// **'Vaše zařízení je nyní spárováno s PanBotka.'**
  String get devicePaired;

  /// Generic error message
  ///
  /// In cs, this message translates to:
  /// **'Nastala chyba'**
  String get errorOccurred;

  /// Pair device button
  ///
  /// In cs, this message translates to:
  /// **'Spárovat zařízení'**
  String get pairDevice;

  /// Done button text
  ///
  /// In cs, this message translates to:
  /// **'Hotovo'**
  String get done;

  /// Chart interval: current session
  ///
  /// In cs, this message translates to:
  /// **'Relace'**
  String get chartIntervalSession;

  /// Chart interval: 3 hours
  ///
  /// In cs, this message translates to:
  /// **'3h'**
  String get chartInterval3h;

  /// Chart interval: 12 hours
  ///
  /// In cs, this message translates to:
  /// **'12h'**
  String get chartInterval12h;

  /// Chart interval: 1 day
  ///
  /// In cs, this message translates to:
  /// **'1d'**
  String get chartInterval1d;

  /// Chart interval: 3 days
  ///
  /// In cs, this message translates to:
  /// **'3d'**
  String get chartInterval3d;

  /// Chart interval: 1 week
  ///
  /// In cs, this message translates to:
  /// **'1t'**
  String get chartInterval1w;

  /// Chart interval: 2 weeks
  ///
  /// In cs, this message translates to:
  /// **'2t'**
  String get chartInterval2w;

  /// Status OK
  ///
  /// In cs, this message translates to:
  /// **'OK'**
  String get statusOk;

  /// Status error
  ///
  /// In cs, this message translates to:
  /// **'Chyba'**
  String get statusError;

  /// Enable Bluetooth message
  ///
  /// In cs, this message translates to:
  /// **'Prosím zapněte Bluetooth'**
  String get bleEnableBluetooth;

  /// Device not found message
  ///
  /// In cs, this message translates to:
  /// **'Zařízení PanBotka nenalezeno. Ujistěte se, že jste poblíž.'**
  String get bleDeviceNotFound;

  /// Connection failed message
  ///
  /// In cs, this message translates to:
  /// **'Připojení selhalo. Zkuste to prosím znovu.'**
  String get bleConnectionFailed;

  /// Pairing cancelled message
  ///
  /// In cs, this message translates to:
  /// **'Párování bylo zrušeno'**
  String get blePairingCancelled;

  /// Warehouse update failed message
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se aktualizovat sklad'**
  String get warehouseUpdateFailed;

  /// Authentication required for warehouse modification
  ///
  /// In cs, this message translates to:
  /// **'Pro úpravu skladu je vyžadována autorizace'**
  String get warehouseAuthRequired;

  /// Title for keg size picker
  ///
  /// In cs, this message translates to:
  /// **'Vyberte velikost sudu'**
  String get selectKegSize;

  /// No keg option
  ///
  /// In cs, this message translates to:
  /// **'Žádný sud'**
  String get noKeg;

  /// Error message when setting active keg fails
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se nastavit sud'**
  String get setActiveKegFailed;

  /// Payment QR dialog title
  ///
  /// In cs, this message translates to:
  /// **'QR kód pro platbu'**
  String get paymentQR;

  /// Tooltip for show QR button
  ///
  /// In cs, this message translates to:
  /// **'Zobrazit platební QR'**
  String get showPaymentQR;

  /// Error message when QR fails to load
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se načíst QR kód'**
  String get failedToLoadQR;

  /// Enter amount dialog title
  ///
  /// In cs, this message translates to:
  /// **'Zadejte částku'**
  String get enterAmount;

  /// Amount input hint
  ///
  /// In cs, this message translates to:
  /// **'Částka v Kč'**
  String get amountHint;

  /// Generate button text
  ///
  /// In cs, this message translates to:
  /// **'Generovat'**
  String get generate;

  /// Invalid amount error message
  ///
  /// In cs, this message translates to:
  /// **'Zadejte platnou částku'**
  String get invalidAmount;

  /// Amount display format
  ///
  /// In cs, this message translates to:
  /// **'{amount} Kč'**
  String amountDisplay(int amount);

  /// Tooltip for refresh bank button
  ///
  /// In cs, this message translates to:
  /// **'Obnovit data banky'**
  String get refreshBank;

  /// Error message when bank refresh fails
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se obnovit data banky'**
  String get failedToRefreshBank;

  /// Verifying bond message
  ///
  /// In cs, this message translates to:
  /// **'Ověřuji párování...'**
  String get verifyingBond;

  /// Bluetooth devices card title
  ///
  /// In cs, this message translates to:
  /// **'V hospodě:'**
  String get btDevices;

  /// Rename device dialog title
  ///
  /// In cs, this message translates to:
  /// **'Přejmenovat zařízení'**
  String get renameDevice;

  /// Device name input hint
  ///
  /// In cs, this message translates to:
  /// **'Zadejte název zařízení'**
  String get deviceNameHint;

  /// Device name required error
  ///
  /// In cs, this message translates to:
  /// **'Název zařízení je povinný'**
  String get deviceNameRequired;

  /// Device rename failed error
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se přejmenovat zařízení'**
  String get deviceRenameFailed;

  /// Device already paired title
  ///
  /// In cs, this message translates to:
  /// **'Zařízení je již spárováno'**
  String get deviceAlreadyPaired;

  /// Device already paired info for Android
  ///
  /// In cs, this message translates to:
  /// **'Vaše zařízení je již spárováno s PanBotka. Pomocí tlačítka níže můžete párování zrušit a znovu spárovat.'**
  String get deviceAlreadyPairedInfo;

  /// Device already paired info for iOS/macOS
  ///
  /// In cs, this message translates to:
  /// **'Vaše zařízení je již spárováno s PanBotka. Pro opětovné spárování nejprve v Nastavení > Bluetooth zapomeňte toto zařízení.'**
  String get deviceAlreadyPairedInfoApple;

  /// Forget and re-pair button
  ///
  /// In cs, this message translates to:
  /// **'Zapomenout a spárovat znovu'**
  String get forgetAndRepair;

  /// Unknown devices expandable header
  ///
  /// In cs, this message translates to:
  /// **'Neznámá zařízení ({count})'**
  String unknownDevices(int count);

  /// Last sync time display
  ///
  /// In cs, this message translates to:
  /// **'Poslední sync {time}'**
  String lastSync(String time);

  /// Message shown when user is in the pub
  ///
  /// In cs, this message translates to:
  /// **'Jste v hospodě'**
  String get presenceInPub;

  /// Nickname label
  ///
  /// In cs, this message translates to:
  /// **'Vaše přezdívka'**
  String get presenceNickname;

  /// Placeholder when no nickname is set
  ///
  /// In cs, this message translates to:
  /// **'Klepněte pro nastavení přezdívky'**
  String get presenceTapToSetNickname;

  /// Dialog title for setting nickname
  ///
  /// In cs, this message translates to:
  /// **'Nastavit přezdívku'**
  String get presenceSetNickname;

  /// Hint for nickname input
  ///
  /// In cs, this message translates to:
  /// **'Zadejte přezdívku'**
  String get presenceNicknameHint;

  /// Calendar screen title
  ///
  /// In cs, this message translates to:
  /// **'Kalendář'**
  String get calendar;

  /// Calendar card title
  ///
  /// In cs, this message translates to:
  /// **'Nadcházející akce'**
  String get calendarEvents;

  /// Empty state for calendar
  ///
  /// In cs, this message translates to:
  /// **'Žádné nadcházející akce'**
  String get noUpcomingEvents;

  /// Error message for calendar loading
  ///
  /// In cs, this message translates to:
  /// **'Nepodařilo se načíst kalendář'**
  String get failedToLoadCalendar;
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
      <String>['cs', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
