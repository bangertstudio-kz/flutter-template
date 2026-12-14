# kit_storage_shared_preferences

`SharedKeyValueStorage.create()` — `KeyValueStorage` over shared_preferences (plain, unencrypted).

Native setup: none.

Swap or remove:
1. Replace (or delete) the `SharedKeyValueStorage.create` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/storage/kit_storage_shared_preferences`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_storage_shared_preferences:
    path: ../../packages/storage/kit_storage_shared_preferences
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
storage: await SharedKeyValueStorage.create(),
```

Rules:

- Plain, unencrypted: never tokens or passwords.
- Tests: `SharedPreferences.setMockInitialValues({...})` (keys get the `flutter.` prefix), or `MockKeyValueStorage`.
