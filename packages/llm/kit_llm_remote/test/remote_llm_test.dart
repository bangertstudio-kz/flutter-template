import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

void main() {
  test('RemoteLlm streams SSE deltas and stops at [DONE]', () async {
    late http.BaseRequest sent;
    final client = MockClient.streaming((request, body) async {
      sent = request;
      // Split mid-line on purpose: SSE lines may span network chunks.
      final sse =
          '${_chunk('Hel')}: keep-alive\n\n${_chunk('lo')}data: [DONE]\n\n${_chunk('ignored')}';
      final bytes = utf8.encode(sse);
      return http.StreamedResponse(
        Stream.fromIterable([bytes.sublist(0, 20), bytes.sublist(20)]),
        200,
      );
    });
    final llm = RemoteLlm(
      baseUrl: Uri.parse('https://api.example.com/v1/'),
      apiKey: 'sk',
      model: 'm',
      client: client,
    );

    expect(await llm.generate('hi', system: 'be brief').toList(), [
      'Hel',
      'lo',
    ]);
    expect(sent.url.toString(), 'https://api.example.com/v1/chat/completions');
    expect(sent.headers['Authorization'], 'Bearer sk');
  });

  test(
    'RemoteLlm turns a non-200 into a RemoteLlmException with the body',
    () async {
      final llm = RemoteLlm(
        baseUrl: Uri.parse('https://api.example.com/v1'),
        apiKey: 'sk',
        model: 'm',
        client: MockClient(
          (_) async => http.Response('{"error":"bad key"}', 401),
        ),
      );
      await expectLater(
        llm.generate('hi').toList(),
        throwsA(
          isA<RemoteLlmException>().having(
            (e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    },
  );
}
