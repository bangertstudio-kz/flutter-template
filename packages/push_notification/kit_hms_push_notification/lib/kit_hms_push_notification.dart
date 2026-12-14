import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:huawei_push/huawei_push.dart';
import 'package:kit_push_notification/kit_push_notification.dart';

/// [PushService] over Huawei Push Kit, for Huawei phones without Google
/// services (AppGallery builds). Android only.
///
/// Push Kit has no permission prompt of its own: on Android 13+ the
/// POST_NOTIFICATIONS prompt is the OS's (`kit_notifications_local` asks
/// it). So [requestPermission] turns Push Kit on and reports [permission].
final class HmsPushService implements PushService {
  /// Creates the service; [token] waits up to [tokenTimeout].
  const HmsPushService({this.tokenTimeout = const Duration(seconds: 10)});

  /// How long [token] waits for Push Kit to answer.
  final Duration tokenTimeout;

  @override
  PushProvider get provider => PushProvider.hms;

  /// Always [PushPermission.granted].
  ///
  /// Limitation: Push Kit reports no permission state, and the OS setting is
  /// not read; use a permission plugin if the real state matters.
  @override
  Future<PushPermission> permission() async => PushPermission.granted;

  /// Turns Push Kit on and returns [permission]. Throws the
  /// [PlatformException] of Push Kit when it fails.
  @override
  Future<PushPermission> requestPermission() async {
    await Push.turnOnPush();
    return permission();
  }

  /// Requests a token and waits for it on Push Kit's token stream. Null
  /// without HMS Core or AppGallery config, when Push Kit fails, or after
  /// [tokenTimeout].
  @override
  Future<String?> token() async {
    final failed = Completer<String?>();
    final next = Push.getTokenStream.first;
    // Push.getToken drops the channel's future; in its own zone that error
    // ends the wait instead of reaching the app's uncaught-error handler.
    runZonedGuarded(() => Push.getToken(''), (_, _) {
      if (!failed.isCompleted) failed.complete(null);
    });
    final String? token;
    try {
      token = await Future.any([next, failed.future]).timeout(tokenTimeout);
    } on TimeoutException {
      return null;
    } on PlatformException {
      return null;
    }
    return token == null || token.isEmpty ? null : token;
  }

  /// New tokens; Push Kit errors on the stream are dropped.
  @override
  Stream<String> get onTokenRefresh => Push.getTokenStream.handleError(
    (_) {},
    test: (e) => e is PlatformException,
  );

  /// Payloads of tapped notifications, see [hmsPayload]; Push Kit errors and
  /// unreadable events are dropped.
  @override
  Stream<Map<String, String>> get onNotificationTap => Push
      .onNotificationOpenedApp
      .handleError(
        (_) {},
        test: (e) => e is PlatformException || e is FormatException,
      )
      .map(hmsPayload)
      .where((p) => p != null)
      .cast<Map<String, String>>();

  /// The payload that launched the app, or null when there is none or Push
  /// Kit fails.
  @override
  Future<Map<String, String>?> initialNotification() async {
    final Object? event;
    try {
      event = await Push.getInitialNotification();
    } on PlatformException {
      return null;
    }
    return hmsPayload(event);
  }
}

/// The data of a tapped Push Kit notification as one flat map: the
/// notification's `extras`, then the message's `data` (a JSON string in
/// Push Kit) on top. Null when there is nothing.
Map<String, String>? hmsPayload(Object? event) {
  if (event is! Map) return null;
  final out = <String, String>{};
  void addAll(Map<Object?, Object?> map) {
    for (final MapEntry(:key, :value) in map.entries) {
      if (value != null) out['$key'] = '$value';
    }
  }

  if (event['extras'] case final Map<Object?, Object?> extras) addAll(extras);
  if (event['remoteMessage'] case {'data': final String data}) {
    try {
      if (jsonDecode(data) case final Map<Object?, Object?> map) addAll(map);
    } on FormatException {
      // Not JSON: nothing to route on.
    }
  }
  return out.isEmpty ? null : out;
}
