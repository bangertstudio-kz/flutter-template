# kit_crash_firebase

Firebase Crashlytics for `kit_crash`.

---

## Features 🚀

- **Drop-in reporter:** one line in the `MultiCrashReporter` list.
- **Safe without Firebase:** connected only when `kit_firebase_init` succeeded.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_crash_firebase:
    path: ../../packages/crash/kit_crash_firebase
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
if (firebase) const FirebaseCrashReporter(),  // inside MultiCrashReporter([...])
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_crash`](../../crash/kit_crash). Nothing outside the container names this package.

---

## Platform setup

none for reporting; for symbolicated native crashes add the Crashlytics Gradle plugin / Xcode run script in your app.

---

## Removing

1. Delete `packages/crash/kit_crash_firebase`.
2. Drop `kit_crash_firebase` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `if (firebase) const FirebaseCrashReporter()` line in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
