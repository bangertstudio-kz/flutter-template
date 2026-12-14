import 'package:kit_http/kit_http.dart';
import 'package:test/test.dart';

/// Records every hook it hears in [log], tagged with [name].
class _RecordingInterceptor extends HttpInterceptor {
  _RecordingInterceptor(this.name, this.log);

  final String name;
  final List<String> log;

  @override
  void onRequest(HttpRequest request) => log.add('$name.onRequest');

  @override
  void onResponse(HttpResponse<Object?> response) =>
      log.add('$name.onResponse');

  @override
  void onFailure(HttpFailure failure) => log.add('$name.onFailure');

  @override
  Future<HttpResponse<Object?>?> onError(
    HttpFailure failure,
    HttpRetry retry,
  ) async {
    log.add('$name.onError');
    return null;
  }
}

/// Adds a token header; on a 401 renews it and retries once.
class _RefreshInterceptor extends HttpInterceptor {
  var token = 'old';
  var refreshes = 0;

  @override
  void onRequest(HttpRequest request) =>
      request.headers['authorization'] = token;

  @override
  Future<HttpResponse<Object?>?> onError(
    HttpFailure failure,
    HttpRetry retry,
  ) async {
    if (failure.statusCode != 401 || failure.request.extra['retried'] == true) {
      return null;
    }
    refreshes++;
    token = 'new';
    return retry(failure.request.copy()..extra['retried'] = true);
  }
}

void main() {
  group('InterceptedHttpClient', () {
    test('runs hooks in the order interceptors were added', () async {
      final log = <String>[];
      final client =
          MockHttpClient(
              answer: (r) => HttpResponse(statusCode: 200, request: r),
            )
            ..addInterceptor(_RecordingInterceptor('a', log))
            ..addInterceptor(_RecordingInterceptor('b', log));
      await client.get<Object?>('/me');
      expect(log, [
        'a.onRequest',
        'b.onRequest',
        'a.onResponse',
        'b.onResponse',
      ]);
    });

    test('tells every interceptor of a failure before any onError', () async {
      final log = <String>[];
      final client = MockHttpClient()
        ..addInterceptor(_RecordingInterceptor('a', log))
        ..addInterceptor(_RecordingInterceptor('b', log));
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(isA<HttpFailure>()),
      );
      expect(log, [
        'a.onRequest',
        'b.onRequest',
        'a.onFailure',
        'b.onFailure',
        'a.onError',
        'b.onError',
      ]);
    });

    test('returns the response of a retry from onError', () async {
      final refresh = _RefreshInterceptor();
      final client = MockHttpClient(
        answer: (r) => HttpResponse(
          statusCode: r.headers['authorization'] == 'new' ? 200 : 401,
          request: r,
          data: 'ok',
        ),
      )..addInterceptor(refresh);
      final response = await client.get<String>('/me');
      expect(response.data, 'ok');
      expect(refresh.refreshes, 1);
    });

    test('a retry that fails again is not retried forever', () async {
      final refresh = _RefreshInterceptor();
      final client = MockHttpClient(
        answer: (r) => HttpResponse(statusCode: 401, request: r),
      )..addInterceptor(refresh);
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(isA<HttpFailure>().having((f) => f.statusCode, 'status', 401)),
      );
      expect(refresh.refreshes, 1);
      expect(client.requests, hasLength(2));
    });

    test('sends per-call headers', () async {
      final client = MockHttpClient(
        answer: (r) => HttpResponse(statusCode: 204, request: r),
      );
      await client.delete<void>('/items/1', headers: {'x-reason': 'test'});
      expect(client.requests.single.headers, {'x-reason': 'test'});
      expect(client.requests.single.method, 'DELETE');
    });
  });

  group('MockHttpClient', () {
    test('keeps the response headers', () async {
      final client = MockHttpClient(
        answer: (r) => HttpResponse(
          statusCode: 200,
          request: r,
          headers: const {
            'etag': ['v1'],
          },
        ),
      );
      final response = await client.get<Object?>('/me');
      expect(response.headers, {
        'etag': ['v1'],
      });
    });

    test('a status the request does not accept is a badResponse', () async {
      final client = MockHttpClient(
        answer: (r) => HttpResponse(statusCode: 404, request: r, data: 'nope'),
      );
      await expectLater(
        client.get<Object?>('/me'),
        throwsA(
          isA<HttpFailure>()
              .having((f) => f.kind, 'kind', HttpFailureKind.badResponse)
              .having((f) => f.data, 'data', 'nope'),
        ),
      );
    });

    test('acceptStatus turns any status into a response', () async {
      final client = MockHttpClient(
        answer: (r) => HttpResponse(statusCode: 404, request: r),
      );
      final response = await client.get<Object?>(
        '/me',
        acceptStatus: (_) => true,
      );
      expect(response.statusCode, 404);
    });
  });

  group('HttpFailure', () {
    test('reads code and message from the error envelope', () {
      final failure = HttpFailure(
        kind: HttpFailureKind.badResponse,
        request: HttpRequest(method: 'GET', path: '/'),
        data: {
          'error': {'code': 'otp.cooldown', 'message': 'Wait a minute'},
        },
      );
      expect(failure.code, 'otp.cooldown');
      expect(failure.message, 'Wait a minute');
    });
  });
}
