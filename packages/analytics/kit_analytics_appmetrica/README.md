# kit_analytics_appmetrica

`AppMetricaAnalytics(apiKey:)` for `kit_analytics`. iOS/Android only; the container skips it elsewhere.

Native setup: none.

Remove:
1. Delete `packages/analytics/kit_analytics_appmetrica`.
2. Drop `kit_analytics_appmetrica` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `appmetricaKey` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_analytics_appmetrica:
    path: ../../packages/analytics/kit_analytics_appmetrica
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
?wire('AppMetricaAnalytics', env.appmetricaKey, () => AppMetricaAnalytics(apiKey: env.appmetricaKey), mobileOnly: true),
```

Rules:

- Key: `APPMETRICA_KEY`. Mobile-only: `mobileOnly: true` keeps it off desktop/web.
- Shares the key with `kit_crash_appmetrica`.
- Never call it directly: use `c.analytics`.
