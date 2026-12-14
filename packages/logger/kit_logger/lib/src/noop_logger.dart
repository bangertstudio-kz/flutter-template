import 'package:kit_logger/src/logger.dart';

/// A [Logger] that drops every entry: for tests that do not check logs, and
/// for opting out of logging.
final class NoopLogger implements Logger {
  /// Creates a logger that writes nothing.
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
