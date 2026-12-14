# kit_analytics — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_analytics:
    path: ../../packages/analytics/kit_analytics  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
analytics: MultiAnalytics([LoggerAnalytics(log), ?w.wire(...), ...], logger: log),
```

## Use

```dart
final c = context.services;
await c.analytics.logEvent('purchase_done', {'plan': 'year'});
await c.analytics.setUser(const AnalyticsUser(userId: '42', attributes: {'plan': 'pro'}));
await c.analytics.logout();
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Always fan out through `MultiAnalytics`: a failing child is logged, never thrown.
- `initialize()` runs in `AppContainerFactory` (`apps/app/lib/di/app_container_factory.dart`); do not call it again.
- New provider = new package `kit_analytics_<name>` with `final class X implements Analytics`, added to the `MultiAnalytics` list via `?w.wire(...)`.
- Event params are `Map<String, Object>`: no null values.
- Tests: `MockAnalytics()` keeps `events` and `user`.
