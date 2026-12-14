# kit_auth

`SignInProvider` (`id`, `signIn()` → `SignInSuccess(idToken, authorizationCode, email, name)` |
`SignInCancelled` | `SignInFailed`, `signOut()`). Providers: `kit_auth_apple`, `kit_auth_google`.
Sign-in only: sending the id token to your backend, storing your session and adding it to HTTP
requests (an `HttpInterceptor` in `kit_http`) stay in your app.

Native setup: none here (see the providers).

Remove (only with both providers):
1. Delete `packages/auth/`.
2. Drop the three packages from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `signIn` field in `apps/app/lib/di/app_container.dart` and the `GOOGLE_*` keys in
   `AppEnv` / `env/example.json`.
4. Delete `apps/app/lib/demo/sign_in_tile.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_auth:
    path: ../../packages/auth/kit_auth
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
signIn: [const AppleSignIn(), ?wire('GoogleSignInProvider', ...)],  // List<SignInProvider>
```

Use:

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

Rules:

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Returns the provider id token only: session/tokens are the app's job (store them in `secureStorage`).
