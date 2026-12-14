import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kit_http/kit_http.dart';

/// [AppHttpClient] over package:http. Like `DioHttpClient`, it only sends:
/// interceptors are the base class's, and every failure leaves as an
/// [HttpFailure].
final class HttpPackageClient extends InterceptedHttpClient {
  HttpPackageClient({
    required this.baseUrl,
    this.headers = const {},
    this.timeout,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Map<String, String> headers;

  /// Until the answer's headers arrive. Null: wait as long as it takes.
  final Duration? timeout;
  final http.Client _client;

  @override
  Future<HttpResponse<T>> transport<T>(HttpRequest request) async {
    final http.StreamedResponse streamed;
    try {
      final sending = _client.send(await _build(request));
      streamed = await (timeout == null ? sending : sending.timeout(timeout!));
    } on TimeoutException catch (e, s) {
      throw _failure(HttpFailureKind.timeout, request, e, s);
    } on http.ClientException catch (e, s) {
      throw _failure(HttpFailureKind.connection, request, e, s);
    }
    final status = streamed.statusCode;
    final accepted =
        request.acceptStatus?.call(status) ?? (status >= 200 && status < 300);
    final responseHeaders = {
      for (final MapEntry(:key, :value) in streamed.headers.entries)
        key.toLowerCase(): [value],
    };
    if (accepted && request.responseType == HttpResponseType.stream) {
      return HttpResponse<T>(
        statusCode: status,
        request: request,
        data: streamed.stream as T,
        headers: responseHeaders,
      );
    }
    final bytes = await streamed.stream.toBytes();
    final body = switch (request.responseType) {
      HttpResponseType.bytes => bytes,
      HttpResponseType.json => _json(bytes),
      HttpResponseType.plain ||
      HttpResponseType.stream => utf8.decode(bytes, allowMalformed: true),
    };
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
      headers: responseHeaders,
    );
  }

  Future<http.BaseRequest> _build(HttpRequest request) async {
    final url = _url(request);
    final allHeaders = {
      ...headers,
      for (final MapEntry(:key, :value) in request.headers.entries)
        if (value != null) key: '$value',
    };
    final data = request.data;
    if (data is HttpMultipart) {
      final multipart = http.MultipartRequest(request.method, url)
        ..headers.addAll(allHeaders);
      // MultipartRequest.fields is a map: a repeated field keeps its last value.
      multipart.fields.addEntries(data.fields);
      for (final file in data.files) {
        multipart.files.add(switch (file) {
          HttpFile(:final bytes?) => http.MultipartFile.fromBytes(
            file.field,
            bytes,
            filename: file.filename,
          ),
          HttpFile(:final path?) => await http.MultipartFile.fromPath(
            file.field,
            path,
            filename: file.filename,
          ),
          _ => throw ArgumentError.value(file, 'file', 'no bytes and no path'),
        });
      }
      return multipart;
    }
    final plain = http.Request(request.method, url)..headers.addAll(allHeaders);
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

  /// Like Dio: a whole address stands alone, anything else goes after
  /// [baseUrl].
  Uri _url(HttpRequest request) {
    final path = request.path;
    final url = path.startsWith(RegExp('https?:'))
        ? Uri.parse(path)
        : Uri.parse(
            '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/'
            '${path.replaceFirst(RegExp('^/+'), '')}',
          );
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

  /// JSON when it parses, the text otherwise (an HTML error page), null
  /// when empty.
  static Object? _json(List<int> bytes) {
    if (bytes.isEmpty) return null;
    final text = utf8.decode(bytes, allowMalformed: true);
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
    StackTrace stack,
  ) => HttpFailure(
    kind: kind,
    request: request,
    cause: cause,
    stackTrace: stack,
  );

  /// Closes the underlying client.
  void close() => _client.close();
}
