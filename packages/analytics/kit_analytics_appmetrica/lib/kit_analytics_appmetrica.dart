import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [BaseAnalytics] over AppMetrica. iOS and Android only.
class AppMetricaAnalytics extends BaseAnalytics {
  AppMetricaAnalytics({required this.apiKey});

  final String apiKey;

  @override
  Future<void> initialize() =>
      AppMetrica.activate(AppMetricaConfig(apiKey, locationTracking: false));

  @override
  Future<void> logEvent(String name, [Map<String, Object?>? params]) =>
      // With the parameters: a bare `reportEvent` drops them.
      AppMetrica.reportEventWithMap(name, {
        for (final MapEntry(:key, :value) in (params ?? {}).entries)
          key: ?value,
      });

  @override
  Future<void> setUser(AnalyticsUser user) =>
      AppMetrica.setUserProfileID(user.userId);

  @override
  Future<void> logout() => AppMetrica.setUserProfileID(null);
}
