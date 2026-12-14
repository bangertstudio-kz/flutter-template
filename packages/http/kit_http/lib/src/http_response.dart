import 'package:kit_http/src/http_request.dart';

/// A response whose status the [request] accepted.
class HttpResponse<T> {
  /// Creates a response to [request].
  const HttpResponse({
    required this.statusCode,
    required this.request,
    this.data,
    this.headers = const {},
  });

  /// The HTTP status code.
  final int statusCode;

  /// The request this answers.
  final HttpRequest request;

  /// The response headers, names in lower case.
  final Map<String, List<String>> headers;

  /// The body, read as [HttpRequest.responseType] asked; null when empty.
  final T? data;
}
