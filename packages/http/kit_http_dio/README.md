# kit_http_dio

`DioHttpClient(baseUrl:, headers:, sendTimeout:, receiveTimeout:)` — `AppHttpClient` over dio.

Native setup: none.

Swap or remove:
1. Replace (or delete) the `DioHttpClient` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/http/kit_http_dio`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_http_dio:
    path: ../../packages/http/kit_http_dio
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
http: DioHttpClient(baseUrl: env.apiBaseUrl, receiveTimeout: const Duration(seconds: 30))..addInterceptor(LoggingInterceptor(log)),
```

Rules:

- Swap with `kit_http_http` by changing this one line.
- Never expose `Dio` outside this package.
