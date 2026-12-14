# kit_crash_firebase — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash_firebase:
    path: ../../packages/crash/kit_crash_firebase  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (firebase) const FirebaseCrashReporter(),  // inside MultiCrashReporter([...])
```

## Rules

- Wire it only when `initFirebase(...)` (kit_firebase_init) returned true: its first call reads `FirebaseCrashlytics.instance`, which throws without Firebase.
- Every `record` is sent as non-fatal; uncaught errors too (the interface has no fatal flag).
- Never call it directly: use `c.crash`.
