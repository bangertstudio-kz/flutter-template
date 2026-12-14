# kit_storage_secure

Keychain / Keystore as a `KeyValueStorage` (flutter_secure_storage).

---

## Features 🚀

- **Encrypted:** for tokens and passwords.
- **macOS:** uses the login keychain, no extra entitlement.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_storage_secure:
    path: ../../packages/storage/kit_storage_secure
```

Install:

```bash
make get
```

It implements the interface from [`kit_storage`](../../storage/kit_storage), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
secureStorage: const SecureKeyValueStorage(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_storage`](../../storage/kit_storage). Nothing outside the container names this package.

---

## Platform setup

none; macOS uses the login keychain.

---

## Removing

1. Replace (or delete) the `SecureKeyValueStorage` line in `apps/app/lib/di/app_container.dart`.
2. Delete `packages/storage/kit_storage_secure`; drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
