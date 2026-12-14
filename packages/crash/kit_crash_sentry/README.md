# kit_crash_sentry

Sentry for `kit_crash`.

---

## Features 🚀

- **Drop-in reporter:** one line in the `MultiCrashReporter` list.
- **No duplicates:** Sentry's own global hooks are disabled; the app's hooks already report.
- **Off without a DSN.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_crash_sentry:
    path: ../../packages/crash/kit_crash_sentry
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
?w.wire('SentryCrashReporter', () => SentryCrashReporter(dsn: env.sentryDsn), key: env.sentryDsn),  // inside MultiCrashReporter([...])
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_crash`](../../crash/kit_crash). Nothing outside the container names this package.

---

## Platform setup

none (for symbolicated stacks add the Sentry Gradle/Xcode upload steps in your app).

---

## Removing

1. Delete `packages/crash/kit_crash_sentry`.
2. Drop `kit_crash_sentry` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its line in `buildAppContainer` (`apps/app/lib/di/app_container.dart`), and `sentryDsn` from `AppEnv` and `env/example.json`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
