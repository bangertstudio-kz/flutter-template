import 'package:kit_http/src/http_request.dart';

/// What kind of failure an [HttpFailure] is.
enum HttpFailureKind {
  /// Connecting, sending or waiting for the response took too long.
  timeout,

  /// No connection could be made.
  connection,

  /// The server's certificate was rejected.
  certificate,

  /// The server answered with a status the request does not accept.
  badResponse,

  /// The request was cancelled.
  cancelled,

  /// Anything else; [HttpFailure.cause] holds what was thrown.
  unknown,
}

/// A request that failed, whatever library sent it.
class HttpFailure implements Exception {
  /// Creates a failure of [request].
  const HttpFailure({
    required this.kind,
    required this.request,
    this.statusCode,
    this.data,
    this.cause,
    this.stackTrace,
  });

  /// What kind of failure this is.
  final HttpFailureKind kind;

  /// The request that failed.
  final HttpRequest request;

  /// The response status, when the server answered.
  final int? statusCode;

  /// The decoded response body, when the server answered with one.
  final Object? data;

  /// What the underlying library threw, if anything.
  final Object? cause;

  /// The stack trace of [cause].
  final StackTrace? stackTrace;

  /// The backend's error envelope, when the body has one:
  ///
  /// ```json
  /// {"error": {"code": "otp.cooldown", "message": "…"}}
  /// ```
  Map<Object?, Object?>? get envelope => switch (data) {
    {'error': final Map<Object?, Object?> error} => error,
    _ => null,
  };

  /// The envelope's stable error code, to match failures on.
  String? get code => switch (envelope?['code']) {
    final String code => code,
    _ => null,
  };

  /// The envelope's message for the user, already localized by the backend.
  String? get message => switch (envelope?['message']) {
    final String message when message.isNotEmpty => message,
    _ => null,
  };

  @override
  String toString() =>
      'HttpFailure(${kind.name}, ${request.method} ${request.path}'
      '${statusCode == null ? '' : ', $statusCode'})';
}
