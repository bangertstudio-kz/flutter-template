# kit_http — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_http:
    path: ../../packages/http/kit_http  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
http: DioHttpClient(baseUrl: env.apiBaseUrl)..addInterceptor(LoggingInterceptor(log)),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
try {
  final res = await c.http.get<Map<String, Object?>>('/me');
  final me = res.data!;
  await c.http.post<void>('/items', data: {'title': 'x'});
} on HttpFailure catch (f) {
  // f.kind (timeout, connection, badResponse...), f.statusCode, f.code / f.message from the backend envelope
}
// Streaming (SSE, downloads):
final res = await c.http.send<Stream<List<int>>>(HttpRequest(
  method: 'GET', path: '/events',
  responseType: HttpResponseType.stream, acceptStatus: (_) => true));
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider. Never import dio or package:http in a feature.
- Paths are relative to the client base URL; a full `https://...` path is used as-is.
- Errors are always `HttpFailure`, never `DioException` / `ClientException`.
- Auth / refresh-token logic = an `HttpInterceptor` in the app (`onRequest` adds headers, `onError` can `retry`).
- Another API (different host, different auth) = its own client instance, not the backend one.
- New provider (chopper...) = package `kit_http_<name>` with `final class X extends InterceptedHttpClient` implementing only `transport<T>(HttpRequest)`.
- Tests: `MockHttpClient(answer: (r) => HttpResponse(statusCode: 200, request: r, data: {...}))`, then check `.requests`.
