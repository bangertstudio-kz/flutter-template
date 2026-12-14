import 'package:kit_http/src/app_http_client.dart';
import 'package:kit_http/src/http_failure.dart';
import 'package:kit_http/src/http_interceptor.dart';
import 'package:kit_http/src/http_request.dart';
import 'package:kit_http/src/http_response.dart';

/// Base for every [AppHttpClient]: the verbs and the interceptor round.
///
/// A provider implements only [transport], so interceptors run the same way
/// whatever library sends the request.
abstract class InterceptedHttpClient implements AppHttpClient {
  final _interceptors = <HttpInterceptor>[];

  /// Sends [request] without interceptors.
  ///
  /// Returns the response when [HttpRequest.accepts] its status; throws
  /// [HttpFailure] otherwise and on any transport error.
  Future<HttpResponse<T>> transport<T>(HttpRequest request);

  @override
  Future<HttpResponse<T>> get<T>(
    String path, {
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'GET',
      path: path,
      headers: headers,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'POST',
      path: path,
      data: data,
      headers: headers,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'PUT',
      path: path,
      data: data,
      headers: headers,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'PATCH',
      path: path,
      data: data,
      headers: headers,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, Object?>? headers,
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'DELETE',
      path: path,
      data: data,
      headers: headers,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> send<T>(HttpRequest request) async {
    // A snapshot: an interceptor added mid-flight joins the next request.
    final round = List.of(_interceptors);
    for (final interceptor in round) {
      await interceptor.onRequest(request);
    }
    final HttpResponse<T> response;
    try {
      response = await transport<T>(request);
    } on HttpFailure catch (failure) {
      for (final interceptor in round) {
        interceptor.onFailure(failure);
      }
      for (final interceptor in round) {
        final answer = await interceptor.onError(failure, send<Object?>);
        if (answer != null) {
          return HttpResponse<T>(
            statusCode: answer.statusCode,
            request: answer.request,
            data: answer.data as T?,
            headers: answer.headers,
          );
        }
      }
      rethrow;
    }
    for (final interceptor in round) {
      interceptor.onResponse(response);
    }
    return response;
  }

  @override
  void addInterceptor(HttpInterceptor interceptor) =>
      _interceptors.add(interceptor);
}
