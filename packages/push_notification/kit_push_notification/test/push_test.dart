import 'package:kit_push_notification/kit_push_notification.dart';
import 'package:test/test.dart';

void main() {
  test('NoopPushService has no provider and no token', () async {
    expect(const NoopPushService().provider, PushProvider.none);
    expect(await const NoopPushService().token(), isNull);
  });
}
