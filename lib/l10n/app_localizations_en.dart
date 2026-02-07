// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pub Dashboard';

  @override
  String get loadingDashboard => 'Loading dashboard...';

  @override
  String get failedToLoadData => 'Failed to load data';

  @override
  String get retry => 'Retry';

  @override
  String get authorizationToken => 'Authorization Token';

  @override
  String get enterAuthToken => 'Enter auth token';

  @override
  String get invalidPassword => 'Invalid password';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get aiChat => 'Pan Botka';

  @override
  String get startConversation => 'Say hi to Pan Botka';

  @override
  String get askAiAboutPub => 'Ask him anything about the pub';

  @override
  String get authenticationRequired => 'Authentication Required';

  @override
  String get setAuthTokenMessage =>
      'Please set your authorization token in the dashboard to chat with Pan Botka.';

  @override
  String get ok => 'OK';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get open => 'OPEN';

  @override
  String get closed => 'CLOSED';

  @override
  String get now => 'Now';

  @override
  String beersLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'beers',
      one: 'beer',
    );
    return '$_temp0';
  }

  @override
  String get lowStock => 'Low stock!';

  @override
  String kegLabel(int size) {
    return '$size L';
  }

  @override
  String get scaleInfo => 'Scale Info';

  @override
  String get weight => 'Weight';

  @override
  String get lastPour => 'Last pour';

  @override
  String get signal => 'Signal';

  @override
  String get unknown => 'Unknown';

  @override
  String get justNow => 'Just now';

  @override
  String timeAgo(String time) {
    return '$time ago';
  }

  @override
  String get warehouse => 'Warehouse';

  @override
  String beersCount(int count) {
    return '$count beers';
  }

  @override
  String get bank => 'Bank';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get beerHistory => 'Beer History';

  @override
  String get failedToLoadChart => 'Failed to load chart';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String beersTooltip(int count, String label) {
    return '$count beers\n$label';
  }

  @override
  String get panBotkaPairing => 'PanBotka Pairing';

  @override
  String get searchingForDevice => 'Searching for device...';

  @override
  String get connecting => 'Connecting...';

  @override
  String get connected => 'Connected';

  @override
  String get pairDeviceInstructions =>
      'Tap the button below to search for and pair with your PanBotka device.';

  @override
  String get holdToStartPairing => 'Hold the Bluetooth icon to start pairing';

  @override
  String get tapToStartPairing => 'Tap to start pairing';

  @override
  String get needToBeInPub => 'You need to be in the pub to pair.';

  @override
  String get acceptPairingRequest => 'Accept pairing request on your phone';

  @override
  String get pairingDialogInfo =>
      'A system dialog should appear asking you to pair with PanBotka.';

  @override
  String get pairingSuccessful => 'Pairing successful!';

  @override
  String get devicePaired => 'Your device is now paired with PanBotka.';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get pairDevice => 'Pair Device';

  @override
  String get done => 'Done';

  @override
  String get chartIntervalSession => 'Session';

  @override
  String get chartInterval3h => '3h';

  @override
  String get chartInterval12h => '12h';

  @override
  String get chartInterval1d => '1d';

  @override
  String get chartInterval3d => '3d';

  @override
  String get chartInterval1w => '1w';

  @override
  String get chartInterval2w => '2w';

  @override
  String get statusOk => 'OK';

  @override
  String get statusError => 'Error';

  @override
  String get bleEnableBluetooth => 'Please enable Bluetooth';

  @override
  String get bleDeviceNotFound =>
      'PanBotka device not found. Make sure you\'re nearby.';

  @override
  String get bleConnectionFailed => 'Connection failed. Please try again.';

  @override
  String get blePairingCancelled => 'Pairing was cancelled';

  @override
  String get warehouseUpdateFailed => 'Failed to update warehouse';

  @override
  String get warehouseAuthRequired =>
      'Authentication required to modify warehouse';

  @override
  String get selectKegSize => 'Select Keg Size';

  @override
  String get noKeg => 'No keg';

  @override
  String get setActiveKegFailed => 'Failed to set active keg';

  @override
  String get paymentQR => 'Payment QR Code';

  @override
  String get showPaymentQR => 'Show Payment QR';

  @override
  String get failedToLoadQR => 'Failed to load QR code';

  @override
  String get enterAmount => 'Enter amount';

  @override
  String get amountHint => 'Amount in Kč';

  @override
  String get generate => 'Generate';

  @override
  String get invalidAmount => 'Please enter a valid amount';

  @override
  String amountDisplay(int amount) {
    return '$amount Kč';
  }

  @override
  String get refreshBank => 'Refresh bank data';

  @override
  String get failedToRefreshBank => 'Failed to refresh bank data';

  @override
  String get verifyingBond => 'Verifying pairing...';

  @override
  String get btDevices => 'In the pub:';

  @override
  String get renameDevice => 'Rename Device';

  @override
  String get deviceNameHint => 'Enter device name';

  @override
  String get deviceNameRequired => 'Device name is required';

  @override
  String get deviceRenameFailed => 'Failed to rename device';

  @override
  String get deviceAlreadyPaired => 'Device already paired';

  @override
  String get deviceAlreadyPairedInfo =>
      'Your device is already paired with PanBotka. You can use the button below to forget and re-pair if needed.';

  @override
  String get deviceAlreadyPairedInfoApple =>
      'Your device is already paired with PanBotka. To re-pair, go to Settings > Bluetooth and forget the device first.';

  @override
  String get forgetAndRepair => 'Forget & Re-pair';

  @override
  String unknownDevices(int count) {
    return 'Unknown devices ($count)';
  }

  @override
  String lastSync(String time) {
    return 'Last sync $time';
  }

  @override
  String get presenceInPub => 'You\'re in the pub';

  @override
  String get presenceNickname => 'Your nickname';

  @override
  String get presenceTapToSetNickname => 'Tap to set your nickname';

  @override
  String get presenceSetNickname => 'Set Nickname';

  @override
  String get presenceNicknameHint => 'Enter your nickname';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarEvents => 'Upcoming Events';

  @override
  String get noUpcomingEvents => 'No upcoming events';

  @override
  String get failedToLoadCalendar => 'Failed to load calendar';
}
