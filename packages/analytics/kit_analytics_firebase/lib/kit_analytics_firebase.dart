import 'package:firebase_analytics/firebase_analytics.dart' as firebase;
import 'package:kit_analytics/kit_analytics.dart';

/// [Analytics] over Firebase Analytics.
///
/// Use only after `initFirebase` returned true: the first call reads
/// `FirebaseAnalytics.instance`, which throws without a Firebase app.
final class FirebaseAnalytics implements Analytics {
  /// Creates the provider.
  const FirebaseAnalytics();

  firebase.FirebaseAnalytics get _analytics =>
      firebase.FirebaseAnalytics.instance;

  @override
  Future<void> initialize() => _analytics.setAnalyticsCollectionEnabled(true);

  /// Logs the event; values other than numbers are sent as strings, the only
  /// other type Firebase takes.
  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _analytics.logEvent(
        name: name,
        parameters: params?.map((k, v) => MapEntry(k, v is num ? v : '$v')),
      );

  /// Sets the user id and the attributes as user properties. The email is
  /// not sent: Firebase's terms forbid personal data in Analytics.
  @override
  Future<void> setUser(AnalyticsUser user) async {
    await _analytics.setUserId(id: user.userId);
    for (final MapEntry(:key, :value) in (user.attributes ?? {}).entries) {
      await _analytics.setUserProperty(name: key, value: value);
    }
  }

  @override
  Future<void> logout() => _analytics.setUserId(id: null);
}
