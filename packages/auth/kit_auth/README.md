# kit_auth

Social sign-in behind one interface. Returns the provider's id token; exchanging it for your session stays in your app.

---

## Features 🚀

- **One list of providers:** a button per provider.
- **Clear results:** success with the token, cancelled, or failed.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_auth:
    path: ../../packages/auth/kit_auth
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
signIn: [const AppleSignInProvider(), ?wire('GoogleSignInProvider', ...)],  // List<SignInProvider>
```

### Step 2: Use it

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
for (final provider in c.signIn) { /* a button per provider.id */ }
switch (await provider.signIn()) {
  case SignInSuccess(:final idToken, :final email):
    await backend.exchange(provider.id, idToken);  // backend exchange stays in the app
  case SignInCancelled(): break;
  case SignInFailed(:final message): showError(message);
}
```

---

## Platform setup

none here (see the providers).

---

## Removing

1. Delete `packages/auth/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `signIn` field in `apps/app/lib/di/app_container.dart` and the `GOOGLE_*` keys in
   `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/sign_in_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
