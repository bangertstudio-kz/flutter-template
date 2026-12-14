# kit_crash_appmetrica — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash_appmetrica:
    path: ../../packages/crash/kit_crash_appmetrica  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?w.wire('AppMetricaCrashReporter', () => AppMetricaCrashReporter(apiKey: env.appmetricaKey), key: env.appmetricaKey, mobileOnly: true),
```

## Rules

- Key: `APPMETRICA_KEY`; activates AppMetrica itself. Mobile-only.
- Never call it directly: use `c.crash`.
