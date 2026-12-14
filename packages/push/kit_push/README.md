# kit_push

`PushService` interface (permission, token, taps, launch payload) and `NoopPush`. Provider: `kit_push_fcm`.

Native setup: none.

Remove:
1. Delete `packages/push/kit_push`.
2. Drop `kit_push` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove `kit_push_fcm` first, then the `push` field in `apps/app/lib/di/app_container.dart`, and delete `apps/app/lib/demo/push_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
