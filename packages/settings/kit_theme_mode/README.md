# kit_theme_mode

`ThemeModeController(KeyValueStorage)` — a `ValueNotifier<ThemeMode>`: `load()`, `set(mode)`, persisted.
`ThemeModeTile(controller:, title:, labels:)` — a settings row (system / light / dark).
Give `controller.value` to `MaterialApp.themeMode`.

Native setup: none.

Remove:
1. Delete `packages/settings/kit_theme_mode`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `themeMode` field in `apps/app/lib/di/app_container.dart`, its `load()` in `main.dart`
   and `themeMode:` / the listenable in `App`.
4. Delete `ThemeTile` in `apps/app/lib/demo/settings_tiles.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.

## Connect (for AI agents)

Depend (in `apps/app/pubspec.yaml`; from another package use `../../<concern>/<pkg>`):

```yaml
  kit_theme_mode:
    path: ../../packages/settings/kit_theme_mode
```

Wire (in `buildAppContainer`, `apps/app/lib/di/app_container.dart`):

```dart
themeMode: ThemeModeController(storage),
```

Use:

```dart
// MaterialApp: themeMode: c.themeMode.value (inside a ListenableBuilder on c.themeMode)
ThemeModeTile(controller: c.themeMode, title: 'Theme', labels: {ThemeMode.light: 'Light'})
```

Rules:

- `load()` runs in `initServices`.
