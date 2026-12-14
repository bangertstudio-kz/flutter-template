# kit_notifications_local

flutter_local_notifications as the `LocalNotifications` of `kit_notifications`.

---

## Features 🚀

- **Device time zone:** detected and loaded in `initialize()`.
- **No exact-alarm permission:** Android scheduling is inexact, so no Play review needed.
- **Android 13+ permission** handled.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_notifications_local:
    path: ../../packages/notifications/kit_notifications_local
```

Install:

```bash
make get
```

It implements the interface from [`kit_notifications`](../../notifications/kit_notifications), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
notifications: FlutterLocalNotifications(onTap: (payload) => ...),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_notifications`](../../notifications/kit_notifications). Nothing outside the container names this package.

---

## Platform setup

Android `RECEIVE_BOOT_COMPLETED`, the two `com.dexterous.flutterlocalnotifications.*` receivers in `AndroidManifest.xml`, core library desugaring in `android/app/build.gradle.kts`; iOS/macOS none.

---

## Removing

1. Replace (or delete) the `FlutterLocalNotifications` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/notifications/kit_notifications_local`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
