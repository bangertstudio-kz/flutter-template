# kit_debug_talker — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_debug_talker:
    path: ../../packages/debug/kit_debug_talker  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
if (debugOn && talker != null) TalkerDebugTool(talker),  // in debugTools
```

## Rules

- Needs the `Talker` behind `TalkerAppLogger` (`kit_logger_talker`); with another logger provider there is no Logs row.
