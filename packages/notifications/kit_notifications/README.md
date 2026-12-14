# kit_notifications

Local notifications behind one interface: permission, schedule, cancel.

---

## Features 🚀

- **Schedule by `DateTime`:** time zones are handled by the provider.
- **Tap payloads:** know which notification opened the app.
- **`NoopLocalNotifications`:** for web and platforms without a provider.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_notifications:
    path: ../../packages/notifications/kit_notifications
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
notifications: kIsWeb ? const NoopLocalNotifications() : FlutterLocalNotifications(onTap: (payload) => ...),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
if (await c.notifications.requestPermission()) {
  await c.notifications.schedule(id: 1, title: 'Water', body: 'Time to drink',
      at: DateTime.now().add(const Duration(hours: 1)), payload: 'water');
}
await c.notifications.cancel(1);
```

---

## Removing

1. Delete `packages/notifications/kit_notifications` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `notifications` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
