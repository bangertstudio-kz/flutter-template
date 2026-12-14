import 'package:kit_crash/src/crash_reporter.dart';

/// [CrashReporter] that keeps every recorded error in [errors], for tests.
final class MockCrashReporter implements CrashReporter {
  /// Creates a reporter with nothing recorded.
  MockCrashReporter();

  /// Every recorded error, oldest first.
  final errors = <Object>[];

  /// The errors recorded with `fatal: true`, oldest first.
  final fatalErrors = <Object>[];

  @override
  Future<void> initialize() async {}

  @override
  void record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) {
    errors.add(error);
    if (fatal) fatalErrors.add(error);
  }

  @override
  Future<void> setUser(CrashUser user) async {}

  @override
  Future<void> logout() async {}
}
