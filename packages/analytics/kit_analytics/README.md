# kit_analytics

Product analytics behind one interface: log events and users once, send them to every provider you connect.

---

## Features 🚀

- **One call, every provider:** `MultiAnalytics` fans each event out to all connected services.
- **Failure isolation:** a provider that throws is logged and skipped; the others still get the event.
- **No SDK inside:** pure Dart. Providers live in `kit_analytics_<provider>`.
- **Built-ins:** `LoggerAnalytics` (events to the log), `NoopAnalytics`, `MockAnalytics` (records calls, for tests).

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_analytics:
    path: ../../packages/analytics/kit_analytics
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
analytics: MultiAnalytics([LoggerAnalytics(log), ?wire(...), ...], logger: log)
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.analytics.logEvent('purchase_done', {'plan': 'year'});
await c.analytics.setUser(const AnalyticsUser(userId: '42', email: 'a@b.c'));
await c.analytics.logout();
```

---

## Removing

1. Delete `packages/analytics/`.
2. Drop the packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `analytics` field and its wiring in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/analytics_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
