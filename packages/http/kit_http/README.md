# kit_http

`AppHttpClient` (get/post/put/patch/delete/send; multipart via `HttpMultipart`; `HttpResponseType.stream` for SSE and downloads), the `HttpInterceptor` chain (`onError` can retry), `HttpFailure` (`kind`, `statusCode`, error envelope `code`/`message`), `InterceptedHttpClient` (base class every provider extends), `LoggingInterceptor` and `MockHttpClient`. Auth/token interceptors stay in your app.

Pure interface, no SDK. Providers: `kit_http_dio`, `kit_http_http` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_http_<name>` package implementing the interface.

Used by `kit_llm_remote`.

Remove (only together with its providers):
1. Delete `packages/http/kit_http` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `http` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_http:
    path: ../../packages/http/kit_http
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
http: DioHttpClient(baseUrl: env.apiBaseUrl)..addInterceptor(LoggingInterceptor(log)),
```

Use:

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

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider. Never import dio or package:http in a feature.
- Paths are relative to the client base URL; a full `https://...` path is used as-is.
- Errors are always `HttpFailure`, never `DioException` / `ClientException`.
- Auth / refresh-token logic = an `HttpInterceptor` in the app (`onRequest` adds headers, `onError` can `retry`).
- Another API (different host, different auth) = its own client instance, not the backend one.
- New provider (chopper...) = package `kit_http_<name>` with `final class X extends InterceptedHttpClient` implementing only `transport<T>(HttpRequest)`.
- Tests: `MockHttpClient(answer: (r) => HttpResponse(statusCode: 200, request: r, data: {...}))`, then check `.requests`.
