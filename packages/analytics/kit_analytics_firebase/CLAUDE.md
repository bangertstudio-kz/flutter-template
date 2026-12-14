# kit_analytics_firebase — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics_firebase:
    path: ../../packages/analytics/kit_analytics_firebase  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (firebase) FirebaseAnalyticsAdapter(),  // inside MultiAnalytics([...])
```

## Rules

- Only when `initFirebase(...)` (kit_firebase_init) returned true; constructing it without Firebase throws.
- Never call it directly: use `c.analytics`.
