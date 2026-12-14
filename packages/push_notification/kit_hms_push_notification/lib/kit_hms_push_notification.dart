import 'dart:async';
import 'dart:convert';

import 'package:huawei_push/huawei_push.dart';
import 'package:kit_push_notification/kit_push_notification.dart';

/// [PushService] over Huawei Push Kit, for Huawei phones without Google
/// services (AppGallery builds). Android only.
///
/// Push Kit has no permission prompt of its own: on Android 13+ the
/// POST_NOTIFICATIONS prompt is the OS's (`kit_notifications_local` asks
/// it). So [requestPermission] turns Push Kit on and reports [permission].
class HmsPushService implements PushService {
  HmsPushService({this.tokenTimeout = const Duration(seconds: 10)});

  /// How long [token] waits for Push Kit to answer.
  final Duration tokenTimeout;

  @override
  PushProvider get provider => PushProvider.hms;

  @override
  Future<void> initialize() async {}

  // ponytail: Push Kit reports no permission state; "granted" once it is
  // turned on. Read the OS setting via a permission plugin if that matters.
  @override
  Future<PushPermission> permission() async => PushPermission.granted;

  @override
  Future<PushPermission> requestPermission() async {
    await Push.turnOnPush();
    return permission();
  }

  /// Push Kit answers `getToken` on a stream, not as a return value.
  @override
  Future<String?> token() async {
    try {
      final next = Push.getTokenStream.first.timeout(tokenTimeout);
      Push.getToken('');
      final token = await next;
      return token.isEmpty ? null : token;
    } on Object {
      // No HMS Core on the device, no AppGallery config, or a timeout.
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh =>
      Push.getTokenStream.handleError((Object _) {});

  @override
  Stream<Map<String, String>> get onNotificationTap => Push
      .onNotificationOpenedApp
      .handleError((Object _) {})
      .map(hmsPayload)
      .where((p) => p != null)
      .cast<Map<String, String>>();

  @override
  Future<Map<String, String>?> initialNotification() async {
    try {
      return hmsPayload(await Push.getInitialNotification());
    } on Object {
      return null;
    }
  }
}

/// The data of a tapped Push Kit notification as one flat map: the
/// notification's `extras`, then the message's `data` (a JSON string in
/// Push Kit) on top. Null when there is nothing.
Map<String, String>? hmsPayload(Object? event) {
  if (event is! Map) return null;
  final out = <String, String>{};
  if (event['extras'] case final Map extras) {
    for (final MapEntry(:key, :value) in extras.entries) {
      if (value != null) out['$key'] = '$value';
    }
  }
  if (event['remoteMessage'] case {'data': final String data}) {
    try {
      if (jsonDecode(data) case final Map map) {
        for (final MapEntry(:key, :value) in map.entries) {
          if (value != null) out['$key'] = '$value';
        }
      }
    } on FormatException {
      // Not JSON: nothing to route on.
    }
  }
  return out.isEmpty ? null : out;
}
