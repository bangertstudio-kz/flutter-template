# kit_http_http

`HttpPackageClient(baseUrl:, headers:, timeout:)` — `AppHttpClient` over package:http. A repeated multipart field keeps its last value (package:http stores fields in a map).

Native setup: none.

Swap or remove:
1. Replace (or delete) the `HttpPackageClient` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/http/kit_http_http`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
