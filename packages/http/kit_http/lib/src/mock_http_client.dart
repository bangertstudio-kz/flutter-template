import 'dart:async';

import 'package:kit_http/src/app_http_client.dart';
import 'package:kit_http/src/intercepted_http_client.dart';

/// [AppHttpClient] with no network behind it: [answer] replies to every
/// request, and [requests] keeps each one as it was sent — interceptors and
/// all, since the round is the same as the real client's.
///
/// With no [answer], every request fails as a dropped connection would. The
/// mock flavour builds a client only because the container declares one, and
/// nothing should quietly succeed against it.
final class MockHttpClient extends InterceptedHttpClient {
  MockHttpClient({this.answer});

  /// The server: a status and a body for a request, or a thrown failure.
  FutureOr<HttpResponse<Object?>> Function(HttpRequest request)? answer;

  final requests = <HttpRequest>[];

  @override
  Future<HttpResponse<T>> transport<T>(HttpRequest request) async {
    requests.add(request);
    final answer = this.answer;
    if (answer == null) {
      throw HttpFailure(kind: HttpFailureKind.connection, request: request);
    }
    final response = await answer(request);
    final accepted =
        request.acceptStatus ?? (status) => status >= 200 && status < 300;
    if (!accepted(response.statusCode)) {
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
    );
  }
}
