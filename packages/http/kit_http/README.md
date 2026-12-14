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
