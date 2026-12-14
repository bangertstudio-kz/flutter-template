# kit_local_notifications

`LocalNotifications(FlutterLocalNotificationsPlugin)`: `init()` (loads time zones and the device
zone, initializes the plugin, asks nothing), `requestPermission()`, `schedule(id, title, body, at)`
(inexact on Android, so no exact-alarm permission), `cancel(id)`, `cancelAll()`, `onTap(payload)`.
What to schedule and when stays in your app.

Native setup (already in `apps/app`):
- Android: `RECEIVE_BOOT_COMPLETED` and the two `com.dexterous.flutterlocalnotifications.*` receivers
  in `AndroidManifest.xml`; core library desugaring in `android/app/build.gradle.kts`.
- iOS/macOS: none.

Remove:
1. Delete `packages/notifications/kit_local_notifications`.
2. Drop it (and `flutter_local_notifications`) from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `notifications` field in `apps/app/lib/di/app_container.dart` and its `optional('notifications', …)` in `main.dart`.
4. Delete `apps/app/lib/demo/notifications_tile.dart` and its line in `demo_screen.dart`.
5. Delete the receivers, `RECEIVE_BOOT_COMPLETED` and the desugaring lines (unless another plugin needs them).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
