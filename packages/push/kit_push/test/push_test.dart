import 'package:kit_push/kit_push.dart';
import 'package:test/test.dart';

void main() {
  test('NoopPush has no provider and no token', () async {
    expect(const NoopPush().provider, PushProvider.none);
    expect(await const NoopPush().token(), isNull);
  });
}
