# kit_crash_sentry — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash_sentry:
    path: ../../packages/crash/kit_crash_sentry  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?wire('SentryCrashReporter', env.sentryDsn, () => SentryCrashReporter(dsn: env.sentryDsn)),  // inside MultiCrashReporter([...])
```

## Rules

- Key: `SENTRY_DSN`.
- Sentry's own FlutterError/OnError hooks are removed on purpose (the app's hooks already report): do not re-enable them or every error is sent twice.
- Never call it directly: use `c.crash`.
