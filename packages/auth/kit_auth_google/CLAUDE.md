# kit_auth_google — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_auth_google:
    path: ../../packages/auth/kit_auth_google  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
?w.wire('GoogleSignInProvider', () => GoogleSignInProvider(clientId: env.googleIosClientId.isEmpty ? null : env.googleIosClientId, serverClientId: env.googleServerClientId), key: env.googleServerClientId, mobileOnly: true),
```

## Rules

- Keys: `GOOGLE_SERVER_CLIENT_ID` (required: Android gives no idToken without it), `GOOGLE_IOS_CLIENT_ID`.
- iOS: replace the `com.googleusercontent.apps.TODO-template` URL scheme in Info.plist or the first sign-in crashes.
