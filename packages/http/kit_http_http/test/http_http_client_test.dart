import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kit_http/kit_http.dart';
import 'package:kit_http_http/kit_http_http.dart';
import 'package:test/test.dart';

void main() {
  group('HttpHttpClient', () {
    test(
      'joins base url and path, sends query and JSON, decodes JSON',
      () async {
        late http.Request sent;
        final client = HttpHttpClient(
          baseUrl: 'https://example.com/api',
          client: MockClient((r) async {
            sent = r;
            return http.Response('{"ok":true}', 200);
          }),
        );
        final response = await client.post<Map<String, Object?>>(
          '/items',
          data: {'a': 1},
          queryParameters: {'page': 2},
        );
        expect(sent.url.toString(), 'https://example.com/api/items?page=2');
        expect(jsonDecode(sent.body), {'a': 1});
        expect(sent.headers['content-type'], startsWith('application/json'));
        expect(response.data, {'ok': true});
      },
    );

    test('sends an absolute path as is', () async {
      late Uri sent;
      final client = HttpHttpClient(
        baseUrl: 'https://example.com/api',
        client: MockClient((r) async {
          sent = r.url;
          return http.Response('', 204);
        }),
      );
      await client.get<Object?>('https://other.example/x');
      expect(sent.toString(), 'https://other.example/x');
    });

    test('maps a 401 to a badResponse failure with the decoded body', () async {
      final client = HttpHttpClient(
        baseUrl: 'https://example.com',
        client: MockClient(
          (_) async => http.Response('{"error":{"code":"auth"}}', 401),
        ),
      );
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(
          isA<HttpFailure>()
              .having((f) => f.kind, 'kind', HttpFailureKind.badResponse)
              .having((f) => f.statusCode, 'statusCode', 401)
              .having((f) => f.code, 'code', 'auth'),
        ),
      );
    });

    test('maps a ClientException to a connection failure', () async {
      final client = HttpHttpClient(
        baseUrl: 'https://example.com',
        client: MockClient((_) async => throw http.ClientException('down')),
      );
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(
          isA<HttpFailure>().having(
            (f) => f.kind,
            'kind',
            HttpFailureKind.connection,
          ),
        ),
      );
    });

    test('hands back a stream body unread', () async {
      final client = HttpHttpClient(
        baseUrl: 'https://example.com',
        client: MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.fromIterable([utf8.encode('a'), utf8.encode('b')]),
            200,
          ),
        ),
      );
      final response = await client.get<Stream<List<int>>>(
        '/s',
        responseType: HttpResponseType.stream,
      );
      expect(await response.data!.transform(utf8.decoder).join(), 'ab');
    });

    test('a multipart file that cannot be read is an HttpFailure', () async {
      final client = HttpHttpClient(
        baseUrl: 'https://example.com',
        client: MockClient((_) async => http.Response('', 200)),
      );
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
