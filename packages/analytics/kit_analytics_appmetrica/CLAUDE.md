# kit_analytics_appmetrica — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics_appmetrica:
    path: ../../packages/analytics/kit_analytics_appmetrica  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?w.wire('AppMetricaAnalytics', () => AppMetricaAnalytics(apiKey: env.appmetricaKey), key: env.appmetricaKey, mobileOnly: true),
```

## Rules

- Key: `APPMETRICA_KEY`. Mobile-only: `mobileOnly: true` keeps it off desktop/web.
- Shares the key with `kit_crash_appmetrica`.
- Never call it directly: use `c.analytics`.
