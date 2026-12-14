import 'package:kit_crash/src/crash_reporter.dart';

/// [CrashReporter] that does nothing: the fallback when no provider is wired.
final class NoopCrashReporter implements CrashReporter {
  /// Creates a reporter that does nothing.
  const NoopCrashReporter();

  @override
  Future<void> initialize() async {}

  @override
  void record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) {}

  @override
  Future<void> setUser(CrashUser user) async {}

  @override
  Future<void> logout() async {}
}
