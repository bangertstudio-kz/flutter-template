import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';

const _method = MethodChannel('com.huawei.flutter.push/method');
const _tokens = EventChannel('com.huawei.flutter.push/token');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answerGetToken({required bool fails, String? token}) {
    messenger
      ..setMockMethodCallHandler(_method, (call) async {
        if (fails) throw PlatformException(code: 'no-hms');
        return null;
      })
      ..setMockStreamHandler(
        _tokens,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            if (token != null) sink.success(token);
          },
        ),
      );
  }

  tearDown(() {
    messenger
      ..setMockMethodCallHandler(_method, null)
      ..setMockStreamHandler(_tokens, null);
  });

  test('returns the token from the token stream', () async {
    answerGetToken(fails: false, token: 'tok');
    expect(await const HmsPushService().token(), 'tok');
  });

  test('a failing getToken is null at once, not an uncaught error', () async {
    answerGetToken(fails: true);
    final watch = Stopwatch()..start();
    final token = await const HmsPushService(tokenTimeout: Duration(seconds: 5))
        .token();
    expect(token, isNull);
    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
