import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker/talker.dart';

import '../env/app_env.dart';

/// Every service the app uses. One field per kit_ package.
class AppContainer extends DependencyContainer {
  AppContainer({
    required this.logger,
    required this.analytics,
    required this.crash,
    required this.storage,
    required this.secureStorage,
  });

  final AppLogger logger;
  final BaseAnalytics analytics;
  final BaseCrash crash;
  final KeyValueStorage storage;
  final KeyValueStorage secureStorage;
}

/// The one place providers are wired: one line per adapter.
///
/// An adapter whose key in [env] is empty is skipped with a warning; one whose
/// SDK is mobile-only is skipped when [isMobile] is false.
Future<AppContainer> buildAppContainer(
  AppEnv env, {
  required bool isMobile,
  AppLogger? logger,
}) async {
  final log =
      logger ??
      TalkerAppLogger(
        Talker(settings: TalkerSettings(useConsoleLogs: kDebugMode)),
      );

  final analytics = MultiAnalytics([LoggerAnalytics(log)], logger: log);
  final crash = MultiCrash([LoggerCrash(log)], logger: log);

  return AppContainer(
    logger: log,
    analytics: analytics,
    crash: crash,
    storage: SharedKeyValueStorage(await SharedPreferences.getInstance()),
    secureStorage: SecureKeyValueStorage(),
  );
}
