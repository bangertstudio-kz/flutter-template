# kit_storage_secure — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_storage_secure:
    path: ../../packages/storage/kit_storage_secure  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
secureStorage: const SecureKeyValueStorage(),
```

## Rules

- Keychain / Keystore. Slower than shared preferences: not for hot paths.
- Tests: `FlutterSecureStorage.setMockInitialValues({...})`.
