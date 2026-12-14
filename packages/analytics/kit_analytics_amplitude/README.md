# kit_analytics_amplitude

`AmplitudeAnalytics(apiKey:)` for `kit_analytics`.

Native setup: none.

Remove:
1. Delete `packages/analytics/kit_analytics_amplitude`.
2. Drop `kit_analytics_amplitude` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `amplitudeKey` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
