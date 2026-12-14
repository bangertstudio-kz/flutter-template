# kit_locale — notes for AI agents

Workspace rules: `/AGENTS.md`. Human docs: `README.md` here.

## Depend

```yaml
  kit_locale:
    path: ../../packages/settings/kit_locale  # from apps/app
```

## Wire (only in `apps/app/lib/di/app_container.dart`)

```dart
locale: LocaleController(storage, supportedLocales),
```

## Use

```dart
// MaterialApp: locale: c.locale.value (null = system)
// your own widget: ValueListenableBuilder(valueListenable: c.locale, ...), c.locale.set(const Locale('en')), c.locale.supportedLocales
```

## Rules

- Add a language: `apps/app/lib/l10n/<code>.arb`, add it to `supportedLocales`, run `flutter gen-l10n` in `apps/app`.
