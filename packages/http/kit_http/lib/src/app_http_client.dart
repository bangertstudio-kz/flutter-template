import 'package:kit_http/src/http_failure.dart';
import 'package:kit_http/src/http_interceptor.dart';
import 'package:kit_http/src/http_request.dart';
import 'package:kit_http/src/http_response.dart';

/// Sends HTTP requests to one backend.
///
/// Every method throws [HttpFailure] when the request fails or its status is
/// not accepted (see [HttpRequest.accepts]). [headers] are sent on top of the
/// client's own; [queryParameters] with a null value are skipped.
abstract interface class AppHttpClient {
  /// Sends a GET request to [path].
  Future<HttpResponse<T>> get<T>(
    String path, {
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  /// Sends a POST request with [data] as the body to [path].
  Future<HttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  /// Sends a PUT request with [data] as the body to [path].
  Future<HttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  /// Sends a PATCH request with [data] as the body to [path].
  Future<HttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  /// Sends a DELETE request, with [data] as the body if given, to [path].
  Future<HttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  });

  /// Sends [request] through every interceptor; the verbs and retries use it.
  Future<HttpResponse<T>> send<T>(HttpRequest request);

  /// Runs [interceptor] on every later request, after those added before it.
  void addInterceptor(HttpInterceptor interceptor);
}
