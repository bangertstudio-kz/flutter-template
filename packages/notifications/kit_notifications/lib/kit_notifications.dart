/// Local notifications: permission, scheduling and cancelling behind
/// [LocalNotifications], plus [NoopLocalNotifications] where there is no
/// provider. What to schedule and when stays in the app. Providers live in
/// `kit_notifications_<provider>`.
library;

/// One local-notifications provider.
abstract interface class LocalNotifications {
  /// Prepares the provider (time zones, channels); safe to call twice. Asks
  /// no permission: call [requestPermission] behind a button.
  Future<void> initialize();

  /// Shows the system prompt where there is one; returns whether
  /// notifications may be shown now.
  Future<bool> requestPermission();

  /// Shows [title]/[body] at [at]; [payload] comes back when it is tapped.
  /// Scheduling with an existing [id] replaces that notification.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  });

  /// Cancels the notification with [id], shown or scheduled; unknown ids
  /// are ignored.
  Future<void> cancel(int id);

  /// Cancels every notification of this app, shown or scheduled.
  Future<void> cancelAll();
}

/// [LocalNotifications] that shows nothing: the fallback on web and where
/// no provider is wired.
final class NoopLocalNotifications implements LocalNotifications {
  /// Creates the no-op notifications.
  const NoopLocalNotifications();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}
}
