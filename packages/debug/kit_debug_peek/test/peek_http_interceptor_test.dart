import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_peek/kit_debug_peek.dart';
import 'package:kit_http/kit_http.dart';

void main() {
  test(
    'an answered call lands in Peek with the whole address and status',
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

  test('a failed call lands in Peek as a failure with its status', () async {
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

  test('a streamed answer is recorded without reading the stream', () async {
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
}
