/// [AppHttpClient] over dio.
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:kit_http/kit_http.dart';

/// An [AppHttpClient] that sends with dio.
///
/// Every [DioException] leaves as an [HttpFailure].
final class DioHttpClient extends InterceptedHttpClient {
  /// Creates a client for [baseUrl] that sends [headers] with every request.
  ///
  /// [timeout] limits connecting and each wait for response data; null waits
  /// forever. [adapter] replaces dio's network layer, for tests.
  DioHttpClient({
    required String baseUrl,
    Map<String, String> headers = const {},
    Duration? timeout,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           headers: headers,
           connectTimeout: timeout,
           receiveTimeout: timeout,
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
        data: await _body(request),
        queryParameters: {
          for (final MapEntry(:key, :value)
              in (request.queryParameters ?? const {}).entries)
            key: ?value,
        },
        options: Options(
          method: request.method,
          headers: request.headers,
          responseType: switch (request.responseType) {
            HttpResponseType.json => ResponseType.json,
            HttpResponseType.bytes => ResponseType.bytes,
            HttpResponseType.plain => ResponseType.plain,
            HttpResponseType.stream => ResponseType.stream,
          },
          validateStatus: (status) => status != null && request.accepts(status),
        ),
      );
    } on DioException catch (error, stackTrace) {
      var data = error.response?.data;
      // A rejected stream: release the connection, never hand out the body.
      if (data is ResponseBody) {
        unawaited(data.stream.listen(null).cancel());
        data = null;
      }
      throw HttpFailure(
        kind: _kind(error.type),
        request: request,
        statusCode: error.response?.statusCode,
        data: data,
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

  /// Converts an [HttpMultipart] to dio's form; other data passes as is.
  ///
  /// Built on every send: dio cannot send one `FormData` twice, and a retry
  /// sends the request again.
  static Future<Object?> _body(HttpRequest request) async {
    final data = request.data;
    if (data is! HttpMultipart) return data;
    final form = FormData()..fields.addAll(data.fields);
    for (final file in data.files) {
      form.files.add(MapEntry(file.field, await _file(request, file)));
    }
    return form;
  }

  static Future<MultipartFile> _file(HttpRequest request, HttpFile file) async {
    switch (file) {
      case HttpBytesFile(:final bytes):
        return MultipartFile.fromBytes(bytes, filename: file.filename);
      case HttpPathFile(:final path):
        try {
          return await MultipartFile.fromFile(path, filename: file.filename);
          // FileSystemException: dart:io is not importable on web.
        } on Exception catch (error, stackTrace) {
          throw HttpFailure(
            kind: HttpFailureKind.unknown,
            request: request,
            cause: error,
            stackTrace: stackTrace,
          );
        }
    }
  }

  static HttpFailureKind _kind(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => HttpFailureKind.timeout,
    DioExceptionType.connectionError => HttpFailureKind.connection,
    DioExceptionType.badCertificate => HttpFailureKind.certificate,
    DioExceptionType.badResponse => HttpFailureKind.badResponse,
    DioExceptionType.cancel => HttpFailureKind.cancelled,
    DioExceptionType.unknown => HttpFailureKind.unknown,
  };
}
