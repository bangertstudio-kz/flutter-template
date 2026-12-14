/// Local notifications: permission, scheduling and cancelling. What to
/// schedule and when stays in the app. Providers live in
/// `kit_notifications_<provider>`.
abstract interface class LocalNotifications {
  /// Prepares the provider (time zones, channels). Asks no permission: call
  /// [requestPermission] behind a button.
  Future<void> init();

  /// Shows the system prompt where there is one; whether notifications may
  /// be shown now.
  Future<bool> requestPermission();

  /// Shows [title]/[body] at [at]; [payload] comes back when it is tapped.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}
