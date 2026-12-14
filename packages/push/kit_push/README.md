# kit_push

`PushService` interface (permission, token, taps, launch payload) and `NoopPush`. Provider: `kit_push_fcm`.

Native setup: none.

Remove:
1. Delete `packages/push/kit_push`.
2. Drop `kit_push` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove `kit_push_fcm` first, then the `push` field in `apps/app/lib/di/app_container.dart`, and delete `apps/app/lib/demo/push_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_push:
    path: ../../packages/push/kit_push
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
push: firebase ? FcmPush() : const NoopPush(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
final p = await c.push.requestPermission();
if (p == PushPermission.granted) {
  final token = await c.push.token();  // send to your backend
}
c.push.onTokenRefresh.listen(sendToBackend);
c.push.onNotificationTap.listen((data) => openFrom(data));
final launch = await c.push.initialNotification();  // app opened from a push
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- `NoopPush` when Firebase is not configured: code must handle a null token.
