import 'dart:async';

import 'package:kit_http/src/http_failure.dart';
import 'package:kit_http/src/http_request.dart';
import 'package:kit_http/src/http_response.dart';

/// Sends a request again through every interceptor.
typedef HttpRetry = Future<HttpResponse<Object?>> Function(HttpRequest request);

/// A hook every request of a client passes through.
///
/// [onRequest], [onResponse] and [onFailure] run on every interceptor, in the
/// order they were added. [onError] is offered to each in turn until one
/// returns a response; if none does, the caller gets the failure.
abstract class HttpInterceptor {
  /// Creates an interceptor.
  const HttpInterceptor();

  /// Runs before [request] is sent; may add to its headers in place.
  FutureOr<void> onRequest(HttpRequest request) {}

  /// Runs after a response was accepted.
  void onResponse(HttpResponse<Object?> response) {}

  /// Runs after a failure, before any [onError], so every interceptor sees
  /// the original failure.
  void onFailure(HttpFailure failure) {}

  /// Returns a response that replaces [failure], or null to pass it on.
  ///
  /// A retry goes through every interceptor again, this one included, so a
  /// retry that fails the same way calls [onError] again. Mark the retried
  /// request to retry only once:
  ///
  /// ```dart
  /// if (failure.statusCode != 401 || failure.request.extra['retried'] == true) {
  ///   return null;
  /// }
  /// await refreshToken();
  /// return retry(failure.request.copy()..extra['retried'] = true);
  /// ```
  ///
  /// Throwing replaces the failure with what was thrown.
  Future<HttpResponse<Object?>?> onError(
    HttpFailure failure,
    HttpRetry retry,
  ) async => null;
}
