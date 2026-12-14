# kit_biometrics_local_auth — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_biometrics_local_auth:
    path: ../../packages/biometrics/kit_biometrics_local_auth  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
biometrics: LocalAuthBiometrics(),
```

## Rules

- Android: `MainActivity` must extend `FlutterFragmentActivity` or the prompt never shows.
