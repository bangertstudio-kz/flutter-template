import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_push_notification/kit_push_notification.dart';

/// [PushService] over Firebase Cloud Messaging. Construct only after
/// `initFirebase` returned true.
class FirebasePushService implements PushService {
  FirebasePushService({this.vapidKey});

  /// Web Push key; ignored on phones.
  final String? vapidKey;

  FirebaseMessaging get _m => FirebaseMessaging.instance;

  /// FCM tokens, on iOS too (FCM wraps APNs); Web Push keys are FCM's as well.
  @override
  PushProvider get provider => PushProvider.fcm;

  @override
  Future<void> initialize() async {}

  @override
  Future<PushPermission> permission() async =>
      _from((await _m.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> requestPermission() async =>
      // Through Firebase: on iOS this also registers for remote
      // notifications, without which there is no APNs and so no FCM token.
      _from((await _m.requestPermission()).authorizationStatus);

  @override
  Future<String?> token() async {
    // Only once granted: on web getToken would pop the browser prompt itself.
    if (await permission() != PushPermission.granted) return null;
    try {
      return await _m.getToken(vapidKey: kIsWeb ? vapidKey : null);
    } on Object catch (e) {
      // No APNs registration yet (e.g. a simulator): no token is a normal state.
      debugPrint('FCM token unavailable: $e');
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh => _m.onTokenRefresh;

  @override
  Stream<Map<String, String>> get onNotificationTap =>
      FirebaseMessaging.onMessageOpenedApp.map(_data);

  @override
  Future<Map<String, String>?> initialNotification() async =>
      switch (await _m.getInitialMessage()) {
        final m? => _data(m),
        null => null,
      };

  Map<String, String> _data(RemoteMessage m) =>
      m.data.map((k, v) => MapEntry(k, '$v'));

  PushPermission _from(AuthorizationStatus s) => switch (s) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };
}
