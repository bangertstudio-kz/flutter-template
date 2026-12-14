import 'package:kit_logger/kit_logger.dart';

import 'app_http_client.dart';

/// Writes every request, response and failure to an [AppLogger].
class LoggingInterceptor extends HttpInterceptor {
  const LoggingInterceptor(this.logger);

  final AppLogger logger;
  static const _channel = LogChannel('http', title: 'HTTP');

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
