import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kit_http/kit_http.dart';
import 'package:test/test.dart';

class _Stub implements HttpClientAdapter {
  _Stub(this.answer);
  final Future<ResponseBody> Function(RequestOptions) answer;
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) => answer(o);
  @override
  void close({bool force = false}) {}
}

void main() {
  test('DioHttpClient maps a 401 to HttpFailure(badResponse, 401)', () async {
    final client = DioHttpClient(
      baseUrl: 'https://example.com',
      adapter: _Stub((_) async => ResponseBody.fromString('{}', 401)),
    );
    await expectLater(
      client.get<Object?>('/me'),
      throwsA(
        isA<HttpFailure>()
            .having((f) => f.kind, 'kind', HttpFailureKind.badResponse)
            .having((f) => f.statusCode, 'statusCode', 401),
      ),
    );
  });

  test(
    'DioHttpClient maps a connection timeout to HttpFailure(timeout)',
    () async {
      final client = DioHttpClient(
        baseUrl: 'https://example.com',
        adapter: _Stub(
          (o) => throw DioException.connectionTimeout(
            timeout: const Duration(seconds: 1),
            requestOptions: o,
          ),
        ),
      );
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(
          isA<HttpFailure>().having(
            (f) => f.kind,
            'kind',
            HttpFailureKind.timeout,
          ),
        ),
      );
    },
  );
}
