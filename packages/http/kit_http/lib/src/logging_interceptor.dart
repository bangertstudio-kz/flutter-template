import 'package:kit_http/src/http_failure.dart';
import 'package:kit_http/src/http_interceptor.dart';
import 'package:kit_http/src/http_request.dart';
import 'package:kit_http/src/http_response.dart';
import 'package:kit_logger/kit_logger.dart';

/// Writes every request, response and failure to a [Logger].
class LoggingInterceptor extends HttpInterceptor {
  /// Creates an interceptor that writes to [logger].
  const LoggingInterceptor(this.logger);

  static const _channel = LogChannel('http', title: 'HTTP');

  /// Where entries are written.
  final Logger logger;

  @override
  void onRequest(HttpRequest request) =>
      logger.debug('→ ${request.method} ${request.path}', channel: _channel);

  @override
  void onResponse(HttpResponse<Object?> response) => logger.debug(
    '← ${response.statusCode} ${response.request.method} ${response.request.path}',
    channel: _channel,
  );

  @override
  void onFailure(HttpFailure failure) =>
      logger.warning('✕ $failure', channel: _channel);
}
