import 'dart:async';

import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';

/// Runs a startup step that the app can live without. A failure is logged and
/// reported, and startup goes on; the result is null then.
Future<T?> optional<T>(
  String step,
  FutureOr<T> Function() run, {
  required AppLogger logger,
  BaseCrash? crash,
}) async {
  try {
    return await run();
  } on Object catch (e, s) {
    logger.error('Startup: $step failed', error: e, stackTrace: s);
    crash?.record(e, s, {'startup_step': step});
    return null;
  }
}
