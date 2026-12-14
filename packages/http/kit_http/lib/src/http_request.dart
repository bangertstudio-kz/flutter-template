import 'package:kit_http/src/http_multipart.dart';

/// How a response body is read.
enum HttpResponseType {
  /// Decoded JSON: a map, a list or a plain value.
  json,

  /// The raw bytes, as a `List<int>`.
  bytes,

  /// The body as text.
  plain,

  /// The unread body, as a `Stream<List<int>>` (server-sent events, big
  /// downloads). A failure carries no body for a stream, so pass
  /// `acceptStatus: (_) => true` when the error body matters.
  stream,
}

/// One HTTP request, as interceptors see it before it is sent.
class HttpRequest {
  /// Creates a request; [headers] and [extra] are copied into mutable maps.
  HttpRequest({
    required this.method,
    required this.path,
    Map<String, Object?>? headers,
    this.queryParameters,
    this.data,
    this.responseType = HttpResponseType.json,
    this.acceptStatus,
    Map<String, Object?>? extra,
  }) : headers = {...?headers},
       extra = {...?extra};

  /// The HTTP method, upper case.
  final String method;

  /// A path relative to the client's base URL, or an absolute URL.
  final String path;

  /// Headers sent on top of the client's own; interceptors add to it in place.
  final Map<String, Object?> headers;

  /// The query string; entries with a null value are skipped.
  final Map<String, Object?>? queryParameters;

  /// The body: an [HttpMultipart], a `String`, a `List<int>`, or a value
  /// encoded as JSON.
  final Object? data;

  /// How the response body is read.
  final HttpResponseType responseType;

  /// Which statuses count as a response rather than a failure; null means 2xx.
  final bool Function(int status)? acceptStatus;

  /// Notes an interceptor keeps on the request for itself; never sent.
  final Map<String, Object?> extra;

  /// Whether [status] is a response rather than an [acceptStatus] failure.
  bool accepts(int status) =>
      acceptStatus?.call(status) ?? (status >= 200 && status < 300);

  /// A copy with its own [headers] and [extra], for sending again.
  HttpRequest copy() => HttpRequest(
    method: method,
    path: path,
    headers: headers,
    queryParameters: queryParameters,
    data: data,
    responseType: responseType,
    acceptStatus: acceptStatus,
    extra: extra,
  );
}
