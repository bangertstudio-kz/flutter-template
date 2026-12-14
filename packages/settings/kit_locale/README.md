# kit_locale

`LocaleController(KeyValueStorage, supported)` — a `ValueNotifier<Locale?>` (null = system):
`load()` (ignores a saved language no longer supported), `set(locale)`.
`LocaleTile(controller:, title:, systemLabel:, names:)` — a settings dropdown.
Give `controller.value` to `MaterialApp.locale`. Strings live in `apps/app/lib/l10n/*.arb`
(`ru.arb` is the template; run `flutter gen-l10n` in `apps/app` after editing).

Native setup: iOS lists the languages in `CFBundleLocalizations` if you want the system Settings picker.

Remove:
1. Delete `packages/settings/kit_locale`.
2. Drop it from the root `pubspec.yaml` `workspace:` and `apps/app/pubspec.yaml`.
3. Remove the `locale` field in `apps/app/lib/di/app_container.dart`, its `load()` in `main.dart`
   and `locale:` / the listenable in `App`.
4. Delete `LanguageTile` in `apps/app/lib/demo/settings_tiles.dart` and its line in `demo_screen.dart`.

Then delete its mentions in `apps/app/test/app_container_test.dart`, and run `make get && make analyze`.
