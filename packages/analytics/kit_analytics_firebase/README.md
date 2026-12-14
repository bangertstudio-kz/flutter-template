# kit_analytics_firebase

`FirebaseAnalyticsAdapter()` for `kit_analytics`. Wired only when `initFirebase` returned true.

Native setup: none beyond `kit_firebase_init`.

Remove:
1. Delete `packages/analytics/kit_analytics_firebase`.
2. Drop `kit_analytics_firebase` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `if (firebase) FirebaseAnalyticsAdapter()` line in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
