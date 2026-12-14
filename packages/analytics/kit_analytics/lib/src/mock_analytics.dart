import 'package:kit_analytics/src/analytics.dart';

/// [Analytics] that keeps every call, for tests.
final class MockAnalytics implements Analytics {
  /// Creates analytics with nothing recorded.
  MockAnalytics();

  /// Every logged event, oldest first.
  final events = <({String name, Map<String, Object>? params})>[];

  /// The user from the last [setUser], or null after [logout].
  AnalyticsUser? user;

  /// Whether [initialize] was called.
  bool initialized = false;

  @override
  Future<void> initialize() async => initialized = true;

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async =>
      events.add((name: name, params: params));

  @override
  Future<void> setUser(AnalyticsUser user) async => this.user = user;

  @override
  Future<void> logout() async => user = null;
}
