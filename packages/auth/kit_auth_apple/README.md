# kit_auth_apple

Sign in with Apple for `kit_auth`.

---

## Features 🚀

- **id token and authorization code**, plus name and email on first sign-in.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_auth_apple:
    path: ../../packages/auth/kit_auth_apple
```

Install:

```bash
make get
```

It implements the interface from [`kit_auth`](../../auth/kit_auth), so add that one too if the app does not have it yet.

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
if (isMobile && defaultTargetPlatform == TargetPlatform.iOS) const AppleSignInProvider(),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_auth`](../../auth/kit_auth). Nothing outside the container names this package.

---

## Platform setup

in Xcode, Runner → Signing & Capabilities → + Sign in with Apple; enable it for the
App ID in the Apple Developer portal. Your backend verifies the `idToken` against Apple's keys.

---

## Removing

1. Delete `packages/auth/kit_auth_apple`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `const AppleSignInProvider()` entry in `apps/app/lib/di/app_container.dart` and the capability.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
