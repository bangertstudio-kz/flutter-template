# kit_http_http — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_http_http:
    path: ../../packages/http/kit_http_http  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
http: HttpPackageClient(baseUrl: env.apiBaseUrl, timeout: const Duration(seconds: 30))..addInterceptor(LoggingInterceptor(log)),
```

## Rules

- Swap with `kit_http_dio` by changing this one line.
- Repeated multipart fields keep only the last value (package:http limitation).
