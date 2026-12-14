# kit_biometrics_local_auth

local_auth as the `Biometrics` of `kit_biometrics`.

---

## Features 🚀

- **iOS, Android, macOS.**
- **False on web.**

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_biometrics_local_auth:
    path: ../../packages/biometrics/kit_biometrics_local_auth
```

Install:

```bash
make get
```

It implements the interface from [`kit_biometrics`](../../biometrics/kit_biometrics), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
biometrics: LocalAuthBiometrics(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_biometrics`](../../biometrics/kit_biometrics). Nothing outside the container names this package.

---

## Platform setup

iOS `NSFaceIDUsageDescription` in `Info.plist`; Android `USE_BIOMETRIC` and `MainActivity` extends `FlutterFragmentActivity`.

---

## Removing

1. Replace (or delete) the `LocalAuthBiometrics` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/biometrics/kit_biometrics_local_auth`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
