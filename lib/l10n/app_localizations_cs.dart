// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Pub Dashboard';

  @override
  String get loadingDashboard => 'Načítám dashboard...';

  @override
  String get failedToLoadData => 'Nepodařilo se načíst data';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get authorizationToken => 'Heslo';

  @override
  String get enterAuthToken => 'Zadejte heslo';

  @override
  String get invalidPassword => 'Neplatné heslo';

  @override
  String get cancel => 'Zrušit';

  @override
  String get save => 'Uložit';

  @override
  String get aiChat => 'Pan Botka';

  @override
  String get startConversation => 'Pozdravte Pana Botku';

  @override
  String get askAiAboutPub => 'Zeptejte se ho na cokoliv o hospodě';

  @override
  String get authenticationRequired => 'Vyžadována autorizace';

  @override
  String get setAuthTokenMessage =>
      'Pro chat s Panem Botkou nastavte prosím heslo v dashboardu.';

  @override
  String get ok => 'OK';

  @override
  String get typeMessage => 'Napište zprávu...';

  @override
  String get open => 'OTEVŘENO';

  @override
  String get closed => 'ZAVŘENO';

  @override
  String get now => 'Teď';

  @override
  String beersLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'piv',
      few: 'piva',
      one: 'pivo',
    );
    return '$_temp0';
  }

  @override
  String get lowStock => 'Docházejí zásoby!';

  @override
  String kegLabel(int size) {
    return '$size L';
  }

  @override
  String get scaleInfo => 'Info o váze';

  @override
  String get weight => 'Váha';

  @override
  String get lastPour => 'Poslední pivo';

  @override
  String get signal => 'Signál';

  @override
  String get unknown => 'Neznámé';

  @override
  String get justNow => 'Právě teď';

  @override
  String timeAgo(String time) {
    return '$time zpět';
  }

  @override
  String get warehouse => 'Sklad';

  @override
  String beersCount(int count) {
    return '$count piv';
  }

  @override
  String get bank => 'Banka';

  @override
  String get recentTransactions => 'Poslední transakce';

  @override
  String get beerHistory => 'Historie piv';

  @override
  String get failedToLoadChart => 'Nepodařilo se načíst graf';

  @override
  String get noDataAvailable => 'Žádná data';

  @override
  String beersTooltip(int count, String label) {
    return '$count piv\n$label';
  }

  @override
  String get panBotkaPairing => 'Párování PanBotka';

  @override
  String get searchingForDevice => 'Hledám zařízení...';

  @override
  String get connecting => 'Připojuji...';

  @override
  String get connected => 'Připojeno';

  @override
  String get pairDeviceInstructions =>
      'Klepnutím na tlačítko níže vyhledáte a spárujete své zařízení PanBotka.';

  @override
  String get holdToStartPairing =>
      'Přidržte ikonu Bluetooth pro zahájení párování';

  @override
  String get tapToStartPairing => 'Klepněte pro zahájení párování';

  @override
  String get needToBeInPub => 'Musíte být v hospodě.';

  @override
  String get acceptPairingRequest => 'Potvrďte požadavek na párování';

  @override
  String get pairingDialogInfo =>
      'Mělo by se zobrazit systémové okno s žádostí o spárování s PanBotka.';

  @override
  String get pairingSuccessful => 'Párování úspěšné!';

  @override
  String get devicePaired => 'Vaše zařízení je nyní spárováno s PanBotka.';

  @override
  String get errorOccurred => 'Nastala chyba';

  @override
  String get pairDevice => 'Spárovat zařízení';

  @override
  String get done => 'Hotovo';

  @override
  String get chartIntervalSession => 'Relace';

  @override
  String get chartInterval3h => '3h';

  @override
  String get chartInterval12h => '12h';

  @override
  String get chartInterval1d => '1d';

  @override
  String get chartInterval3d => '3d';

  @override
  String get chartInterval1w => '1t';

  @override
  String get chartInterval2w => '2t';

  @override
  String get statusOk => 'OK';

  @override
  String get statusError => 'Chyba';

  @override
  String get bleEnableBluetooth => 'Prosím zapněte Bluetooth';

  @override
  String get bleDeviceNotFound =>
      'Zařízení PanBotka nenalezeno. Ujistěte se, že jste poblíž.';

  @override
  String get bleConnectionFailed =>
      'Připojení selhalo. Zkuste to prosím znovu.';

  @override
  String get blePairingCancelled => 'Párování bylo zrušeno';

  @override
  String get warehouseUpdateFailed => 'Nepodařilo se aktualizovat sklad';

  @override
  String get warehouseAuthRequired =>
      'Pro úpravu skladu je vyžadována autorizace';

  @override
  String get selectKegSize => 'Vyberte velikost sudu';

  @override
  String get noKeg => 'Žádný sud';

  @override
  String get setActiveKegFailed => 'Nepodařilo se nastavit sud';

  @override
  String get paymentQR => 'QR kód pro platbu';

  @override
  String get showPaymentQR => 'Zobrazit platební QR';

  @override
  String get failedToLoadQR => 'Nepodařilo se načíst QR kód';

  @override
  String get enterAmount => 'Zadejte částku';

  @override
  String get amountHint => 'Částka v Kč';

  @override
  String get generate => 'Generovat';

  @override
  String get invalidAmount => 'Zadejte platnou částku';

  @override
  String amountDisplay(int amount) {
    return '$amount Kč';
  }

  @override
  String get refreshBank => 'Obnovit data banky';

  @override
  String get failedToRefreshBank => 'Nepodařilo se obnovit data banky';

  @override
  String get verifyingBond => 'Ověřuji párování...';

  @override
  String get btDevices => 'V hospodě:';

  @override
  String get renameDevice => 'Přejmenovat zařízení';

  @override
  String get deviceNameHint => 'Zadejte název zařízení';

  @override
  String get deviceNameRequired => 'Název zařízení je povinný';

  @override
  String get deviceRenameFailed => 'Nepodařilo se přejmenovat zařízení';

  @override
  String get deviceAlreadyPaired => 'Zařízení je již spárováno';

  @override
  String get deviceAlreadyPairedInfo =>
      'Vaše zařízení je již spárováno s PanBotka. Pomocí tlačítka níže můžete párování zrušit a znovu spárovat.';

  @override
  String get deviceAlreadyPairedInfoApple =>
      'Vaše zařízení je již spárováno s PanBotka. Pro opětovné spárování nejprve v Nastavení > Bluetooth zapomeňte toto zařízení.';

  @override
  String get forgetAndRepair => 'Zapomenout a spárovat znovu';

  @override
  String unknownDevices(int count) {
    return 'Neznámá zařízení ($count)';
  }

  @override
  String lastSync(String time) {
    return 'Poslední sync $time';
  }

  @override
  String get presenceInPub => 'Jste v hospodě';

  @override
  String get presenceNickname => 'Vaše přezdívka';

  @override
  String get presenceTapToSetNickname => 'Klepněte pro nastavení přezdívky';

  @override
  String get presenceSetNickname => 'Nastavit přezdívku';

  @override
  String get presenceNicknameHint => 'Zadejte přezdívku';

  @override
  String get calendar => 'Kalendář';

  @override
  String get calendarEvents => 'Nadcházející akce';

  @override
  String get noUpcomingEvents => 'Žádné nadcházející akce';

  @override
  String get failedToLoadCalendar => 'Nepodařilo se načíst kalendář';
}
