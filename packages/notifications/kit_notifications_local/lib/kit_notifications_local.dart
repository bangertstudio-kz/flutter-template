import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:kit_notifications/kit_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// [LocalNotifications] over flutter_local_notifications, in the device
/// time zone.
final class FlutterLocalNotifications implements LocalNotifications {
  /// Creates the provider; [plugin] and the time zone `location` are for
  /// tests.
  FlutterLocalNotifications({
    FlutterLocalNotificationsPlugin? plugin,
    this._location,
    this.androidChannelId = 'default',
    this.androidChannelName = 'General',
    this.onTap,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// The Android channel every notification goes to.
  final String androidChannelId;

  /// The channel name the user sees in Android settings.
  final String androidChannelName;

  /// Called with the payload of a notification the user tapped.
  final void Function(String? payload)? onTap;

  final FlutterLocalNotificationsPlugin _plugin;
  tz.Location? _location;
  Future<void>? _init;

  /// Loads time zones, finds the device's, and initializes the plugin.
  @override
  Future<void> initialize() {
    final run = _init ??= _initialize();
    // Forget a failed run, whatever it threw, so the next call retries.
    unawaited(
      run.then(
        (_) {},
        onError: (Object _) {
          if (_init == run) _init = null;
        },
      ),
    );
    return run;
  }

  Future<void> _initialize() async {
    if (_location == null) {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      _location = tz.getLocation(zone.identifier);
    }
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: (r) => onTap?.call(r.payload),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (_impl<IOSFlutterLocalNotificationsPlugin>() case final ios?) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (_impl<MacOSFlutterLocalNotificationsPlugin>() case final macos?) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (_impl<AndroidFlutterLocalNotificationsPlugin>() case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return false;
  }

  /// Shows [title]/[body] at [at] (local time). Inexact on Android: exact
  /// alarms need the SCHEDULE_EXACT_ALARM permission and Play review.
  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  }) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    scheduledDate: toZoned(at),
    payload: payload,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(androidChannelId, androidChannelName),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  /// Returns [at] as the same instant in the device time zone (UTC before
  /// [initialize]).
  @visibleForTesting
  tz.TZDateTime toZoned(DateTime at) =>
      tz.TZDateTime.from(at, _location ?? tz.UTC);

  T? _impl<T extends FlutterLocalNotificationsPlatform>() =>
      _plugin.resolvePlatformSpecificImplementation<T>();
}
