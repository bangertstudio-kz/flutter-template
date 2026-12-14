import 'package:kit_analytics/src/analytics.dart';

/// [Analytics] that does nothing: the fallback when no provider is wired.
final class NoopAnalytics implements Analytics {
  /// Creates analytics that does nothing.
  const NoopAnalytics();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}

  @override
  Future<void> setUser(AnalyticsUser user) async {}

  @override
  Future<void> logout() async {}
}
