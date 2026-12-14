# kit_biometrics

Face ID, Touch ID and fingerprint behind one interface.

---

## Features 🚀

- **Two calls:** `isAvailable()` and `authenticate(reason)`.
- **Never throws:** any failure reads as `false`.
- **Passcode fallback:** opt in with `allowDevicePasscode: true`.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_biometrics:
    path: ../../packages/biometrics/kit_biometrics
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
biometrics: LocalAuthBiometrics(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
if (await c.biometrics.isAvailable()) {
  final ok = await c.biometrics.authenticate('Unlock the app', allowDevicePasscode: true);
}
```

---

## Removing

1. Delete `packages/biometrics/kit_biometrics` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `biometrics` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
