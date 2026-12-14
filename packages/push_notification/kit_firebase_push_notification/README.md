# kit_firebase_push_notification

Firebase Cloud Messaging as the `PushService` of `kit_push_notification`.

---

## Features 🚀

- **Permission states mapped** to `granted`, `denied` and `notDetermined`.
- **Web:** pass a `vapidKey`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_firebase_push_notification:
    path: ../../packages/push_notification/kit_firebase_push_notification
```

Install:

```bash
make get
```

It implements the interface from [`kit_push_notification`](../../push_notification/kit_push_notification), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
push: firebase ? const FirebasePushService() : const NoopPushService(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_push_notification`](../../push_notification/kit_push_notification). Nothing outside the container names this package.

---

## Platform setup

iOS: in Xcode enable the Push Notifications capability and Background Modes → Remote notifications, and upload an APNs key in the Firebase console. Android 13+: `POST_NOTIFICATIONS` is requested by `requestPermission()`.

---

## Removing

1. Delete `packages/push_notification/kit_firebase_push_notification`.
2. Drop `kit_firebase_push_notification` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` replace `firebase ? const FirebasePushService() : const NoopPushService()` with `const NoopPushService()`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
