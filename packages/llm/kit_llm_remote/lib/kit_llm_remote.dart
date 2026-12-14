import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kit_llm/kit_llm.dart';

/// A non-200 answer from the API, with its body for the log.
class RemoteLlmException implements Exception {
  const RemoteLlmException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'RemoteLlmException($statusCode): $body';
}

/// [LlmEngine] over any OpenAI-compatible `/chat/completions` endpoint
/// (OpenAI, OpenRouter, Groq, Gemini's and Anthropic's compatibility
/// endpoints, a local llama.cpp server), streamed over server-sent events.
class RemoteLlm implements LlmEngine {
  RemoteLlm({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// e.g. `https://api.openai.com/v1`.
  final Uri baseUrl;
  final String apiKey;
  final String model;
  final http.Client _client;

  @override
  Stream<String> generate(String prompt, {String? system}) async* {
    final request = http.Request('POST', _completions())
      ..headers.addAll({
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
      })
      ..body = jsonEncode({
        'model': model,
        'stream': true,
        'messages': [
          if (system != null) {'role': 'system', 'content': system},
          {'role': 'user', 'content': prompt},
        ],
      });
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw RemoteLlmException(
        response.statusCode,
        await response.stream.bytesToString(),
      );
    }
    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      // SSE: only `data:` lines carry payload; comments and blanks are noise.
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data == '[DONE]') return;
      final delta =
          (jsonDecode(data) as Map)['choices']?[0]?['delta']?['content'];
      if (delta is String && delta.isNotEmpty) yield delta;
    }
  }

  Uri _completions() => baseUrl.replace(
    path: '${baseUrl.path.replaceFirst(RegExp(r'/+$'), '')}/chat/completions',
  );

  @override
  Future<void> dispose() async => _client.close();
}
