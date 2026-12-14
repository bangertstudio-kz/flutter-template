import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';

CrashReporter? _crash;

/// Sends framework errors (build, layout, paint), errors the engine catches
/// outside any zone, and [reportZoneError]'s to [crash].
void reportUncaughtErrors(CrashReporter crash) {
  _crash = crash;
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crash.record(details.exception, details.stack, fatal: true);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crash.record(error, stack, fatal: true);
    return true;
  };
}

/// The root zone's error handler: the crash reporter once there is one.
void reportZoneError(Object error, StackTrace stack) {
  if (_crash case final crash?) {
    crash.record(error, stack, fatal: true);
  } else {
    debugPrint('Uncaught before startup finished: $error\n$stack');
  }
}
