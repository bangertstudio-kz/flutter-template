import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_peek/kit_debug_peek.dart';
import 'package:kit_http/kit_http.dart';

Future<String> _recordedUrl(String baseUrl, String path) async {
  final peek = Peek();
  final http = MockHttpClient(
    answer: (r) => HttpResponse(statusCode: 200, request: r),
  )..addInterceptor(PeekHttpInterceptor(peek, baseUrl: baseUrl));
  await http.get<Object?>(path);
  return '${peek.store.entries.single.request.uri}';
}

void main() {
  group('PeekHttpInterceptor', () {
    test('joins a relative path to a base URL that has a path', () async {
      const want = 'https://api.example.com/v1/me';
      expect(await _recordedUrl('https://api.example.com/v1', 'me'), want);
      expect(await _recordedUrl('https://api.example.com/v1/', '/me'), want);
      expect(await _recordedUrl('https://api.example.com/v1', '/me'), want);
    });

    test(
      'records an answered call with its whole address and status',
      () async {
        final peek = Peek();
        final http =
            MockHttpClient(
              answer: (r) =>
                  HttpResponse(statusCode: 200, request: r, data: {'ok': true}),
            )..addInterceptor(
              PeekHttpInterceptor(peek, baseUrl: 'https://api.example.com'),
            );

        await http.get<Object?>('/me', queryParameters: {'full': 1});

        final entry = peek.store.entries.single;
        expect(entry.request.method, 'GET');
        expect('${entry.request.uri}', 'https://api.example.com/me?full=1');
        expect(entry.response?.statusCode, 200);
      },
    );

    test('records a failed call as a failure with its status', () async {
      final peek = Peek();
      final http = MockHttpClient(
        answer: (r) => HttpResponse(statusCode: 401, request: r),
      )..addInterceptor(PeekHttpInterceptor(peek));

      await expectLater(
        http.get<Object?>('https://x.dev/me'),
        throwsA(isA<HttpFailure>()),
      );

      final entry = peek.store.entries.single;
      expect(entry.failure, isNotNull);
      expect(entry.response?.statusCode, 401);
    });

    test('records a streamed answer without reading the stream', () async {
      final peek = Peek();
      final http = MockHttpClient(
        answer: (r) => HttpResponse(
          statusCode: 200,
          request: r,
          data: Stream<List<int>>.fromIterable([
            [1],
          ]),
        ),
      )..addInterceptor(PeekHttpInterceptor(peek));

      final res = await http.send<Stream<List<int>>>(
        HttpRequest(
          method: 'POST',
          path: 'https://x.dev/sse',
          responseType: HttpResponseType.stream,
        ),
      );

      expect(await res.data!.length, 1);
      expect(peek.store.entries.single.response?.statusCode, 200);
    });
  });
}
