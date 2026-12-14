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

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_analytics:
    path: ../../packages/analytics/kit_analytics
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
analytics: MultiAnalytics([LoggerAnalytics(log), ?wire(...), ...], logger: log)
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.analytics.logEvent('purchase_done', {'plan': 'year'});
await c.analytics.setUser(const AnalyticsUser(userId: '42', email: 'a@b.c'));
await c.analytics.logout();
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Always fan out through `MultiAnalytics`: a failing child is logged, never thrown.
- `initialize()` runs in `initServices` (`apps/app/lib/bootstrap.dart`); do not call it again.
- New provider = new package `kit_analytics_<name>` with `class X extends BaseAnalytics`, added to the `MultiAnalytics` list via `?wire(...)`.
