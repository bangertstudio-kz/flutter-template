# kit_http_dio

`DioHttpClient(baseUrl:, headers:, sendTimeout:, receiveTimeout:)` — `AppHttpClient` over dio.

Native setup: none.

Swap or remove:
1. Replace (or delete) the `DioHttpClient` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/http/kit_http_dio`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
