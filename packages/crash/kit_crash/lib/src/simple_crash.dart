import 'package:kit_logger/kit_logger.dart';

import 'base_crash.dart';

/// Crash reporting that does nothing: the fallback when no provider is wired.
class NoopCrash extends BaseCrash {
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
class LoggerCrash extends BaseCrash {
  LoggerCrash(this._logger);

  final AppLogger _logger;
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
class MockCrash extends BaseCrash {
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
