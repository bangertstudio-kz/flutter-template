import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kit_http/kit_http.dart';
import 'package:kit_http_dio/kit_http_dio.dart';
import 'package:test/test.dart';

/// Answers every request with [answer] instead of the network.
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.answer);

  final Future<ResponseBody> Function(RequestOptions options) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => answer(options);

  @override
  void close({bool force = false}) {}
}

DioHttpClient _client(Future<ResponseBody> Function(RequestOptions) answer) =>
    DioHttpClient(
      baseUrl: 'https://example.com',
      adapter: _StubAdapter(answer),
    );

void main() {
  group('DioHttpClient', () {
    test('skips null query values, like the interface says', () async {
      Uri? sent;
      final client = _client((o) async {
        sent = o.uri;
        return ResponseBody.fromString('{}', 200);
      });
      await client.get<Object?>(
        '/items',
        queryParameters: {'cursor': null, 'n': 2},
      );
      expect(sent?.query, 'n=2');
    });

    test('maps a 401 to a badResponse failure', () async {
      final client = _client((_) async => ResponseBody.fromString('{}', 401));
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(
          isA<HttpFailure>()
              .having((f) => f.kind, 'kind', HttpFailureKind.badResponse)
              .having((f) => f.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('maps a connection timeout to a timeout failure', () async {
      final client = _client(
        (o) => throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: o,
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
    });

    test('hands back a stream body unread', () async {
      final client = _client((_) async => ResponseBody.fromString('ab', 200));
      final response = await client.get<Stream<List<int>>>(
        '/s',
        responseType: HttpResponseType.stream,
      );
      expect(await response.data!.transform(utf8.decoder).join(), 'ab');
    });

    test('a failed stream request carries no body', () async {
      final client = _client((_) async => ResponseBody.fromString('no', 500));
      await expectLater(
        client.get<Object?>('/s', responseType: HttpResponseType.stream),
        throwsA(
          isA<HttpFailure>()
              .having((f) => f.statusCode, 'statusCode', 500)
              .having((f) => f.data, 'data', isNull),
        ),
      );
    });

    test('a multipart file that cannot be read is an HttpFailure', () async {
      final client = _client((_) async => ResponseBody.fromString('{}', 200));
      await expectLater(
        client.post<Object?>(
          '/upload',
          data: const HttpMultipart(
            files: [HttpPathFile('file', '/no/such/file')],
          ),
        ),
        throwsA(
          isA<HttpFailure>().having(
            (f) => f.kind,
            'kind',
            HttpFailureKind.unknown,
          ),
        ),
      );
    });
  });
}
