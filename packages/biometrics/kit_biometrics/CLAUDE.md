# kit_biometrics — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_biometrics:
    path: ../../packages/biometrics/kit_biometrics  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
biometrics: LocalAuthBiometrics(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
if (await c.biometrics.isAvailable()) {
  final ok = await c.biometrics.authenticate('Unlock the app', allowDevicePasscode: true);
}
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Every failure reads as `false`: never throws.
- Show the biometric option only when `isAvailable()` is true.
