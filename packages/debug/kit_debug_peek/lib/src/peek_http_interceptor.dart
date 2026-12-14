import 'dart:typed_data';

import 'package:kit_http/kit_http.dart';
import 'package:peek/core.dart';

/// Reports every request, answer and failure of a `kit_http` client to Peek.
///
/// An interceptor on the app's own client rather than Peek's Dio adapter, so
/// it works with any provider (dio, package:http...) and sees what the app's
/// interceptors see: a 401 the session goes on to renew is still a failure
/// here, and the retry is a call of its own.
///
/// A request is reported when this interceptor's turn comes on its way out,
/// so it carries what the interceptors added before it, not after: add it
/// last.
final class PeekHttpInterceptor extends HttpInterceptor {
  /// Creates an interceptor reporting to a Peek sink; a relative request path is
  /// shown under [baseUrl], as the client sends it.
  PeekHttpInterceptor(this._sink, {String baseUrl = ''})
    : _baseUrl = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/');

  final PeekSink _sink;

  /// The client's base URL, with a trailing slash so [Uri.resolve] keeps its
  /// path.
  final Uri _baseUrl;

  static final _leadingSlashes = RegExp('^/+');

  /// The Peek id of the call, kept on the request between its hooks.
  static const _id = 'kit_debug_peek.id';

  @override
  void onRequest(HttpRequest request) => _report(() {
    final id = PeekId.generate();
    request.extra[_id] = id;
    return PeekRequestStarted(
      id: id,
      timestamp: DateTime.now(),
      source: 'kit_http',
      request: PeekRequest(
        method: request.method,
        uri: _uri(request),
        headers: PeekHeaders.fromMap({
          for (final MapEntry(:key, :value) in request.headers.entries)
            if (value != null) key: '$value',
        }),
        body: _body(request.data),
      ),
    );
  });

  @override
  void onResponse(HttpResponse<Object?> response) => _report(
    () => switch (response.request.extra[_id]) {
      final PeekId id => PeekResponseReceived(
        id: id,
        timestamp: DateTime.now(),
        response: PeekResponse(
          statusCode: response.statusCode,
          headers: PeekHeaders.fromMultiMap(response.headers),
          // The type the server named: a picture shows as a picture.
          body: _body(
            response.data,
            PeekMediaType.tryParse(response.headers['content-type']?.first),
          ),
        ),
      ),
      _ => null,
    },
  );

  @override
  void onFailure(HttpFailure failure) => _report(
    () => switch (failure.request.extra[_id]) {
      final PeekId id => PeekRequestFailed(
        id: id,
        timestamp: DateTime.now(),
        failure: PeekFailure(
          kind: switch (failure.kind) {
            HttpFailureKind.timeout => PeekFailureKind.timeout,
            HttpFailureKind.connection => PeekFailureKind.connection,
            HttpFailureKind.certificate => PeekFailureKind.badCertificate,
            HttpFailureKind.badResponse => PeekFailureKind.badResponse,
            HttpFailureKind.cancelled => PeekFailureKind.cancelled,
            HttpFailureKind.unknown => PeekFailureKind.unknown,
          },
          message:
              failure.message ?? failure.cause?.toString() ?? failure.kind.name,
          stackTrace: failure.stackTrace,
        ),
        response: switch (failure.statusCode) {
          final int status => PeekResponse(
            statusCode: status,
            body: _body(failure.data),
          ),
          null => null,
        },
      ),
      _ => null,
    },
  );

  /// Peek must never break a request: a mapping error is Peek's to hear.
  void _report(PeekEvent? Function() event) {
    try {
      if (event() case final event?) _sink.report(event);
    } on Object catch (error, stackTrace) {
      _sink.reportAdapterError(error, stackTrace);
    }
  }

  /// An absolute path as is, anything else under the base URL.
  Uri _uri(HttpRequest request) {
    final path = Uri.parse(request.path);
    final uri = path.hasScheme
        ? path
        : _baseUrl.resolve(request.path.replaceFirst(_leadingSlashes, ''));
    final query = request.queryParameters;
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        for (final MapEntry(:key, :value) in query.entries)
          if (value != null) key: '$value',
      },
    );
  }

  PeekBody _body(Object? data, [PeekMediaType? contentType]) => switch (data) {
    null => const PeekBody.empty(),
    HttpMultipart(:final fields, :final files) => PeekBody.form(
      fields: [
        for (final MapEntry(:key, :value) in fields) PeekFormField(key, value),
      ],
      files: [
        for (final file in files)
          PeekFormFile(
            file.field,
            filename: file.filename,
            size: switch (file) {
              HttpBytesFile(:final bytes) => bytes.length,
              HttpPathFile() => null,
            },
          ),
      ],
      contentType: PeekMediaType.multipartFormData,
    ),
    // Read by the caller as it arrives (SSE): never consumed here.
    Stream() => PeekBody.text('(streamed body)', contentType: contentType),
    // A JSON list decodes as `List<dynamic>`, so it does not land here.
    List<int>() => PeekBody.bytes(
      Uint8List.fromList(data),
      contentType: contentType,
    ),
    String() => PeekBody.text(data, contentType: contentType),
    _ => PeekBody.fromJsonLike(data, contentType: contentType),
  };
}
