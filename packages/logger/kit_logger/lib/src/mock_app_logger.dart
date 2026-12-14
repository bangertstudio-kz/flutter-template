import 'package:kit_logger/src/app_logger.dart';

/// One line written to a [MockLogger]: its level, what it said, and the
/// channel it was on.
typedef MockLogEntry = ({String level, String message, String? channel});

/// [Logger] that keeps every entry in [entries] and writes nowhere.
final class MockLogger implements Logger {
  MockLogger();

  final entries = <MockLogEntry>[];

  void _add(String level, String message, {LogChannel? channel}) =>
      entries.add((level: level, message: message, channel: channel?.key));

  @override
  void debug(String message, {LogChannel? channel}) =>
      _add('debug', message, channel: channel);

  @override
  void info(String message, {LogChannel? channel}) =>
      _add('info', message, channel: channel);

  @override
  void warning(String message, {LogChannel? channel}) =>
      _add('warning', message, channel: channel);

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  }) => _add('error', message, channel: channel);
}
