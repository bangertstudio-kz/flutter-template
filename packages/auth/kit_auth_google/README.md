# kit_auth_google

Google Sign-In for `kit_auth`.

---

## Features 🚀

- **id token for your backend** (needs the server client id).
- **iOS, Android, macOS.** Web needs Google's own button, so `signIn()` returns `SignInFailed` there.

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_auth_google:
    path: ../../packages/auth/kit_auth_google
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
?w.wire('GoogleSignInProvider', () => GoogleSignInProvider(clientId: env.googleIosClientId.isEmpty ? null : env.googleIosClientId, serverClientId: env.googleServerClientId), key: env.googleServerClientId, mobileOnly: true),
```

### Step 2: Use it through the interface

Call it as `c.<field>` through the interface: see the usage in [`kit_auth`](../../auth/kit_auth). Nothing outside the container names this package.

---

## Platform setup

- iOS: `GOOGLE_IOS_CLIENT_ID`, and its REVERSED_CLIENT_ID as a URL scheme in `ios/Runner/Info.plist`
  (placeholder `com.googleusercontent.apps.TODO-template`).
- Android: an Android OAuth client in Google Cloud with your package name and signing SHA-1.

---

## Removing

1. Delete `packages/auth/kit_auth_google`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `w.wire('GoogleSignInProvider', …)` entry in `apps/app/lib/di/app_container.dart`, the
   `GOOGLE_*` keys and the URL scheme.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
