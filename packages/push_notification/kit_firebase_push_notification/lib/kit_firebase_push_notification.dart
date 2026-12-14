import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_push_notification/kit_push_notification.dart';

/// [PushService] over Firebase Cloud Messaging.
///
/// Use only after `initFirebase` returned true: the first call reads
/// `FirebaseMessaging.instance`, which throws without a Firebase app.
final class FirebasePushService implements PushService {
  /// Creates the service; [vapidKey] is the Web Push key, used on web only.
  const FirebasePushService({this.vapidKey});

  /// The Web Push key; ignored on phones.
  final String? vapidKey;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  /// Always [PushProvider.fcm]: FCM wraps APNs on iOS and Web Push on web.
  @override
  PushProvider get provider => PushProvider.fcm;

  @override
  Future<PushPermission> permission() async =>
      _from((await _messaging.getNotificationSettings()).authorizationStatus);

  /// Asks through Firebase: on iOS this also registers for remote
  /// notifications, without which there is no APNs and so no FCM token.
  @override
  Future<PushPermission> requestPermission() async =>
      _from((await _messaging.requestPermission()).authorizationStatus);

  /// Returns the FCM token once permission is granted (on web, `getToken`
  /// would show the browser prompt itself). Null when Firebase has none yet,
  /// e.g. no APNs registration on a simulator.
  @override
  Future<String?> token() async {
    if (await permission() != PushPermission.granted) return null;
    try {
      return await _messaging.getToken(vapidKey: kIsWeb ? vapidKey : null);
    } on FirebaseException {
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<Map<String, String>> get onNotificationTap =>
      FirebaseMessaging.onMessageOpenedApp.map(_data);

  @override
  Future<Map<String, String>?> initialNotification() async =>
      switch (await _messaging.getInitialMessage()) {
        final message? => _data(message),
        null => null,
      };

  Map<String, String> _data(RemoteMessage message) =>
      message.data.map((k, v) => MapEntry(k, '$v'));

  PushPermission _from(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };
}
