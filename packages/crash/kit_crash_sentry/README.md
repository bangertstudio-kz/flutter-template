# kit_crash_sentry

`SentryCrash(dsn:)` for `kit_crash`.

Native setup: none (for symbolicated stacks add the Sentry Gradle/Xcode upload steps in your app).

Remove:
1. Delete `packages/crash/kit_crash_sentry`.
2. Drop `kit_crash_sentry` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `sentryDsn` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
