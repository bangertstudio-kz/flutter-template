# kit_storage

`KeyValueStorage` (string / bool by key) and `MockKeyValueStorage`.

Pure interface, no SDK. Providers: `kit_storage_shared_preferences`, `kit_storage_secure` — the app picks one in
`apps/app/lib/di/app_container.dart`; swap it there, nothing else changes. Another provider is one
more `kit_storage_<name>` package implementing the interface.

Used by `kit_review`, `kit_theme_mode`, `kit_locale`.

Remove (only together with its providers):
1. Delete `packages/storage/kit_storage` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `storage` / `secureStorage` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_storage:
    path: ../../packages/storage/kit_storage
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
storage: await SharedKeyValueStorage.create(),
secureStorage: SecureKeyValueStorage(),
```

Use:

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.storage.setString('onboarding.done', 'yes');
final done = await c.storage.getString('onboarding.done');
await c.secureStorage.setString('auth.token', token);  // secrets only here
```

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Reads return `FutureOr`: always `await` them.
- Only `String` and `bool`: store numbers as strings, objects as JSON.
- Prefix keys with your feature/package name (`kit_review.last_ask_ms`).
- Secrets (tokens) go to `secureStorage`, never to `storage`.
- Tests: `MockKeyValueStorage()`.
