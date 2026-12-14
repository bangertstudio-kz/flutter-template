# kit_theme_mode

System / light / dark theme, remembered across launches.

---

## Features 🚀

- **A controller only:** a `ValueNotifier<ThemeMode>`; the settings row is yours (see `apps/app/lib/demo/settings_tiles.dart`).

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_theme_mode:
    path: ../../packages/settings/kit_theme_mode
```

Install:

```bash
make get
```

---

## Usage

### Step 1: Connect it in the container

In `buildAppContainer` (`apps/app/lib/di/app_container.dart`):

```dart
themeMode: ThemeModeController(storage),
```

### Step 2: Use it

```dart
// MaterialApp: themeMode: c.themeMode.value (inside a ListenableBuilder on c.themeMode)
// your own widget: ValueListenableBuilder(valueListenable: c.themeMode, ...), c.themeMode.set(ThemeMode.dark)
```

---

## Removing

1. Delete `packages/settings/kit_theme_mode`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `themeMode` field in `apps/app/lib/di/app_container.dart`, its `load()` in `main.dart`
   and `themeMode:` / the listenable in `App`.
4. Delete `ThemeTile` in `apps/app/lib/demo/settings_tiles.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
