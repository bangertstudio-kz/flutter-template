import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:kit_crash/kit_crash.dart';

/// [CrashReporter] over Firebase Crashlytics. Construct only after
/// `initFirebase` returned true. iOS and Android only.
class FirebaseCrashReporter extends CrashReporter {
  FirebaseCrashlytics get _fc => FirebaseCrashlytics.instance;

  @override
  Future<void> initialize() => _fc.setCrashlyticsCollectionEnabled(true);

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => _fc.recordError(
    error,
    stack,
    information: [
      for (final MapEntry(:key, :value) in (params ?? {}).entries)
        '$key: $value',
    ],
  );

  @override
  Future<void> setUser(CrashUser user) => _fc.setUserIdentifier(user.userId);

  @override
  Future<void> logout() => _fc.setUserIdentifier('');
}
