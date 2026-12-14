/// Who the events belong to, sent to every provider on sign-in.
final class AnalyticsUser {
  /// Creates a user; only [userId] is required.
  const AnalyticsUser({required this.userId, this.attributes});

  /// The app's own opaque id for the user (a database id or UUID), never an
  /// email, phone number or name: analytics gets no personal data.
  final String userId;

  /// Extra user properties, such as the plan or the sign-up source; nothing
  /// that identifies a person.
  final Map<String, String>? attributes;
}

/// One analytics provider. Each `kit_analytics_<provider>` package implements
/// this.
///
/// Methods complete with the provider's own error when its SDK fails; wrap
/// providers in `MultiAnalytics` so the caller never sees one.
abstract interface class Analytics {
  /// Starts the provider's SDK. Called once, at startup.
  Future<void> initialize();

  /// Logs the event [name] with optional [params].
  Future<void> logEvent(String name, [Map<String, Object>? params]);

  /// Attaches the following events to [user].
  Future<void> setUser(AnalyticsUser user);

  /// Detaches the following events from the signed-in user.
  Future<void> logout();
}
