# kit_push_fcm

`FcmPush()` for `kit_push` over Firebase Cloud Messaging. Wired only when `initFirebase` returned true; `NoopPush` otherwise.

Native setup: iOS: in Xcode enable the Push Notifications capability and Background Modes → Remote notifications, and upload an APNs key in the Firebase console. Android 13+: `POST_NOTIFICATIONS` is requested by `requestPermission()`.

Remove:
1. Delete `packages/push/kit_push_fcm`.
2. Drop `kit_push_fcm` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. In `apps/app/lib/di/app_container.dart` replace `firebase ? FcmPush() : const NoopPush()` with `const NoopPush()`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_push_fcm:
    path: ../../packages/push/kit_push_fcm
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
push: firebase ? FcmPush() : const NoopPush(),
```

Rules:

- Needs Firebase initialized (kit_firebase_init) and the APNs key in the Firebase console for iOS.
