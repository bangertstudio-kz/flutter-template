import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_notifications_local/kit_notifications_local.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Plugin whose initialize throws [failWith] until it is cleared.
class _FakePlugin implements FlutterLocalNotificationsPlugin {
  Object? failWith;
  int initializeCalls = 0;

  @override
  Object? noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #initialize) {
      return super.noSuchMethod(invocation);
    }
    initializeCalls++;
    if (failWith case final error?) return Future<bool?>.error(error);
    return Future<bool?>.value(true);
  }
}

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

    test('a failed initialize, even an Error, is retried', () async {
      tzdata.initializeTimeZones();
      final plugin = _FakePlugin()..failWith = UnimplementedError();
      final notifications = FlutterLocalNotifications(
        plugin: plugin,
        location: tz.getLocation('Etc/UTC'),
      );
      await expectLater(notifications.initialize(), throwsUnimplementedError);

      plugin.failWith = null;
      await notifications.initialize();
      await notifications.initialize();
      expect(plugin.initializeCalls, 2);
    });
  });
}
