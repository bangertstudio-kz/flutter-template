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
secureStorage: const SecureKeyValueStorage(),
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
- Every method returns a `Future`: always `await` it.
- One key, one type: read a key with the getter it was written with (`getBool` on a string key throws in shared_preferences and the mock).
- Only `String` and `bool`: store numbers as strings, objects as JSON.
- Prefix keys with your feature/package name (`kit_review.last_ask_ms`).
- Secrets (tokens) go to `secureStorage`, never to `storage`.
- Tests: `MockKeyValueStorage()`.
