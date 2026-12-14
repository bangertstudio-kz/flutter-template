import 'dart:async';

import 'package:app/di/app_container.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';

/// Runs a startup step that the app can live without. A failure is logged and
/// reported, and startup goes on; the result is null then.
Future<T?> optional<T>(
  String step,
  FutureOr<T> Function() run, {
  required Logger logger,
  CrashReporter? crash,
}) async {
  try {
    return await run();
  } on Object catch (e, s) {
    logger.error('Startup: $step failed', error: e, stackTrace: s);
    crash?.record(e, s, {'startup_step': step});
    return null;
  }
}

/// Starts every service that needs it, in order. Each step is [optional]:
/// one failing SDK never keeps the app from starting.
Future<void> initServices(AppContainer c) async {
  Future<void> step(String name, FutureOr<void> Function() run) =>
      optional(name, run, logger: c.logger, crash: c.crash);

  // Crash first, so the steps after it are reported.
  await step('crash', c.crash.initialize);
  await step('analytics', c.analytics.initialize);
  await step(
    'settings',
    () => Future.wait([c.themeMode.load(), c.locale.load()]),
  );
  await step('notifications', c.notifications.init);
  // in_app_purchase must listen from startup, or purchases never complete.
  await step('purchases', c.purchases.initialize);
  await step('push', c.push.initialize);
}
