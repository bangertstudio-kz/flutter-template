import 'dart:async';

import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';

/// Runs a startup step the app can live without: a failure is logged and
/// reported, startup goes on, and the result is null.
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
    unawaited(
      Future.value(crash?.record(e, s, params: {'startup_step': step})),
    );
    return null;
  }
}
