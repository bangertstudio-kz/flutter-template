import 'package:kit_http/src/app_http_client.dart';

/// What every [AppHttpClient] shares: the verbs, and the round of
/// interceptors a request goes through.
///
/// An implementation supplies [transport] — the package that actually sends —
/// and nothing else, so the order interceptors run in, and what a failure
/// does on its way back, cannot differ from one client to another.
abstract class InterceptedHttpClient implements AppHttpClient {
  final _interceptors = <HttpInterceptor>[];

  /// Sends [request] and nothing more: an [HttpResponse] for a status it
  /// accepts, an [HttpFailure] thrown for anything else. No interceptors —
  /// they are this class's to run.
  Future<HttpResponse<T>> transport<T>(HttpRequest request);

  @override
  Future<HttpResponse<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    HttpResponseType responseType = HttpResponseType.json,
    bool Function(int status)? acceptStatus,
  }) => send<T>(
    HttpRequest(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      responseType: responseType,
      acceptStatus: acceptStatus,
    ),
  );

  @override
  Future<HttpResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) => _withBody('POST', path, data, queryParameters);

  @override
  Future<HttpResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) => _withBody('PUT', path, data, queryParameters);

  @override
  Future<HttpResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) => _withBody('PATCH', path, data, queryParameters);

  @override
  Future<HttpResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
  }) => _withBody('DELETE', path, data, queryParameters);

  Future<HttpResponse<T>> _withBody<T>(
    String method,
    String path,
    Object? data,
    Map<String, Object?>? queryParameters,
  ) => send<T>(
    HttpRequest(
      method: method,
      path: path,
      data: data,
      queryParameters: queryParameters,
    ),
  );

  @override
  Future<HttpResponse<T>> send<T>(HttpRequest request) async {
    // The interceptors as they are now: one added mid-flight joins the next
    // request, not this one halfway through.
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

  @override
  void removeInterceptor<I extends HttpInterceptor>() =>
      _interceptors.removeWhere((interceptor) => interceptor is I);
}
