# kit_firebase_push_notification — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_firebase_push_notification:
    path: ../../packages/push_notification/kit_firebase_push_notification  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
push: firebase ? FirebasePushService() : const NoopPushService(),
```

## Rules

- Needs Firebase initialized (kit_firebase_init) and the APNs key in the Firebase console for iOS.
