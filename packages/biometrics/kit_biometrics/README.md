# kit_biometrics

`Biometrics`: `isAvailable()`, `authenticate(reason, devicePasscode:)` over local_auth; any failure reads as false.

Native setup: iOS `NSFaceIDUsageDescription` in `Info.plist`; Android `USE_BIOMETRIC` in `AndroidManifest.xml` and `MainActivity` extends `FlutterFragmentActivity`.

Remove:
1. Delete `packages/biometrics/kit_biometrics`.
2. Drop `kit_biometrics` from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `biometrics` field in `apps/app/lib/di/app_container.dart`.
4. Delete `apps/app/lib/demo/biometrics_tile.dart` and its line in `demo_screen.dart`.
5. Delete `NSFaceIDUsageDescription` and `USE_BIOMETRIC`; `MainActivity` may go back to `FlutterActivity`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
