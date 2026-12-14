# kit_share_plus — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_share_plus:
    path: ../../packages/share/kit_share_plus  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
share: kIsWeb ? const ClipboardShareService() : const SharePlusShareService(),
```

## Rules

- Keep `ClipboardShareService` for web.
