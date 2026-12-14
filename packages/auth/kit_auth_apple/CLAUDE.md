# kit_auth_apple — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_auth_apple:
    path: ../../packages/auth/kit_auth_apple  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (isMobile && defaultTargetPlatform == TargetPlatform.iOS) const AppleSignInProvider(),
```

## Rules

- Needs the "Sign in with Apple" capability in Xcode.
