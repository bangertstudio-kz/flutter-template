import 'package:kit_analytics/src/base_analytics.dart';
import 'package:kit_logger/kit_logger.dart';

/// Events written to the log, so every event can be seen while it is added.
class LoggerAnalytics extends Analytics {
  LoggerAnalytics(this._logger);

  final Logger _logger;
  static const _channel = LogChannel('analytics', title: 'Analytics');

  @override
  void initialize() {}

  @override
  void logEvent(String name, [Map<String, Object?>? params]) =>
      _logger.info('$name ${params ?? {}}', channel: _channel);

  @override
  void setUser(AnalyticsUser user) =>
      _logger.info('user ${user.userId}', channel: _channel);

  @override
  void logout() => _logger.info('logout', channel: _channel);
}
