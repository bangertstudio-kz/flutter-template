# kit_locale

In-app language switch, remembered across launches.

---

## Features 🚀

- **System or a fixed language.**
- **A controller only:** a `ValueNotifier<Locale?>`; the picker is yours (see `apps/app/lib/demo/settings_tiles.dart`).

---

## Installation

Add the package to `apps/app/pubspec.yaml` (it is a workspace package, so a path dependency):

```yaml
dependencies:
  kit_locale:
    path: ../../packages/settings/kit_locale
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
locale: LocaleController(storage, supportedLocales),
```

### Step 2: Use it

```dart
// MaterialApp: locale: c.locale.value (null = system)
// your own widget: ValueListenableBuilder(valueListenable: c.locale, ...), c.locale.set(const Locale('en')), c.locale.supportedLocales
```

---

## Platform setup

iOS lists the languages in `CFBundleLocalizations` if you want the system Settings picker.

---

## Removing

1. Delete `packages/settings/kit_locale`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `locale` field in `apps/app/lib/di/app_container.dart`, its `load()` in `main.dart`
   and `locale:` / the listenable in `App`.
4. Delete `LanguageTile` in `apps/app/lib/demo/settings_tiles.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
