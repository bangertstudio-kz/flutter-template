# kit_crash_sentry

`SentryCrash(dsn:)` for `kit_crash`.

Native setup: none (for symbolicated stacks add the Sentry Gradle/Xcode upload steps in your app).

Remove:
1. Delete `packages/crash/kit_crash_sentry`.
2. Drop `kit_crash_sentry` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `sentryDsn` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_crash_sentry:
    path: ../../packages/crash/kit_crash_sentry
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
?wire('SentryCrash', env.sentryDsn, () => SentryCrash(dsn: env.sentryDsn)),  // inside MultiCrash([...])
```

Rules:

- Key: `SENTRY_DSN`.
- Sentry's own FlutterError/OnError hooks are removed on purpose (the app's hooks already report): do not re-enable them or every error is sent twice.
- Never call it directly: use `c.crash`.
