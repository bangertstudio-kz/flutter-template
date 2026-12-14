# kit_biometrics_local_auth

`LocalAuthBiometrics()` — `Biometrics` over local_auth (any failure reads as false; false on web).

Native setup: iOS `NSFaceIDUsageDescription` in `Info.plist`; Android `USE_BIOMETRIC` and `MainActivity` extends `FlutterFragmentActivity`.

Swap or remove:
1. Replace (or delete) the `LocalAuthBiometrics` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/biometrics/kit_biometrics_local_auth`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_biometrics_local_auth:
    path: ../../packages/biometrics/kit_biometrics_local_auth
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
biometrics: LocalAuthBiometrics(),
```

Rules:

- Android: `MainActivity` must extend `FlutterFragmentActivity` or the prompt never shows.
