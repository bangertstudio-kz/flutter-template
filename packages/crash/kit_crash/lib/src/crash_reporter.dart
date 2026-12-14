import 'dart:async';

/// Who the crashes belong to, sent to every provider on sign-in.
final class CrashUser {
  /// Creates a user; only [userId] is required.
  const CrashUser({required this.userId, this.email});

  /// The app's own id for the user.
  final String userId;

  /// The user's email, for providers that show it next to a crash.
  final String? email;
}

/// One crash reporting provider. Each `kit_crash_<provider>` package
/// implements this.
///
/// Methods complete with the provider's own error when its SDK fails; wrap
/// providers in `MultiCrashReporter` so the caller never sees one.
abstract interface class CrashReporter {
  /// Starts the provider's SDK. Called once, at startup.
  Future<void> initialize();

  /// Records [error] with its [stack] and optional [params].
  ///
  /// [fatal] marks an error nothing caught (the app's zone, `FlutterError`
  /// and `PlatformDispatcher` handlers); the default is a handled, non-fatal
  /// error.
  ///
  /// Returns `FutureOr`, not `Future`: the app's zone and `FlutterError`
  /// handlers call it synchronously and must not wait on, or be handed, a
  /// future that could fail into the same handler. Callers need not await it.
  FutureOr<void> record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  });

  /// Attaches the following reports to [user].
  Future<void> setUser(CrashUser user);

  /// Detaches the following reports from the signed-in user.
  Future<void> logout();
}
