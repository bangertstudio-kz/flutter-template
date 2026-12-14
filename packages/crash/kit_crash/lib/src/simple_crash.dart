import 'package:kit_crash/src/base_crash.dart';
import 'package:kit_logger/kit_logger.dart';

/// Crash reporting that does nothing: the fallback when no provider is wired.
class NoopCrashReporter extends CrashReporter {
  @override
  void initialize() {}
  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) {}
  @override
  void setUser(CrashUser user) {}
  @override
  void logout() {}
}

/// Errors written to the log as errors.
class LoggerCrashReporter extends CrashReporter {
  LoggerCrashReporter(this._logger);

  final Logger _logger;
  static const _channel = LogChannel('crash', title: 'Crash');

  @override
  void initialize() {}

  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => _logger.error(
    '${params ?? ''}',
    error: error,
    stackTrace: stack,
    channel: _channel,
  );

  @override
  void setUser(CrashUser user) =>
      _logger.info('user ${user.userId}', channel: _channel);

  @override
  void logout() => _logger.info('logout', channel: _channel);
}

/// Keeps every recorded error in [errors], for tests.
class MockCrashReporter extends CrashReporter {
  final errors = <Object>[];

  @override
  void initialize() {}
  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => errors.add(error);
  @override
  void setUser(CrashUser user) {}
  @override
  void logout() {}
}
