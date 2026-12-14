# kit_notifications_local — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_notifications_local:
    path: ../../packages/notifications/kit_notifications_local  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
notifications: FlutterLocalNotifications(onTap: (payload) => ...),
```

## Rules

- Android scheduling is inexact (minutes late is normal).
- `onTap` gets the `payload`; route from it in the app.
