import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';
import 'package:kit_push_notification/kit_push_notification.dart';

void main() {
  test('hmsPayload merges extras and the JSON data of the message', () {
    final event = {
      'extras': {'screen': 'chat', 'id': 42},
      'remoteMessage': {
        'data': jsonEncode({'id': '7', 'kind': 'message'}),
      },
    };
    expect(hmsPayload(event), {'screen': 'chat', 'id': '7', 'kind': 'message'});
  });

  test('hmsPayload: nothing usable is null', () {
    expect(hmsPayload(null), isNull);
    expect(
      hmsPayload({
        'remoteMessage': {'data': 'not json'},
      }),
      isNull,
    );
  });

  test('HmsPushService tags its token with PushProvider.hms', () {
    expect(HmsPushService().provider, PushProvider.hms);
  });
}
