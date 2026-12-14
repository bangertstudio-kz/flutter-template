# kit_analytics_appmetrica

AppMetrica for `kit_analytics`.

---

## Features 🚀

- **Drop-in provider:** one line in the `MultiAnalytics` list.
- **Mobile only:** skipped on desktop and web.
- **Off without a key:** an empty `APPMETRICA_KEY` skips it.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_analytics_appmetrica:
    path: ../../packages/analytics/kit_analytics_appmetrica
```

Install:

```bash
make get
```

It implements the interface from [`kit_analytics`](../../analytics/kit_analytics), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
?w.wire('AppMetricaAnalytics', () => AppMetricaAnalytics(apiKey: env.appmetricaKey), key: env.appmetricaKey, mobileOnly: true),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_analytics`](../../analytics/kit_analytics). Nothing outside the container names this package.

---

## Removing

1. Delete `packages/analytics/kit_analytics_appmetrica`.
2. Drop `kit_analytics_appmetrica` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `appmetricaKey` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
