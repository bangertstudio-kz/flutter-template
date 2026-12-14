import 'package:kit_analytics/src/analytics.dart';
import 'package:kit_logger/kit_logger.dart';

/// [Analytics] that writes every call to the log, to see events while adding
/// them.
final class LoggerAnalytics implements Analytics {
  /// Creates analytics that writes to [_logger].
  const LoggerAnalytics(this._logger);

  final Logger _logger;
  static const _channel = LogChannel('analytics', title: 'Analytics');

  @override
  Future<void> initialize() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async =>
      _logger.info('$name ${params ?? {}}', channel: _channel);

  @override
  Future<void> setUser(AnalyticsUser user) async =>
      _logger.info('user ${user.userId}', channel: _channel);

  @override
  Future<void> logout() async => _logger.info('logout', channel: _channel);
}
