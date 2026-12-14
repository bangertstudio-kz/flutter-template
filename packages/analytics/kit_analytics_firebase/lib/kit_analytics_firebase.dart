import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [BaseAnalytics] over Firebase Analytics. Construct only after
/// `initFirebase` returned true.
class FirebaseAnalyticsAdapter extends BaseAnalytics {
  FirebaseAnalytics get _fa => FirebaseAnalytics.instance;

  @override
  Future<void> initialize() => _fa.setAnalyticsCollectionEnabled(true);

  @override
  Future<void> logEvent(String name, [Map<String, Object?>? params]) =>
      _fa.logEvent(
        name: name,
        parameters: {
          // Firebase takes strings and numbers only.
          for (final MapEntry(:key, :value) in (params ?? {}).entries)
            if (value != null) key: value is num ? value : '$value',
        },
      );

  @override
  Future<void> setUser(AnalyticsUser user) async {
    // The id only: Firebase's terms forbid personal data in Analytics.
    await _fa.setUserId(id: user.userId);
    for (final MapEntry(:key, :value) in (user.attributes ?? {}).entries) {
      await _fa.setUserProperty(name: key, value: value);
    }
  }

  @override
  Future<void> logout() => _fa.setUserId(id: null);
}
