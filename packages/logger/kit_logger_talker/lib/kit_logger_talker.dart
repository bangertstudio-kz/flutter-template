import 'package:kit_logger/kit_logger.dart';
import 'package:talker/talker.dart' hide TalkerLogger;

// The debug log screen needs the Talker itself.
export 'package:talker/talker.dart' show Talker, TalkerSettings;

/// [Logger] over Talker.
///
/// An entry on a [LogChannel] goes under the channel's key and title, so a
/// viewer can show the channel on its own.
final class TalkerLogger implements Logger {
  TalkerLogger(this.talker);

  final Talker talker;

  /// The channels already told to Talker.
  final _channels = <String>{};

  /// Tells Talker about a channel the first time it is written to: its title
  /// - Talker labels an entry with the title it holds for the key, whatever
  /// the entry itself says - and its key, which the viewer's filter lists.
  void _register(LogChannel channel) {
    if (!_channels.add(channel.key)) return;
    talker.settings
      ..titles[channel.key] = channel.title
      ..registerKeys([channel.key]);
  }

  @override
  void debug(String message, {LogChannel? channel}) =>
      _write(message, LogLevel.debug, channel);

  @override
  void info(String message, {LogChannel? channel}) =>
      _write(message, LogLevel.info, channel);

  @override
  void warning(String message, {LogChannel? channel}) =>
      _write(message, LogLevel.warning, channel);

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  }) => _write(message, LogLevel.error, channel, error, stackTrace);

  void _write(
    String message,
    LogLevel level,
    LogChannel? channel, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (channel != null) {
      _register(channel);
      talker.logCustom(
        TalkerLog(
          message,
          key: channel.key,
          title: channel.title,
          logLevel: level,
          exception: error,
          stackTrace: stackTrace,
        ),
      );
      return;
    }
    switch (level) {
      case LogLevel.debug || LogLevel.verbose:
        talker.debug(message);
      case LogLevel.info:
        talker.info(message);
      case LogLevel.warning:
        talker.warning(message);
      case LogLevel.error || LogLevel.critical:
        talker.error(message, error, stackTrace);
    }
  }
}
