# kit_auth — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_auth:
    path: ../../packages/auth/kit_auth  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
signIn: [const AppleSignInProvider(), ?wire('GoogleSignInProvider', ...)],  // List<SignInProvider>
```

## Use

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

## Rules

- Depend on this interface everywhere (features, other packages); only `app_container.dart` names a provider.
- Returns the provider id token only: session/tokens are the app's job (store them in `secureStorage`).
