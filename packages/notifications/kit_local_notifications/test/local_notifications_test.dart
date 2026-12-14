import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_local_notifications/kit_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('toZoned keeps the instant and expresses it in the device zone', () {
    tzdata.initializeTimeZones();
    final ny = tz.getLocation('America/New_York');
    final n = LocalNotifications(
      FlutterLocalNotificationsPlugin(),
      location: ny,
    );
    final at = DateTime.utc(2026, 1, 1, 12);
    final zoned = n.toZoned(at);
    expect(zoned.location, ny);
    expect(zoned.hour, 7);
    expect(zoned.isAtSameMomentAs(at), isTrue);
  });
}
