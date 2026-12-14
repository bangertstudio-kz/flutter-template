import 'dart:async';

/// Who the crashes belong to, sent to every provider on sign-in.
final class CrashUser {
  /// Creates a user from its [userId].
  const CrashUser({required this.userId});

  /// The app's own opaque id for the user (a database id or UUID), never an
  /// email, phone number or name: look the person up in your own backend.
  final String userId;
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
