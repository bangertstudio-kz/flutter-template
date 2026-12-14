import 'package:kit_analytics/src/base_analytics.dart';

/// Analytics that does nothing: the fallback when no provider is wired.
class NoopAnalytics extends Analytics {
  @override
  void initialize() {}
  @override
  void logEvent(String name, [Map<String, Object?>? params]) {}
  @override
  void setUser(AnalyticsUser user) {}
  @override
  void logout() {}
}
