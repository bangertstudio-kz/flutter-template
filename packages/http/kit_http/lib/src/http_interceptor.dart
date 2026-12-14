import 'dart:async';

import 'package:kit_http/src/app_http_client.dart';

/// Sends a request again, through every interceptor — how one that has put
/// something right tries once more.
typedef HttpRetry = Future<HttpResponse<Object?>> Function(HttpRequest request);

/// Something every request passes through: on its way out, and on its way
/// back.
///
/// Two kinds of hook. [onRequest], [onResponse] and [onFailure] are heard by
/// every interceptor, in the order they were added — to change a request, or
/// only to see what happened. [onError] is where a failure is put right: it is
/// offered to each interceptor in turn until one answers for it, and when
/// every one has handed it on, the caller gets it.
abstract class HttpInterceptor {
  const HttpInterceptor();

  /// Before the request is sent. Adds to [HttpRequest.headers] in place.
  FutureOr<void> onRequest(HttpRequest request) {}

  /// After it was answered.
  void onResponse(HttpResponse<Object?> response) {}

  /// After it failed, before any interceptor tries to put it right — so a 401
  /// that another goes on to renew is still seen as the 401 it was.
  void onFailure(HttpFailure failure) {}

  /// After it failed: an answer, if this interceptor can get one — usually by
  /// putting right what was wrong and [retry]ing — or null to hand the
  /// failure on. Throwing puts what was thrown in its place and ends the
  /// round.
  Future<HttpResponse<Object?>?> onError(
    HttpFailure failure,
    HttpRetry retry,
  ) async => null;
}
