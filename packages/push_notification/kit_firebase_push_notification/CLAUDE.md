# kit_firebase_push_notification — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_firebase_push_notification:
    path: ../../packages/push_notification/kit_firebase_push_notification  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
push: firebase ? const FirebasePushService() : const NoopPushService(),
```

## Rules

- Wire it only when `initFirebase(...)` (kit_firebase_init) returned true: its first call reads `FirebaseMessaging.instance`. iOS also needs the APNs key in the Firebase console.
- `token()` is null until permission is granted, and when FCM has no token yet (e.g. no APNs on a simulator).
