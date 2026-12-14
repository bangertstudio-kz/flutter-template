# kit_notifications — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_notifications:
    path: ../../packages/notifications/kit_notifications  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
notifications: web ? const NoopLocalNotifications() : FlutterLocalNotifications(onTap: (payload) => ...),
```

## Use

```dart
final c = context.services;
if (await c.notifications.requestPermission()) {
  await c.notifications.schedule(id: 1, title: 'Water', body: 'Time to drink',
      at: DateTime.now().add(const Duration(hours: 1)), payload: 'water');
}
await c.notifications.cancel(1);
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `initialize()` runs in `AppContainerFactory` (a second call is a no-op).
- Ask permission behind a button, not on start.
- Use stable ids per reminder so you can cancel/replace it.
