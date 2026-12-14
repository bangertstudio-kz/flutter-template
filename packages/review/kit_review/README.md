# kit_review

`ReviewService(KeyValueStorage)`: `maybeAsk()` shows the store review sheet at most once per `cooldown` (7 days by default); `canAsk()`, `openStore()`. Needs `kit_storage`.

Native setup: none. On iOS the sheet appears only in TestFlight/App Store builds (the OS throttles it too).

Remove:
1. Delete `packages/review/kit_review`.
2. Drop `kit_review` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `review` field in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/review_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
