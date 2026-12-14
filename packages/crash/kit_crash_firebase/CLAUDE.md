# kit_crash_firebase — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_crash_firebase:
    path: ../../packages/crash/kit_crash_firebase  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (firebase) FirebaseCrashReporter(),  // inside MultiCrashReporter([...])
```

## Rules

- Only when Firebase initialized (kit_firebase_init).
- Never call it directly: use `c.crash`.
