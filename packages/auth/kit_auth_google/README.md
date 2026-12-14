# kit_auth_google

`GoogleSignInProvider(clientId:, serverClientId:)` for `kit_auth`. Wired when
`GOOGLE_SERVER_CLIENT_ID` (your backend's Web client id) is set; without it Android returns no idToken.

Native setup:
- iOS: `GOOGLE_IOS_CLIENT_ID`, and its REVERSED_CLIENT_ID as a URL scheme in `ios/Runner/Info.plist`
  (placeholder `com.googleusercontent.apps.TODO-template`).
- Android: an Android OAuth client in Google Cloud with your package name and signing SHA-1.

Remove:
1. Delete `packages/auth/kit_auth_google`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove its `wire('GoogleSignInProvider', …)` entry in `apps/app/lib/di/app_container.dart`, the
   `GOOGLE_*` keys and the URL scheme.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_auth_google:
    path: ../../packages/auth/kit_auth_google
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
?wire('GoogleSignInProvider', env.googleServerClientId, () => GoogleSignInProvider(clientId: env.googleIosClientId, serverClientId: env.googleServerClientId), mobileOnly: true),
```

Rules:

- Keys: `GOOGLE_SERVER_CLIENT_ID` (required: Android gives no idToken without it), `GOOGLE_IOS_CLIENT_ID`.
- iOS: replace the `com.googleusercontent.apps.TODO-template` URL scheme in Info.plist or the first sign-in crashes.
