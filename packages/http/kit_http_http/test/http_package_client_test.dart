import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kit_http/kit_http.dart';
import 'package:kit_http_http/kit_http_http.dart';
import 'package:test/test.dart';

void main() {
  test('joins base url and path, sends query and JSON, decodes JSON', () async {
    late http.Request sent;
    final client = HttpPackageClient(
      baseUrl: 'https://example.com/api/',
      client: MockClient((r) async {
        sent = r;
        return http.Response(
          '{"ok":true}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final res = await client.post<Map<String, Object?>>(
      '/items',
      data: {'a': 1},
      queryParameters: {'page': 2},
    );
    expect(sent.url.toString(), 'https://example.com/api/items?page=2');
    expect(jsonDecode(sent.body), {'a': 1});
    expect(sent.headers['content-type'], startsWith('application/json'));
    expect(res.data, {'ok': true});
  });

  test(
    'a 401 is HttpFailure(badResponse, 401) with the decoded body',
    () async {
      final client = HttpPackageClient(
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
    },
  );

  test('a ClientException is HttpFailure(connection)', () async {
    final client = HttpPackageClient(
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

  test('responseType stream hands back the body unread', () async {
    final client = HttpPackageClient(
      baseUrl: 'https://example.com',
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(
          Stream.fromIterable([utf8.encode('a'), utf8.encode('b')]),
          200,
        ),
      ),
    );
    final res = await client.send<Stream<List<int>>>(
      HttpRequest(
        method: 'GET',
        path: '/s',
        responseType: HttpResponseType.stream,
      ),
    );
    expect(await res.data!.transform(utf8.decoder).join(), 'ab');
  });
}
