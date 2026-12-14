# kit_crash_appmetrica

AppMetrica crash reporting for `kit_crash`.

---

## Features 🚀

- **Drop-in reporter:** one line in the `MultiCrashReporter` list.
- **Activates AppMetrica itself.**
- **Mobile only.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_crash_appmetrica:
    path: ../../packages/crash/kit_crash_appmetrica
```

Install:

```bash
make get
```

It implements the interface from [`kit_crash`](../../crash/kit_crash), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
?w.wire('AppMetricaCrashReporter', () => AppMetricaCrashReporter(apiKey: env.appmetricaKey), key: env.appmetricaKey, mobileOnly: true),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_crash`](../../crash/kit_crash). Nothing outside the container names this package.

---

## Removing

1. Delete `packages/crash/kit_crash_appmetrica`.
2. Drop `kit_crash_appmetrica` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `appmetricaKey` (if no longer used by analytics) from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
