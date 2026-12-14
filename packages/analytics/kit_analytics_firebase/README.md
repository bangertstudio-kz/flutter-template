# kit_analytics_firebase

Firebase Analytics for `kit_analytics`.

---

## Features 🚀

- **Drop-in provider:** one line in the `MultiAnalytics` list.
- **Safe without Firebase:** connected only when `kit_firebase_init` succeeded.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_analytics_firebase:
    path: ../../packages/analytics/kit_analytics_firebase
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
if (firebase) FirebaseAnalyticsAdapter(),  // inside MultiAnalytics([...])
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_analytics`](../../analytics/kit_analytics). Nothing outside the container names this package.

---

## Platform setup

none beyond `kit_firebase_init`.

---

## Removing

1. Delete `packages/analytics/kit_analytics_firebase`.
2. Drop `kit_analytics_firebase` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `if (firebase) FirebaseAnalyticsAdapter()` line in `apps/app/lib/di/app_container.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
