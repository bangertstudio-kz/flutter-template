import 'package:flutter_test/flutter_test.dart';
import 'package:kit_notifications_local/kit_notifications_local.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('FlutterLocalNotifications', () {
    test('toZoned keeps the instant and expresses it in the device zone', () {
      tzdata.initializeTimeZones();
      final newYork = tz.getLocation('America/New_York');
      final notifications = FlutterLocalNotifications(location: newYork);
      final at = DateTime.utc(2026, 1, 1, 12);

      final zoned = notifications.toZoned(at);

      expect(zoned.location, newYork);
      expect(zoned.hour, 7);
      expect(zoned.isAtSameMomentAs(at), isTrue);
    });
  });
}
