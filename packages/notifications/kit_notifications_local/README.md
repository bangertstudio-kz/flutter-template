# kit_notifications_local

`FlutterLocalNotifications(onTap:)` — `LocalNotifications` over flutter_local_notifications, in the device time zone (inexact on Android: no exact-alarm permission).

Native setup: Android `RECEIVE_BOOT_COMPLETED`, the two `com.dexterous.flutterlocalnotifications.*` receivers in `AndroidManifest.xml`, core library desugaring in `android/app/build.gradle.kts`; iOS/macOS none.

Swap or remove:
1. Replace (or delete) the `FlutterLocalNotifications` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/notifications/kit_notifications_local`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_notifications_local:
    path: ../../packages/notifications/kit_notifications_local
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
notifications: FlutterLocalNotifications(onTap: (payload) => ...),
```

Rules:

- Android scheduling is inexact (minutes late is normal).
- `onTap` gets the `payload`; route from it in the app.
