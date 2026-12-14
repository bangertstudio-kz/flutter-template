/// Push notifications: [PushService] interface plus [NoopPushService].
library;

/// Whether the user lets the app show notifications.
enum PushPermission { granted, denied, notDetermined }

/// Which service a device token belongs to, so the backend knows how to
/// deliver: FCM API, Huawei Push Kit, APNs or Web Push. Send it with the
/// token.
enum PushProvider { fcm, hms, apns, webPush, none }

/// One push provider. Each kit_push_* package implements this.
abstract interface class PushService {
  /// Tags [token] for the backend.
  PushProvider get provider;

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
class NoopPushService implements PushService {
  const NoopPushService();

  @override
  PushProvider get provider => PushProvider.none;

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
