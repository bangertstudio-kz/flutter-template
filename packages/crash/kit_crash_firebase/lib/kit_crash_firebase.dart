import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:kit_crash/kit_crash.dart';

/// [CrashReporter] over Firebase Crashlytics. iOS and Android only.
///
/// Use only after `initFirebase` returned true: the first call reads
/// `FirebaseCrashlytics.instance`, which throws without a Firebase app.
final class FirebaseCrashReporter implements CrashReporter {
  /// Creates the provider.
  const FirebaseCrashReporter();

  FirebaseCrashlytics get _crashlytics => FirebaseCrashlytics.instance;

  @override
  Future<void> initialize() =>
      _crashlytics.setCrashlyticsCollectionEnabled(true);

  /// Records [error] (fatal or not), with [params] as `key: value` lines.
  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) => _crashlytics.recordError(
    error,
    stack,
    fatal: fatal,
    information: [
      for (final MapEntry(:key, :value) in (params ?? {}).entries)
        '$key: $value',
    ],
  );

  @override
  Future<void> setUser(CrashUser user) =>
      _crashlytics.setUserIdentifier(user.userId);

  @override
  Future<void> logout() => _crashlytics.setUserIdentifier('');
}
