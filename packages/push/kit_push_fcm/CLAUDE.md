# kit_push_fcm — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_push_fcm:
    path: ../../packages/push/kit_push_fcm  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
push: firebase ? FcmPush() : const NoopPush(),
```

## Rules

- Needs Firebase initialized (kit_firebase_init) and the APNs key in the Firebase console for iOS.
