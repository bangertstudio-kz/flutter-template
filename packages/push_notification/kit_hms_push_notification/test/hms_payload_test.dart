import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';

void main() {
  group('hmsPayload', () {
    test('merges extras and the JSON data of the message, data on top', () {
      final event = {
        'extras': {'screen': 'chat', 'id': 42},
        'remoteMessage': {
          'data': jsonEncode({'id': '7', 'kind': 'message'}),
        },
      };
      expect(hmsPayload(event), {
        'screen': 'chat',
        'id': '7',
        'kind': 'message',
      });
    });

    test('is null when nothing is usable', () {
      expect(hmsPayload(null), isNull);
      expect(
        hmsPayload({
          'remoteMessage': {'data': 'not json'},
        }),
        isNull,
      );
    });
  });
}
