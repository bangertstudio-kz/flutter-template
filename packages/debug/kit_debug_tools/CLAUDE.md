# kit_debug_tools — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_debug_tools:
    path: ../../packages/debug/kit_debug_tools  # from apps/app
```

## Use

```dart
AppBar(actions: [if (c.talker != null) DebugButton(talker: c.talker!)])
```

## Rules

- Visible in debug builds only unless `enabled: true`.
- Talker-specific: goes together with `kit_logger_talker`.
