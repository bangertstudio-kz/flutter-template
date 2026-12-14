import 'dart:convert';

import 'package:kit_http/kit_http.dart';
import 'package:kit_llm_remote/kit_llm_remote.dart';
import 'package:test/test.dart';

String _chunk(String text) =>
    'data: ${jsonEncode({
      'choices': [
        {
          'delta': {'content': text},
        },
      ],
    })}\n\n';

HttpResponse<Object?> _stream(HttpRequest r, int status, String body) {
  final bytes = utf8.encode(body);
  // Split mid-line on purpose: SSE lines may span network chunks.
  return HttpResponse(
    statusCode: status,
    request: r,
    data: Stream<List<int>>.fromIterable([
      bytes.sublist(0, 20),
      bytes.sublist(20),
    ]),
  );
}

void main() {
  test(
    'RemoteLlmEngine streams SSE deltas through AppHttpClient, stops at [DONE]',
    () async {
      final http = MockHttpClient(
        answer: (r) => _stream(
          r,
          200,
          '${_chunk('Hel')}: keep-alive\n\ndata: {"choices":[]}\n\n'
          '${_chunk('lo')}data: [DONE]\n\n${_chunk('ignored')}',
        ),
      );
      final llm = RemoteLlmEngine(http: http, apiKey: 'sk', model: 'm');

      expect(await llm.generate('hi', system: 'be brief').toList(), [
        'Hel',
        'lo',
      ]);
      final sent = http.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/chat/completions');
      expect(sent.responseType, HttpResponseType.stream);
      expect(sent.headers['Authorization'], 'Bearer sk');
      expect((sent.data as Map)['model'], 'm');
    },
  );

  test(
    'RemoteLlmEngine turns a non-200 into a RemoteLlmException with the body',
    () async {
      final llm = RemoteLlmEngine(
        http: MockHttpClient(
          answer: (r) => _stream(r, 401, '{"error":"bad key, very bad key"}'),
        ),
        apiKey: 'sk',
        model: 'm',
      );
      await expectLater(
        llm.generate('hi').toList(),
        throwsA(
          isA<RemoteLlmException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.body, 'body', contains('bad key')),
        ),
      );
    },
  );
}
