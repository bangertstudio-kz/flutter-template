import 'dart:async';

import 'package:kit_http/src/http_failure.dart';
import 'package:kit_http/src/http_request.dart';
import 'package:kit_http/src/http_response.dart';
import 'package:kit_http/src/intercepted_http_client.dart';

/// An [InterceptedHttpClient] with no network: [answer] plays the server.
///
/// Interceptors run as in a real client. Without [answer], every request
/// fails with [HttpFailureKind.connection], so nothing quietly succeeds.
final class MockHttpClient extends InterceptedHttpClient {
  /// Creates a client answered by [answer].
  MockHttpClient({this.answer});

  /// Returns the response to a request, or throws an [HttpFailure].
  FutureOr<HttpResponse<Object?>> Function(HttpRequest request)? answer;

  /// Every request that reached the transport, after interceptors ran.
  final requests = <HttpRequest>[];

  @override
  Future<HttpResponse<T>> transport<T>(HttpRequest request) async {
    requests.add(request);
    final answer = this.answer;
    if (answer == null) {
      throw HttpFailure(kind: HttpFailureKind.connection, request: request);
    }
    final response = await answer(request);
    if (!request.accepts(response.statusCode)) {
      throw HttpFailure(
        kind: HttpFailureKind.badResponse,
        request: request,
        statusCode: response.statusCode,
        data: response.data,
      );
    }
    return HttpResponse<T>(
      statusCode: response.statusCode,
      request: request,
      data: response.data as T?,
      headers: response.headers,
    );
  }
}
