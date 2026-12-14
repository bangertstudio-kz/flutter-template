/// [Logger] over Talker.
library;

import 'package:kit_logger/kit_logger.dart' hide LogLevel;
import 'package:talker/talker.dart' hide TalkerLogger;

// The debug log screen needs the Talker itself.
export 'package:talker/talker.dart' show Talker, TalkerSettings;

/// A [Logger] that writes to a [Talker].
///
/// An entry on a [LogChannel] goes under the channel's key and title, so a
/// viewer can filter on it.
final class TalkerLogger implements Logger {
  /// Creates a logger that writes to [talker].
  TalkerLogger(this.talker);

  /// The Talker every entry goes to.
  final Talker talker;

  /// Keys of the channels already registered with Talker.
  final _channels = <String>{};

  @override
  void debug(String message, {LogChannel? channel}) =>
      _write(LogLevel.debug, message, channel: channel);

  @override
  void info(String message, {LogChannel? channel}) =>
      _write(LogLevel.info, message, channel: channel);

  @override
  void warning(String message, {LogChannel? channel}) =>
      _write(LogLevel.warning, message, channel: channel);

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  }) => _write(
    LogLevel.error,
    message,
    channel: channel,
    error: error,
    stackTrace: stackTrace,
  );

  void _write(
    LogLevel level,
    String message, {
    LogChannel? channel,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (channel == null) {
      talker.log(
        message,
        logLevel: level,
        exception: error,
        stackTrace: stackTrace,
      );
      return;
    }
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
  }

  /// Registers [channel] with Talker on first use: Talker labels an entry
  /// with the title it holds for the key, and its viewer filters by key.
  void _register(LogChannel channel) {
    if (!_channels.add(channel.key)) return;
    talker.settings
      ..titles[channel.key] = channel.title
      ..registerKeys([channel.key]);
  }
}
