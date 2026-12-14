/// Writes what the app is doing to a log.
abstract interface class Logger {
  /// Writes a [LogLevel.debug] entry.
  void debug(String message, {LogChannel? channel});

  /// Writes a [LogLevel.info] entry.
  void info(String message, {LogChannel? channel});

  /// Writes a [LogLevel.warning] entry.
  void warning(String message, {LogChannel? channel});

  /// Writes a [LogLevel.error] entry with the [error] and [stackTrace] behind it.
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    LogChannel? channel,
  });
}

/// The severity of a log entry.
enum LogLevel {
  /// Details for the developer; noise in production.
  debug,

  /// A normal event worth keeping.
  info,

  /// Something odd that the app recovered from.
  warning,

  /// A failure.
  error,
}

/// A named group of entries that a log viewer can filter on.
class LogChannel {
  /// Creates a channel filtered by [key] and labelled with [title].
  const LogChannel(this.key, {required this.title});

  /// The id a viewer filters by.
  final String key;

  /// The label shown next to each entry.
  final String title;
}
