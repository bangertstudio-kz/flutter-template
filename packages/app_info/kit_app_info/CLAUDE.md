# kit_app_info — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_app_info:
    path: ../../packages/app_info/kit_app_info  # from apps/app
```

## Use

```dart
final info = await AppInfo.load();
Text(info.label);           // 1.2.0 (42) dev
if (AppFlavor.current == AppFlavor.dev) ...
```

## Rules

- Flavor comes from `--dart-define=FLAVOR=dev|prod`; missing or misspelled means prod in release builds, dev otherwise.
