import 'package:kit_logger/src/logger.dart';

/// One entry recorded by [MockLogger].
typedef MockLogEntry = ({
  LogLevel level,
  String message,
  String? channel,
  Object? error,
});

/// A [Logger] that records every entry in [entries] and writes nowhere.
final class MockLogger implements Logger {
  /// The entries written so far, oldest first.
  final entries = <MockLogEntry>[];

  void _add(
    LogLevel level,
    String message,
    LogChannel? channel, [
    Object? error,
  ]) => entries.add((
    level: level,
    message: message,
    channel: channel?.key,
    error: error,
  ));

  @override
  void debug(String message, {LogChannel? channel}) =>
      _add(LogLevel.debug, message, channel);

  @override
  void info(String message, {LogChannel? channel}) =>
      _add(LogLevel.info, message, channel);

  @override
  void warning(String message, {LogChannel? channel}) =>
      _add(LogLevel.warning, message, channel);

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  }) => _add(LogLevel.error, message, channel, error);
}
