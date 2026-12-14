import 'dart:async';

/// Who the crashes belong to, sent to every provider on sign-in.
class CrashUser {
  const CrashUser({
    required this.userId,
    this.email,
    this.phone,
    this.attributes,
  });

  final String userId;
  final String? email;
  final String? phone;
  final Map<String, String>? attributes;
}

/// One crash reporting provider. Each kit_crash_* package implements this.
abstract class CrashReporter {
  FutureOr<void> initialize();

  /// May complete asynchronously; callers need not await it.
  FutureOr<void> record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]);
  FutureOr<void> setUser(CrashUser user);
  FutureOr<void> logout();
}
