# kit_logger_talker — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_logger_talker:
    path: ../../packages/logger/kit_logger_talker  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
final talker = Talker(settings: TalkerSettings(useConsoleLogs: kDebugMode));
final log = TalkerAppLogger(talker);  // AppContainer.logger; keep `talker` for kit_debug_tools
```

## Rules

- `Talker`/`TalkerSettings` are re-exported: no direct talker dependency needed.
- Elsewhere use `AppLogger`, not `Talker`.
