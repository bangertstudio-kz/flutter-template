/// Push notifications behind one interface: [PushService] and
/// [NoopPushService]. Providers live in `kit_<provider>_push_notification`
/// packages.
library;

/// Whether the user lets the app show notifications.
enum PushPermission {
  /// Notifications are allowed.
  granted,

  /// The user turned notifications off; only the system settings undo it.
  denied,

  /// The user was not asked yet.
  notDetermined,
}

/// Which service a device token belongs to, so the backend knows how to
/// deliver it. Send it with the token.
enum PushProvider {
  /// Firebase Cloud Messaging, on iOS too (FCM wraps APNs).
  fcm,

  /// Huawei Push Kit.
  hms,

  /// No push service: there is no token.
  none,
}

/// One push provider. Each `kit_<provider>_push_notification` package
/// implements this.
abstract interface class PushService {
  /// The service the [token] belongs to.
  PushProvider get provider;

  /// Reads the current permission without asking the user.
  Future<PushPermission> permission();

  /// Shows the system prompt (if the OS still allows it) and returns the
  /// result.
  Future<PushPermission> requestPermission();

  /// Returns the device token, or null until permission is granted or when
  /// the device cannot get one.
  Future<String?> token();

  /// Emits a new token whenever the service replaces the old one.
  Stream<String> get onTokenRefresh;

  /// Emits the data payload of a notification the user tapped while the app
  /// ran.
  Stream<Map<String, String>> get onNotificationTap;

  /// Returns the payload of the notification that launched the app, if any.
  Future<Map<String, String>?> initialNotification();
}

/// [PushService] that does nothing: the fallback when no provider is wired.
final class NoopPushService implements PushService {
  /// Creates a service that does nothing.
  const NoopPushService();

  @override
  PushProvider get provider => PushProvider.none;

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
