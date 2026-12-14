import 'package:kit_logger/src/app_logger.dart';

/// An [Logger] that silently ignores all log entries.
///
/// Used in release builds so that no log messages are processed,
/// stored in memory, or printed.
final class NoopLogger implements Logger {
  const NoopLogger();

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
