# kit_crash_sentry — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash_sentry:
    path: ../../packages/crash/kit_crash_sentry  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?w.wire('SentryCrashReporter', () => SentryCrashReporter(dsn: env.sentryDsn), key: env.sentryDsn),  // inside MultiCrashReporter([...])
```

## Rules

- Key: `SENTRY_DSN`.
- Sentry's own FlutterError/OnError hooks are removed on purpose (the app's hooks already report): do not re-enable them or every error is sent twice. `FlutterErrorIntegration` is removed by type through an implementation import (`package:sentry_flutter/src/...`): re-check that path after a sentry_flutter major upgrade.
- Never call it directly: use `c.crash`.
