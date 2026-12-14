import 'dart:async';

/// Who the events belong to, sent to every provider on sign-in.
class AnalyticsUser {
  const AnalyticsUser({
    required this.userId,
    this.email,
    this.phone,
    this.name,
    this.attributes,
  });

  final String userId;
  final String? email;
  final String? phone;
  final String? name;
  final Map<String, String>? attributes;
}

/// One analytics provider. Each kit_analytics_* package implements this.
abstract class BaseAnalytics {
  FutureOr<void> initialize();
  FutureOr<void> logEvent(String name, [Map<String, Object?>? params]);
  FutureOr<void> setUser(AnalyticsUser user);
  FutureOr<void> logout();
}
