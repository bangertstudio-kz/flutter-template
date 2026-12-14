# kit_push_notification

Push notifications behind one interface: permission, token, taps.

---

## Features 🚀

- **Token and refresh stream:** send them to your backend.
- **Taps:** a stream of taps plus the notification that launched the app.
- **Providers:** `kit_firebase_push_notification` (Firebase), `kit_hms_push_notification` (Huawei); `provider` tags each token for the backend.
- **`NoopPushService`:** when push is not configured.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_push_notification:
    path: ../../packages/push_notification/kit_push_notification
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
push: wire(...HmsPushService...) ?? (firebase ? const FirebasePushService() : const NoopPushService()),  // HMS for AppGallery builds
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final p = await c.push.requestPermission();
if (p == PushPermission.granted) {
  final token = await c.push.token();  // send to your backend with c.push.provider (fcm / hms)
}
c.push.onTokenRefresh.listen(sendToBackend);
c.push.onNotificationTap.listen((data) => openFrom(data));
final launch = await c.push.initialNotification();  // app opened from a push
```

---

## Removing

1. Delete `packages/push_notification/kit_push_notification`.
2. Drop `kit_push_notification` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove `kit_firebase_push_notification` first, then the `push` field in `apps/app/lib/di/app_container.dart`, and delete `apps/app/lib/demo/push_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
