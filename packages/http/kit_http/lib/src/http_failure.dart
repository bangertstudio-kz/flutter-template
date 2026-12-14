import 'package:kit_http/src/app_http_client.dart';

/// What went wrong with a request — the part a reader is told about.
enum HttpFailureKind {
  /// Took too long: to connect, to send, or to answer.
  timeout,

  /// No connection to be had.
  connection,

  /// The server's certificate was refused.
  certificate,

  /// An answer came, with a status the request did not accept.
  badResponse,

  /// The app called it off.
  cancelled,

  /// Anything else. [HttpFailure.cause] says what.
  unknown,
}

/// A request that did not get the answer it asked for.
///
/// The app's own, whatever package sent the request: what was asked, what
/// kind of failure it was, and — when the server did answer — its status and
/// body.
class HttpFailure implements Exception {
  const HttpFailure({
    required this.kind,
    required this.request,
    this.statusCode,
    this.data,
    this.cause,
    this.stackTrace,
  });

  final HttpFailureKind kind;
  final HttpRequest request;

  /// The status, when there was an answer.
  final int? statusCode;

  /// The answer's body, when there was one.
  final Object? data;

  /// What the package underneath threw, when that is the real answer.
  final Object? cause;
  final StackTrace? stackTrace;

  /// The backend's error envelope, when the answer carried one:
  ///
  /// ```json
  /// {"error": {"code": "otp.cooldown", "message": "…", "retry_after_ms": 57622}}
  /// ```
  Map<dynamic, dynamic>? get envelope {
    final body = data;
    if (body is! Map) return null;
    final error = body['error'];
    return error is Map ? error : null;
  }

  /// The envelope's stable half, which a refusal is matched on — never the
  /// sentence, which is retranslated per request.
  String? get code => switch (envelope?['code']) {
    final String code => code,
    _ => null,
  };

  /// The sentence the backend wrote for the reader, already in their
  /// language.
  String? get message => switch (envelope?['message']) {
    final String message when message.isNotEmpty => message,
    _ => null,
  };

  @override
  String toString() =>
      'HttpFailure(${kind.name}, ${request.method} ${request.path}'
      '${statusCode == null ? '' : ', $statusCode'})';
}
