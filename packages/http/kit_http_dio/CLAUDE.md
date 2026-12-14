# kit_http_dio — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_http_dio:
    path: ../../packages/http/kit_http_dio  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
http: w.observed(env.apiBaseUrl, (url) => DioHttpClient(baseUrl: url)),  // adds LoggingInterceptor (+ Peek in debug)
// options: DioHttpClient(baseUrl: ..., headers: {'x-app': 'demo'}, timeout: const Duration(seconds: 30))
```

## Rules

- Swap with `kit_http_http` by changing this one line.
- Never expose `Dio` outside this package.
