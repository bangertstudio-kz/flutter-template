# kit_analytics_firebase — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics_firebase:
    path: ../../packages/analytics/kit_analytics_firebase  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (firebase) const FirebaseAnalytics(),  // inside MultiAnalytics([...])
```

## Rules

- Wire it only when `initFirebase(...)` (kit_firebase_init) returned true: its first call reads `FirebaseAnalytics.instance`, which throws without Firebase.
- Sends the user id and `attributes` (Firebase forbids personal data: neither may identify a person).
- Never call it directly: use `c.analytics`.
