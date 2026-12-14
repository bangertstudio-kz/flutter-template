/// [AppHttpClient] over package:http.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kit_http/kit_http.dart';

/// An [AppHttpClient] that sends with package:http.
///
/// Every failure leaves as an [HttpFailure].
///
/// Limitation: a repeated multipart field keeps only its last value
/// (`http.MultipartRequest.fields` is a map).
final class HttpHttpClient extends InterceptedHttpClient {
  /// Creates a client for [baseUrl] that sends [headers] with every request.
  ///
  /// [timeout] limits the wait for the response headers; null waits forever.
  /// [client] replaces the network layer, for tests.
  HttpHttpClient({
    required String baseUrl,
    this._headers = const {},
    this._timeout,
    http.Client? client,
  }) : _baseUrl = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
       _client = client ?? http.Client();

  final Uri _baseUrl;
  final Map<String, String> _headers;
  final Duration? _timeout;
  final http.Client _client;

  @override
  Future<HttpResponse<T>> transport<T>(HttpRequest request) async {
    final http.StreamedResponse streamed;
    try {
      final sending = _client.send(await _build(request));
      final timeout = _timeout;
      streamed = await (timeout == null ? sending : sending.timeout(timeout));
    } on TimeoutException catch (error, stackTrace) {
      throw _failure(HttpFailureKind.timeout, request, error, stackTrace);
    } on http.ClientException catch (error, stackTrace) {
      throw _failure(HttpFailureKind.connection, request, error, stackTrace);
    }
    final status = streamed.statusCode;
    final accepted = request.accepts(status);
    final headers = {
      for (final MapEntry(:key, :value) in streamed.headers.entries)
        key.toLowerCase(): [value],
    };
    if (accepted && request.responseType == HttpResponseType.stream) {
      return HttpResponse<T>(
        statusCode: status,
        request: request,
        data: streamed.stream as T,
        headers: headers,
      );
    }
    final List<int> bytes;
    try {
      bytes = await streamed.stream.toBytes();
    } on http.ClientException catch (error, stackTrace) {
      throw _failure(HttpFailureKind.connection, request, error, stackTrace);
    }
    final body = _decode(request.responseType, bytes);
    if (!accepted) {
      throw HttpFailure(
        kind: HttpFailureKind.badResponse,
        request: request,
        statusCode: status,
        data: body,
      );
    }
    return HttpResponse<T>(
      statusCode: status,
      request: request,
      data: body as T?,
      headers: headers,
    );
  }

  Future<http.BaseRequest> _build(HttpRequest request) async {
    final url = _url(request);
    final headers = {
      ..._headers,
      for (final MapEntry(:key, :value) in request.headers.entries)
        if (value != null) key: '$value',
    };
    final data = request.data;
    if (data is HttpMultipart) {
      final multipart = http.MultipartRequest(request.method, url)
        ..headers.addAll(headers)
        ..fields.addEntries(data.fields);
      for (final file in data.files) {
        multipart.files.add(await _file(request, file));
      }
      return multipart;
    }
    final plain = http.Request(request.method, url)..headers.addAll(headers);
    switch (data) {
      case null:
        break;
      case final String text:
        plain.body = text;
      case final List<int> bytes:
        plain.bodyBytes = bytes;
      default:
        plain.headers.putIfAbsent('content-type', () => 'application/json');
        plain.body = jsonEncode(data);
    }
    return plain;
  }

  /// An absolute [HttpRequest.path] as is, anything else under the base URL.
  Uri _url(HttpRequest request) {
    final path = Uri.parse(request.path);
    final url = path.hasScheme
        ? path
        : _baseUrl.resolve(request.path.replaceFirst(RegExp('^/+'), ''));
    final query = request.queryParameters;
    if (query == null || query.isEmpty) return url;
    return url.replace(
      queryParameters: {
        ...url.queryParametersAll,
        for (final MapEntry(:key, :value) in query.entries)
          if (value != null)
            key: value is Iterable ? [for (final v in value) '$v'] : '$value',
      },
    );
  }

  static Future<http.MultipartFile> _file(
    HttpRequest request,
    HttpFile file,
  ) async {
    switch (file) {
      case HttpBytesFile(:final bytes):
        return http.MultipartFile.fromBytes(
          file.field,
          bytes,
          filename: file.filename,
        );
      case HttpPathFile(:final path):
        try {
          return await http.MultipartFile.fromPath(
            file.field,
            path,
            filename: file.filename,
          );
          // FileSystemException: dart:io is not importable on web.
        } on Exception catch (error, stackTrace) {
          throw _failure(HttpFailureKind.unknown, request, error, stackTrace);
        }
    }
  }

  /// Reads [bytes] as [type] asks; JSON that does not parse stays text
  /// (an HTML error page), and an empty JSON body is null.
  static Object? _decode(HttpResponseType type, List<int> bytes) {
    if (type == HttpResponseType.bytes) return bytes;
    if (type == HttpResponseType.json && bytes.isEmpty) return null;
    final text = utf8.decode(bytes, allowMalformed: true);
    if (type != HttpResponseType.json) return text;
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  static HttpFailure _failure(
    HttpFailureKind kind,
    HttpRequest request,
    Object cause,
    StackTrace stackTrace,
  ) => HttpFailure(
    kind: kind,
    request: request,
    cause: cause,
    stackTrace: stackTrace,
  );
}
