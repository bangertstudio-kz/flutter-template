import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [Analytics] over Facebook App Events. iOS and Android only.
///
/// The App ID, the client token and automatic event logging are native
/// config (see README), not Dart.
final class FacebookAnalytics implements Analytics {
  /// Creates the provider.
  FacebookAnalytics();

  final _events = FacebookAppEvents();

  /// Does nothing: the SDK starts from the native config.
  @override
  Future<void> initialize() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _events.logEvent(name: name, parameters: params);

  @override
  Future<void> setUser(AnalyticsUser user) => _events.setUserID(user.userId);

  /// Clears the user id and the user data set on the SDK.
  @override
  Future<void> logout() async {
    await _events.clearUserData();
    await _events.clearUserID();
  }
}
