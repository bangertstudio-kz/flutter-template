# kit_crash_appmetrica

`AppMetricaCrash(apiKey:)` for `kit_crash`. Activates AppMetrica itself, so it works with or without `kit_analytics_appmetrica`. iOS/Android only.

Native setup: none.

Remove:
1. Delete `packages/crash/kit_crash_appmetrica`.
2. Drop `kit_crash_appmetrica` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `appmetricaKey` (if no longer used by analytics) from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
