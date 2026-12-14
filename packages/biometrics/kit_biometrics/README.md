# kit_biometrics

`Biometrics`: `isAvailable()`, `authenticate(reason, devicePasscode:)`.

Pure interface, no SDK. Providers: `kit_biometrics_local_auth` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_biometrics_<name>` package implementing the interface.

Remove (only together with its providers):
1. Delete `packages/biometrics/kit_biometrics` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `biometrics` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_biometrics:
    path: ../../packages/biometrics/kit_biometrics
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
biometrics: LocalAuthBiometrics(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
if (await c.biometrics.isAvailable()) {
  final ok = await c.biometrics.authenticate('Unlock your notes', devicePasscode: true);
}
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Every failure reads as `false`: never throws.
- Show the biometric option only when `isAvailable()` is true.
