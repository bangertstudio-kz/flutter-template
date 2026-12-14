import 'app_logger.dart';

/// An [AppLogger] that silently ignores all log entries.
///
/// Used in release builds so that no log messages are processed,
/// stored in memory, or printed.
final class NoopAppLogger implements AppLogger {
  const NoopAppLogger();

  @override
  void debug(String message, {LogChannel? channel}) {}

  @override
  void info(String message, {LogChannel? channel}) {}

  @override
  void warning(String message, {LogChannel? channel}) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  }) {}
}
