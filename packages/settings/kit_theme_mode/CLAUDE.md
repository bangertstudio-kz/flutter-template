# kit_theme_mode — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_theme_mode:
    path: ../../packages/settings/kit_theme_mode  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
themeMode: ThemeModeController(storage),
```

## Use

```dart
// MaterialApp: themeMode: c.themeMode.value (inside a ListenableBuilder on c.themeMode)
ThemeModeTile(controller: c.themeMode, title: 'Theme', labels: {ThemeMode.light: 'Light'})
```

## Rules

- `load()` runs in `initServices`.
