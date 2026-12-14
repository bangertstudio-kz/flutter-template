/// Push notifications: [PushService] interface plus [NoopPush].
library;

/// Whether the user lets the app show notifications.
enum PushPermission { granted, denied, notDetermined }

/// One push provider. Each kit_push_* package implements this.
abstract interface class PushService {
  Future<void> initialize();
  Future<PushPermission> permission();

  /// Shows the system prompt (if the OS still allows it) and returns the result.
  Future<PushPermission> requestPermission();

  /// The device token, or null until permission is granted.
  Future<String?> token();
  Stream<String> get onTokenRefresh;

  /// The data payload of a notification the user tapped while the app ran.
  Stream<Map<String, String>> get onNotificationTap;

  /// The payload of the notification that launched the app, if any.
  Future<Map<String, String>?> initialNotification();
}

/// Push that does nothing: the fallback when no provider is wired.
class NoopPush implements PushService {
  const NoopPush();

  @override
  Future<void> initialize() async {}
  @override
  Future<PushPermission> permission() async => PushPermission.denied;
  @override
  Future<PushPermission> requestPermission() async => PushPermission.denied;
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<Map<String, String>> get onNotificationTap => const Stream.empty();
  @override
  Future<Map<String, String>?> initialNotification() async => null;
}
