# kit_storage

Key-value storage behind one interface: strings and booleans by key.

---

## Features 🚀

- **Plain or secure:** the same interface for shared preferences and the keychain.
- **No SDK inside:** pure Dart. Providers live in `kit_storage_<provider>`.
- **Mock included:** `MockKeyValueStorage` for tests.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_storage:
    path: ../../packages/storage/kit_storage
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
storage: await SharedPreferencesKeyValueStorage.create(),
secureStorage: const SecureKeyValueStorage(),
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.storage.setString('onboarding.done', 'yes');
final done = await c.storage.getString('onboarding.done');
await c.secureStorage.setString('auth.token', token);  // secrets only here
```

---

## Removing

`kit_review`, `kit_theme_mode` and `kit_locale` use it: remove them first, or give them another storage.

1. Delete `packages/storage/kit_storage` and its provider packages.
2. Drop them from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `storage` / `secureStorage` field in `apps/app/lib/di/app_container.dart` and its demo tile in
   `apps/app/lib/demo/` (plus its line in `demo_screen.dart`).

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
