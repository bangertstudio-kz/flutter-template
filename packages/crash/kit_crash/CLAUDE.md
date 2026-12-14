# kit_crash — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash:
    path: ../../packages/crash/kit_crash  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
crash: MultiCrashReporter([LoggerCrashReporter(log), ?w.wire(...), ...], logger: log),
```

## Use

```dart
final c = context.services;
try {
  await risky();
} catch (e, s) {
  c.crash.record(e, s, params: {'screen': 'checkout'});  // fatal: true only for uncaught errors
}
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `main.dart` already routes zone errors, `FlutterError.onError` and `PlatformDispatcher.onError` to `crash.record`: record only errors you catch yourself.
- `record` returns `FutureOr<void>` (the zone handler calls it synchronously); do not await it in hot paths. `MultiCrashReporter` logs sync and async child failures and never throws.
- `params` is `Map<String, Object>`: no null values.
- New provider = new package `kit_crash_<name>` with `final class X implements CrashReporter`.
- Tests: `MockCrashReporter().errors`.
