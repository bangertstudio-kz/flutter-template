import 'package:kit_crash/src/crash_reporter.dart';
import 'package:kit_logger/kit_logger.dart';

/// [CrashReporter] that writes every recorded error to the log as an error.
final class LoggerCrashReporter implements CrashReporter {
  /// Creates a reporter that writes to [_logger].
  const LoggerCrashReporter(this._logger);

  final Logger _logger;
  static const _channel = LogChannel('crash', title: 'Crash');

  @override
  Future<void> initialize() async {}

  @override
  void record(Object error, StackTrace? stack, [Map<String, Object>? params]) =>
      _logger.error(
        params == null ? 'Recorded error' : 'Recorded error $params',
        error: error,
        stackTrace: stack,
        channel: _channel,
      );

  @override
  Future<void> setUser(CrashUser user) async =>
      _logger.info('user ${user.userId}', channel: _channel);

  @override
  Future<void> logout() async => _logger.info('logout', channel: _channel);
}
