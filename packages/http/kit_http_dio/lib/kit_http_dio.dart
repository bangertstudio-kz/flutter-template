import 'package:dio/dio.dart';
import 'package:kit_http/kit_http.dart';
import 'package:meta/meta.dart';

/// [AppHttpClient] over Dio — the one place in the app that knows the
/// package. Dio only sends: the interceptors, logging among them, are the
/// base class's, and every `DioException` leaves here as an [HttpFailure].
///
/// Everything about the app rather than the package is handed in — where the
/// backend is, what every request carries, how long to wait — so this file
/// holds no settings of its own, and the place that builds it is the one
/// place they are read from.
final class DioHttpClient extends InterceptedHttpClient {
  DioHttpClient({
    required String baseUrl,
    Map<String, Object> headers = const {},
    Duration? sendTimeout,
    Duration? receiveTimeout,
    @visibleForTesting HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           headers: headers,
           sendTimeout: sendTimeout,
           receiveTimeout: receiveTimeout,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;

  @override
  Future<HttpResponse<T>> transport<T>(HttpRequest request) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        request.path,
        data: await _body(request.data),
        queryParameters: request.queryParameters,
        options: Options(
          method: request.method,
          headers: request.headers,
          responseType: switch (request.responseType) {
            HttpResponseType.json => ResponseType.json,
            HttpResponseType.bytes => ResponseType.bytes,
            HttpResponseType.plain => ResponseType.plain,
            HttpResponseType.stream => ResponseType.stream,
          },
          validateStatus: switch (request.acceptStatus) {
            final accept? => (status) => status != null && accept(status),
            null => null,
          },
        ),
      );
    } on DioException catch (error, stackTrace) {
      throw HttpFailure(
        kind: _kind(error.type),
        request: request,
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        cause: error.error,
        stackTrace: stackTrace,
      );
    }
    return HttpResponse<T>(
      statusCode: response.statusCode ?? 0,
      request: request,
      data: switch (response.data) {
        final ResponseBody body => body.stream.cast<List<int>>(),
        final other => other,
      } as T?,
      headers: response.headers.map,
    );
  }

  /// A multipart body made into Dio's form — afresh on every send, since Dio
  /// will not send the same `FormData` twice and a retry sends it again.
  static Future<Object?> _body(Object? data) async {
    if (data is! HttpMultipart) return data;
    final form = FormData()..fields.addAll(data.fields);
    for (final file in data.files) {
      form.files.add(
        MapEntry(file.field, switch (file) {
          HttpFile(:final bytes?) => MultipartFile.fromBytes(
            bytes,
            filename: file.filename,
          ),
          HttpFile(:final path?) => await MultipartFile.fromFile(
            path,
            filename: file.filename,
          ),
          _ => throw ArgumentError.value(file, 'file', 'no bytes and no path'),
        }),
      );
    }
    return form;
  }

  static HttpFailureKind _kind(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    // Dio's own transformer running long. The reader cannot tell it from the
    // network and would not act differently if they could.
    DioExceptionType.transformTimeout => HttpFailureKind.timeout,
    DioExceptionType.connectionError => HttpFailureKind.connection,
    DioExceptionType.badCertificate => HttpFailureKind.certificate,
    DioExceptionType.badResponse => HttpFailureKind.badResponse,
    DioExceptionType.cancel => HttpFailureKind.cancelled,
    DioExceptionType.unknown => HttpFailureKind.unknown,
  };
}
