import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [BaseAnalytics] over Facebook App Events. iOS and Android only.
///
/// The App ID and client token live in native config (see README), not here.
class FacebookAnalytics extends BaseAnalytics {
  final _events = FacebookAppEvents();

  @override
  Future<void> initialize() => _events.setAutoLogAppEventsEnabled(true);

  @override
  Future<void> logEvent(String name, [Map<String, Object?>? params]) =>
      _events.logEvent(name: name, parameters: params);

  @override
  Future<void> setUser(AnalyticsUser user) => _events.setUserID(user.userId);

  @override
  Future<void> logout() async {
    await _events.clearUserData();
    await _events.clearUserID();
  }
}
