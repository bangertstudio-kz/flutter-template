/// Where the app writes what it is doing.
///
/// Nothing here names a package. The app's logger comes from an adapter
/// package (`kit_logger_talker`); another is one more implementation of this, and
/// nothing that writes to it changes.
///
/// An entry may name a [LogChannel] - a part of the app a viewer can show on
/// its own, such as the location stack. Without one it is an ordinary line.
abstract interface class AppLogger {
  void debug(String message, {LogChannel? channel});

  void info(String message, {LogChannel? channel});

  void warning(String message, {LogChannel? channel});

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  });
}

/// A part of the app whose entries a log viewer can group and filter apart
/// from the rest: [key] is what it filters by, [title] what an entry is
/// labelled with.
class LogChannel {
  const LogChannel(this.key, {required this.title});

  final String key;
  final String title;
}
