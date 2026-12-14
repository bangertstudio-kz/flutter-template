# kit_storage_shared_preferences — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_storage_shared_preferences:
    path: ../../packages/storage/kit_storage_shared_preferences  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
storage: await SharedPreferencesKeyValueStorage.create(),
```

## Rules

- Plain, unencrypted: never tokens or passwords.
- Tests: `SharedPreferences.setMockInitialValues({...})` (keys get the `flutter.` prefix), or `MockKeyValueStorage`.
