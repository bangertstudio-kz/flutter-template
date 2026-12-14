import 'dart:convert';

import 'package:kit_http/kit_http.dart';
import 'package:kit_llm/kit_llm.dart';

/// A non-200 answer from the API, with its body for the log.
class RemoteLlmException implements Exception {
  /// Creates the exception for a [statusCode] answer with [body].
  const RemoteLlmException(this.statusCode, this.body);

  /// The HTTP status of the answer.
  final int statusCode;

  /// The answer's body, as text.
  final String body;

  @override
  String toString() => 'RemoteLlmException($statusCode): $body';
}

/// [LlmEngine] over any OpenAI-compatible `/chat/completions` endpoint
/// (OpenAI, OpenRouter, Groq, Gemini's and Anthropic's compatibility
/// endpoints, a local llama.cpp server), streamed over server-sent events.
///
/// [http] is any [AppHttpClient] (dio, package:http…) whose base URL is the
/// API's, e.g. `https://api.openai.com/v1`. Give it a client of its own:
/// the backend's auth interceptors must not see these requests.
final class RemoteLlmEngine implements LlmEngine {
  /// Creates the engine for [model] behind [http].
  const RemoteLlmEngine({
    required this.http,
    required this.apiKey,
    required this.model,
  });

  /// The client the requests go through; its base URL is the API's.
  final AppHttpClient http;

  /// The API key, sent as a bearer token.
  final String apiKey;

  /// The model name the API knows, e.g. `gpt-4o-mini`.
  final String model;

  /// Does nothing: a remote engine is always ready.
  @override
  Future<void> prepare({void Function(double fraction)? onProgress}) async {}

  /// Streams the reply over server-sent events. The stream fails with a
  /// [RemoteLlmException] on a non-200 answer.
  @override
  Stream<String> generate(String prompt, {String? system}) async* {
    final response = await http.send<Stream<List<int>>>(
      HttpRequest(
        method: 'POST',
        path: '/chat/completions',
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Accept': 'text/event-stream',
        },
        data: {
          'model': model,
          'stream': true,
          'messages': [
            if (system != null) {'role': 'system', 'content': system},
            {'role': 'user', 'content': prompt},
          ],
        },
        responseType: HttpResponseType.stream,
        // Every status is read here: an error body only comes with a stream.
        acceptStatus: (_) => true,
      ),
    );
    final body = response.data ?? const Stream<List<int>>.empty();
    if (response.statusCode != 200) {
      throw RemoteLlmException(
        response.statusCode,
        await body.transform(utf8.decoder).join(),
      );
    }
    final lines = body.transform(utf8.decoder).transform(const LineSplitter());
    const prefix = 'data:';
    await for (final line in lines) {
      // SSE: only `data:` lines carry payload; comments and blanks are noise.
      if (!line.startsWith(prefix)) continue;
      final data = line.substring(prefix.length).trim();
      if (data == '[DONE]') return;
      // Usage and filter chunks come with no choices.
      if (jsonDecode(data)
          case {'choices': [{'delta': {'content': final String delta}}, ...]}
          when delta.isNotEmpty) {
        yield delta;
      }
    }
  }

  /// Does nothing: the client belongs to whoever built it.
  @override
  Future<void> dispose() async {}
}
