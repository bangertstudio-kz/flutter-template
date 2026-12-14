# kit_storage_secure

`SecureKeyValueStorage()` — `KeyValueStorage` over flutter_secure_storage (Keychain / Keystore).

Native setup: none; macOS uses the login keychain.

Swap or remove:
1. Replace (or delete) the `SecureKeyValueStorage` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/storage/kit_storage_secure`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_storage_secure:
    path: ../../packages/storage/kit_storage_secure
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
secureStorage: SecureKeyValueStorage(),
```

Rules:

- Keychain / Keystore. Slower than shared preferences: not for hot paths.
- Tests: `FlutterSecureStorage.setMockInitialValues({...})`.
