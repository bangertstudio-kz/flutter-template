# kit_storage — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_storage:
    path: ../../packages/storage/kit_storage  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
storage: await SharedPreferencesKeyValueStorage.create(),
secureStorage: SecureKeyValueStorage(),
```

## Use

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.storage.setString('onboarding.done', 'yes');
final done = await c.storage.getString('onboarding.done');
await c.secureStorage.setString('auth.token', token);  // secrets only here
```

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Reads return `FutureOr`: always `await` them.
- Only `String` and `bool`: store numbers as strings, objects as JSON.
- Prefix keys with your feature/package name (`kit_review.last_ask_ms`).
- Secrets (tokens) go to `secureStorage`, never to `storage`.
- Tests: `MockKeyValueStorage()`.
