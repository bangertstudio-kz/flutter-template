import 'dart:async';

import 'package:kit_crash/src/crash_reporter.dart';
import 'package:kit_logger/kit_logger.dart';

/// [CrashReporter] that sends every call to all its children.
///
/// Never throws: a child that fails is logged to [logger] and skipped, so one
/// broken provider never stops the others or the caller.
final class MultiCrashReporter implements CrashReporter {
  /// Creates a reporter that fans out to [children].
  MultiCrashReporter(Iterable<CrashReporter> children, {required this.logger})
    : children = List.unmodifiable(children);

  /// The providers every call goes to.
  final List<CrashReporter> children;

  /// Where child failures are written.
  final Logger logger;

  Future<void> _all(String method, Future<void> Function(CrashReporter) call) =>
      Future.wait(
        children.map((child) async {
          try {
            await call(child);
          } on Object catch (e, s) {
            _failed(child, method, e, s);
          }
        }),
      );

  void _failed(CrashReporter child, String method, Object e, StackTrace s) =>
      logger.error(
        '${child.runtimeType}.$method failed',
        error: e,
        stackTrace: s,
      );

  @override
  Future<void> initialize() => _all('initialize', (c) => c.initialize());

  /// Calls every child synchronously. A child's async failure is logged too:
  /// left to escape, it would reach the zone handler, which records it here
  /// again, and loop.
  @override
  void record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) {
    for (final child in children) {
      try {
        final result = child.record(error, stack, params: params, fatal: fatal);
        if (result is Future<void>) {
          result.catchError(
            (Object e, StackTrace s) => _failed(child, 'record', e, s),
          );
        }
      } on Object catch (e, s) {
        _failed(child, 'record', e, s);
      }
    }
  }

  @override
  Future<void> setUser(CrashUser user) =>
      _all('setUser', (c) => c.setUser(user));

  @override
  Future<void> logout() => _all('logout', (c) => c.logout());
}
