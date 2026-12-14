import 'package:kit_http/src/http_interceptor.dart';

export 'http_failure.dart';
export 'http_interceptor.dart';

/// How the app talks HTTP to its backend.
///
/// Nothing here names a package. Clients live in adapter packages
/// (`kit_http_dio`, `kit_http_http`); another is one more implementation of this, and nothing
/// that calls it changes — repositories see paths, bodies and answers, and
/// interceptors see requests and [HttpFailure]s.
abstract interface class AppHttpClient {
  Future<HttpResponse<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  Future<HttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  });

  Future<HttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  });

  Future<HttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  });

  Future<HttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  });

  /// Sends [request] as it stands, through every interceptor — what a retry
  /// goes out on.
  Future<HttpResponse<T>> send<T>(HttpRequest request);

  /// Every request from now on passes through [interceptor], after the ones
  /// added before it.
  void addInterceptor(HttpInterceptor interceptor);

  void removeInterceptor<I extends HttpInterceptor>();
}

/// What an answer's body is read as.
enum HttpResponseType {
  /// Decoded JSON — a map, a list, or a plain value.
  json,

  /// The bytes as they came: a picture, a document.
  bytes,

  /// The text as it came.
  plain,

  /// The body unread, as a `Stream<List<int>>`: server-sent events, big
  /// downloads. Pair it with `acceptStatus` when an error body matters,
  /// since a failure carries no body for a stream.
  stream,
}

/// One request, as the interceptors see it before it goes — and add to.
class HttpRequest {
  HttpRequest({
    required this.method,
    required this.path,
    Map<String, Object?>? headers,
    this.queryParameters,
    this.data,
    this.responseType = HttpResponseType.json,
    this.acceptStatus,
    Map<String, Object?>? extra,
  }) : headers = headers ?? {},
       extra = extra ?? {};

  final String method;

  /// Beside the client's base address, or a whole address of its own.
  final String path;

  /// Sent on top of the client's own. Interceptors add to it in place.
  final Map<String, Object?> headers;

  final Map<String, Object?>? queryParameters;

  /// A value to send as JSON, or an [HttpMultipart].
  final Object? data;

  final HttpResponseType responseType;

  /// Which statuses are an answer rather than a failure. Null: the 2xx ones.
  final bool Function(int status)? acceptStatus;

  /// Notes an interceptor leaves on a request for itself. Never sent.
  final Map<String, Object?> extra;

  /// The same request, to send again: its own copy of the headers, so what
  /// an interceptor adds to one does not land on the other.
  HttpRequest copyWith({Map<String, Object?>? extra}) => HttpRequest(
    method: method,
    path: path,
    headers: Map.of(headers),
    queryParameters: queryParameters,
    data: data,
    responseType: responseType,
    acceptStatus: acceptStatus,
    extra: extra ?? Map.of(this.extra),
  );
}

/// An answer to a request, with a status the request accepted.
class HttpResponse<T> {
  const HttpResponse({
    required this.statusCode,
    required this.request,
    this.data,
    this.headers = const {},
  });

  final int statusCode;
  final HttpRequest request;

  /// The answer's headers, names in lower case.
  final Map<String, List<String>> headers;

  /// The body, read the way the request asked. Null when there was none.
  final T? data;
}

/// A `multipart/form-data` body.
///
/// Lists rather than maps, because a field may repeat — support's `screenshot`
/// does, once per picture.
class HttpMultipart {
  HttpMultipart({List<MapEntry<String, String>>? fields, List<HttpFile>? files})
    : fields = fields ?? [],
      files = files ?? [];

  final List<MapEntry<String, String>> fields;
  final List<HttpFile> files;
}

/// One file in an [HttpMultipart], under the field the backend reads it from.
class HttpFile {
  /// From memory — the one form a browser can always give, since it has no
  /// file system to point at. Bytes carry no name, so give it one.
  const HttpFile.bytes(this.field, List<int> this.bytes, {this.filename})
    : path = null;

  /// Read from disk as it is sent.
  const HttpFile.path(this.field, String this.path, {this.filename})
    : bytes = null;

  final String field;
  final List<int>? bytes;
  final String? path;
  final String? filename;
}
