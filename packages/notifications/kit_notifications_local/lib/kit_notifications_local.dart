import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:kit_notifications/kit_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// [LocalNotifications] over flutter_local_notifications, in the device
/// time zone.
class FlutterLocalNotifications implements LocalNotifications {
  FlutterLocalNotifications({
    FlutterLocalNotificationsPlugin? plugin,
    this._location,
    this.androidChannelId = 'default',
    this.androidChannelName = 'General',
    this.onTap,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  tz.Location? _location;
  final String androidChannelId;
  final String androidChannelName;

  /// Called with the payload of a notification the user tapped.
  final void Function(String? payload)? onTap;

  /// Loads time zones, finds the device's, and initializes the plugin.
  @override
  Future<void> init() async {
    if (_location == null) {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      _location = tz.getLocation(zone.identifier);
    }
    tz.setLocalLocation(_location!);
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

  /// Shows the system prompt where there is one; whether notifications may
  /// be shown now.
  @override
  Future<bool> requestPermission() async {
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        await macos?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        await android?.requestNotificationsPermission() ??
        false;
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

  /// [at] as the same instant in the device time zone.
  @visibleForTesting
  tz.TZDateTime toZoned(DateTime at) =>
      tz.TZDateTime.from(at, _location ?? tz.local);
}
