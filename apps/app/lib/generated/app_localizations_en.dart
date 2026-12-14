// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Template';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String startupFailed(String error) {
    return 'The app failed to start.\n\n$error';
  }

  @override
  String get loading => '…';

  @override
  String get requestFailed => 'Something went wrong. Try again.';

  @override
  String get actionSend => 'Send';

  @override
  String get actionRecord => 'Record';

  @override
  String get actionLog => 'Log';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionLocate => 'Locate';

  @override
  String get actionGet => 'GET';

  @override
  String get actionPick => 'Pick';

  @override
  String get actionSchedule => 'In 10 s';

  @override
  String get actionLoad => 'Load';

  @override
  String get actionAsk => 'Ask';

  @override
  String get actionShare => 'Share';

  @override
  String get actionRun => 'Run';

  @override
  String get actionRemote => 'Remote';

  @override
  String get actionLocal => 'Local';

  @override
  String get actionTry => 'Try';

  @override
  String get analyticsHint => 'Sends demo_tap to every wired provider';

  @override
  String get biometricsHint => 'Face ID / Touch ID / fingerprint check';

  @override
  String get biometricsReason => 'Confirm it is you';

  @override
  String get crashHint => 'Records a handled test error';

  @override
  String get geoHint => 'Reads the current position';

  @override
  String get httpHint => 'GET / on API_BASE_URL, result in the log';

  @override
  String get llmHint => 'Asks the remote or on-device model, answer in the log';

  @override
  String get llmMissing => 'Set LLM_API_KEY or LLM_LOCAL_MODEL_URL';

  @override
  String get loggerHint => 'Writes an info line to the log';

  @override
  String get mediaHint => 'Picks up to 3 photos from the gallery';

  @override
  String get notificationsHint => 'Schedules a notification in 10 seconds';

  @override
  String get notificationsBody => 'Scheduled from the demo';

  @override
  String get purchasesHint => 'Loads PRODUCT_IDS and premium status';

  @override
  String get pushHint => 'Asks for permission, logs the token';

  @override
  String get reviewHint => 'Asks for a review (once per 7 days)';

  @override
  String get shareHint => 'Shares a link via the system sheet';

  @override
  String get signInHint => 'Signs in, the token prefix goes to the log';

  @override
  String get signInMissing => 'No provider wired (see GOOGLE_SERVER_CLIENT_ID)';

  @override
  String get socketHint =>
      'Sends a message to SOCKET_URL, the echo goes to the log';

  @override
  String get socketMissing => 'Set SOCKET_URL';

  @override
  String get storageHint => 'Writes and reads a key in both storages';

  @override
  String get stateIdle => 'RequestNotifier: not run yet';

  @override
  String stateLoading(String previous) {
    return 'Loading… (was $previous)';
  }

  @override
  String stateRan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'Ran $_temp0';
  }
}
