# kit_auth_apple

`AppleSignIn()` for `kit_auth`. Wired on iOS only (Android/web need Apple's web flow with a
Services ID, not set up here).

Native setup: in Xcode, Runner → Signing & Capabilities → + Sign in with Apple; enable it for the
App ID in the Apple Developer portal. Your backend verifies the `idToken` against Apple's keys.

Remove:
1. Delete `packages/auth/kit_auth_apple`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `const AppleSignIn()` entry in `apps/app/lib/di/app_container.dart` and the capability.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_auth_apple:
    path: ../../packages/auth/kit_auth_apple
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
if (isMobile && defaultTargetPlatform == TargetPlatform.iOS) const AppleSignIn(),
```

Rules:

- Needs the "Sign in with Apple" capability in Xcode.
