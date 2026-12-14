import 'package:kit_analytics/src/analytics.dart';
import 'package:kit_logger/kit_logger.dart';

/// [Analytics] that sends every call to all its children at once.
///
/// Never throws: a child that fails is logged to [logger] and skipped, so one
/// broken provider never stops the others or the caller.
final class MultiAnalytics implements Analytics {
  /// Creates analytics that fans out to [children].
  MultiAnalytics(Iterable<Analytics> children, {required this.logger})
    : children = List.unmodifiable(children);

  /// The providers every call goes to.
  final List<Analytics> children;

  /// Where child failures are written.
  final Logger logger;

  Future<void> _all(String method, Future<void> Function(Analytics) call) =>
      Future.wait(
        children.map((child) async {
          try {
            await call(child);
          } on Object catch (e, s) {
            _failed(child, method, e, s);
          }
        }),
      );

  void _failed(Analytics child, String method, Object e, StackTrace s) => logger
      .error('${child.runtimeType}.$method failed', error: e, stackTrace: s);

  @override
  Future<void> initialize() => _all('initialize', (c) => c.initialize());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _all('logEvent', (c) => c.logEvent(name, params));

  @override
  Future<void> setUser(AnalyticsUser user) =>
      _all('setUser', (c) => c.setUser(user));

  @override
  Future<void> logout() => _all('logout', (c) => c.logout());
}
