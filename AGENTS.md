# Guide for AI agents

Flutter pub workspace (no Melos): `apps/app` (example app, macOS) plus `packages/<concern>/kit_*`.
Every package has a `CLAUDE.md` for agents (pubspec line, container line, usage snippet, rules)
next to a `README.md` for people. Read the package's `CLAUDE.md` before using or wiring it.

## Architecture rules

- One concern = a pure-Dart **interface package** `kit_<concern>` + one **provider package** per
  library `kit_<concern>_<provider>` (`kit_http` + `kit_http_dio` + `kit_http_http`). Exception, by
  the owner's choice: push is `kit_push_notification` + `kit_firebase_push_notification` +
  `kit_hms_push_notification`.
- Features and other packages depend on interfaces only. Never import a provider SDK (dio, talker,
  shared_preferences, firebase...) outside its provider package.
- Providers are chosen in exactly one place: `buildAppContainer` in
  `apps/app/lib/di/app_container.dart`. Swapping a library = changing that one line.
- Keys come from `--dart-define-from-file=env/<name>.json` via `AppEnv`
  (`apps/app/lib/env/app_env.dart`). Every key in `env/example.json`; real `env/*.json` is git-ignored.
  An adapter whose key is empty is skipped with a warning (`wire(...)`); mobile-only SDKs pass
  `mobileOnly: true`.
- Startup: `main.dart` installs error hooks, builds the container, then `initServices`
  (`apps/app/lib/bootstrap.dart`) runs every `initialize`/`init`/`load` through `optional(...)`:
  a failing SDK is logged and the app still starts.
- State: `ChangeNotifier` + `kit_state` (`RequestNotifier`, `PaginatedListNotifier`,
  `NotifierScope`). No riverpod/bloc. DI: `depend`.
- No UI widgets in packages (except `kit_debug_*`): a package gives controllers and services, the
  app builds its own widgets on them. Scopes that only pass data down (`NotifierScope`,
  `LocationsScope`) are fine.
- UI imports `package:material_ui/material_ui.dart` (not `flutter/material.dart`, deprecated in 3.50).

## Getting a service in a widget

```dart
final c = DependencyProvider.of<AppContainer>(context, listen: false);
await c.analytics.logEvent('opened');
```

## Adding a provider (e.g. chopper for HTTP)

1. `packages/http/kit_http_chopper/` with `pubspec.yaml` (`resolution: workspace`, path dep on
   `kit_http`, the SDK) and `lib/kit_http_chopper.dart` implementing the interface.
2. Add it to the root `pubspec.yaml` `workspace:` list and to `apps/app/pubspec.yaml`.
3. Change the line in `app_container.dart`.
4. A `README.md` (people: Features, Installation, Usage, Platform setup, Removing) and a `CLAUDE.md`
   (agents: Depend, Wire, Use, Rules) like the others; a test with a fake transport.

## Adding a concern

Interface package (pure Dart, `Noop`/`Mock` implementations, `package:test`) + provider package(s)
+ a field in `AppContainer` + a demo tile `apps/app/lib/demo/<x>_tile.dart` listed in
`demo_screen.dart` + a line in `apps/app/test/app_container_test.dart`.

## Removing a package

See "Removing a package" in `README.md`; each package README lists its exact lines.

## Verify

```sh
make get && make analyze && make test   # analyze is --fatal-infos; all must pass
```

Never commit `env/*.json` (except `example.json`) or any real key.
