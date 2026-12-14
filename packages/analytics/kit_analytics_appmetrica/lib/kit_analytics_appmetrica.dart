import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [Analytics] over AppMetrica. iOS and Android only.
final class AppMetricaAnalytics implements Analytics {
  /// Creates the provider for the AppMetrica [apiKey].
  const AppMetricaAnalytics({required this.apiKey});

  /// The AppMetrica API key.
  final String apiKey;

  /// Activates AppMetrica; activating it again with the same key, as
  /// `kit_crash_appmetrica` does, is harmless.
  @override
  Future<void> initialize() =>
      AppMetrica.activate(AppMetricaConfig(apiKey, locationTracking: false));

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      AppMetrica.reportEventWithMap(name, params);

  @override
  Future<void> setUser(AnalyticsUser user) =>
      AppMetrica.setUserProfileID(user.userId);

  @override
  Future<void> logout() => AppMetrica.setUserProfileID(null);
}
