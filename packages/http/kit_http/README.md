# kit_http

`AppHttpClient` (get/post/put/patch/delete/send, multipart via `HttpMultipart`), `DioHttpClient`,
`HttpInterceptor` chain (`addInterceptor` / `removeInterceptor`; `onError` can retry),
`HttpFailure` (`kind`, `statusCode`, error envelope `code`/`message`), `LoggingInterceptor`
(to `kit_logger`) and `MockHttpClient`. Ported from attractor_core; auth/token interceptors stay in
your app (add one with `addInterceptor`).

Native setup: none.

Remove:
1. Delete `packages/http/kit_http`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `http` field in `apps/app/lib/di/app_container.dart` and `API_BASE_URL` from `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/http_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
