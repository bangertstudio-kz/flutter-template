import 'dart:async';

import 'package:kit_crash/src/base_crash.dart';
import 'package:kit_logger/kit_logger.dart';

/// Sends every call to all [children]. A child that throws is logged and
/// skipped: one broken provider never stops the others or the caller.
class MultiCrashReporter extends CrashReporter {
  MultiCrashReporter(this.children, {this.logger});

  final List<CrashReporter> children;
  final Logger? logger;

  /// Calls every child; a failure, sync or async, is logged and dropped. An
  /// async one must not escape: the zone handler would report it through
  /// this same object again, and loop.
  void _each(String what, FutureOr<void> Function(CrashReporter) call) {
    for (final child in children) {
      void log(Object e, StackTrace s) => logger?.error(
        '${child.runtimeType}.$what failed',
        error: e,
        stackTrace: s,
      );
      try {
        final result = call(child);
        if (result is Future<void>) result.catchError(log);
      } catch (e, s) {
        log(e, s);
      }
    }
  }

  @override
  Future<void> initialize() => Future.wait(
    children.map((child) async {
      try {
        await child.initialize();
      } catch (e, s) {
        logger?.error(
          '${child.runtimeType}.initialize failed',
          error: e,
          stackTrace: s,
        );
      }
    }),
  );

  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => _each('record', (c) => c.record(error, stack, params));

  @override
  void setUser(CrashUser user) => _each('setUser', (c) => c.setUser(user));

  @override
  void logout() => _each('logout', (c) => c.logout());
}
