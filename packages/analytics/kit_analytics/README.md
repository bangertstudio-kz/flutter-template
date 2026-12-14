# kit_analytics

`BaseAnalytics` interface plus `MultiAnalytics` (fan-out; a failing provider is logged and skipped),
`NoopAnalytics` and `LoggerAnalytics`. Providers: `kit_analytics_appmetrica`, `kit_analytics_amplitude`,
`kit_analytics_firebase`, `kit_analytics_facebook`.

Native setup: none.

Remove (only together with every kit_analytics_* package and `kit_state`, which reports through it):
1. Delete `packages/analytics/`.
2. Drop the packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `analytics` field and its wiring in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/analytics_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
