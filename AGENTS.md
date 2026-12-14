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
  `w.wire(name, make, key:, enabled:, mobileOnly:)` skips an adapter (with a warning) whose key is
  empty, that is turned off, or that is mobile-only off a phone.
- Startup: `main.dart` runs `DependencyScope` with `AppContainerFactory`
  (`apps/app/lib/di/app_container_factory.dart`): it builds the container, routes uncaught errors
  to `crash`, and runs every `initialize`/`load` through `optional(...)`: a failing SDK is logged
  and the app still starts. Add a startup step there.
- State: `ChangeNotifier` + `kit_state` (`RequestNotifier`, `PaginatedListNotifier`,
  `NotifierScope`). No riverpod/bloc. DI: `depend`.
- No UI widgets in packages (except `kit_debug_*`): a package gives controllers and services, the
  app builds its own widgets on them. Scopes that only pass data down (`NotifierScope`) are fine.
- UI imports `package:material_ui/material_ui.dart` (not `flutter/material.dart`, deprecated in 3.50).
- Every user-visible string in a widget comes from `AppLocalizations` (`apps/app/lib/l10n/*.arb`,
  then `flutter gen-l10n`); `markup_analyzer` fails the build on a raw string. Package names and
  other identifiers go in a `static const`.
- No personal data to analytics or crash reporting: users are an opaque `userId` (never an email,
  phone or name), event params and user attributes identify no one, no tokens in logs.
- `kit_app_info` and `kit_firebase_init` have no interface: there is one library for each job.

## Naming

- Interface: what it is, no prefix: `Analytics`, `CrashReporter`, `Logger`, `KeyValueStorage`,
  `PushService`. Exception: `AppHttpClient` (`dart:io` has `HttpClient`).
- Provider: `<Provider><Interface>`, the provider being the package suffix or the SDK:
  `DioHttpClient`, `TalkerLogger`, `SentryCrashReporter`, `FirebasePushService`,
  `SharePlusShareService`. Helpers: `Noop<Interface>`, `Mock<Interface>`, `Multi<Interface>`.
- Interfaces are `abstract interface class` returning `Future` (never `FutureOr`, so a forgotten
  `await` is a lint; exceptions: `CrashReporter.record`, which the zone handler calls synchronously,
  and the `HttpInterceptor` hooks, so a sync interceptor stays sync); each method's doc says whether it throws. Providers are `final class`,
  `const` when they can be, and catch only their SDK's own exceptions.
- Docs: Effective Dart, one-line summary on every public member.

## Getting a service in a widget

```dart
final c = context.services;
await c.analytics.logEvent('opened');
```

## Adding a provider (e.g. chopper for HTTP)

1. `packages/http/kit_http_chopper/` with `pubspec.yaml` (`resolution: workspace`, path dep
   `../kit_http`, the SDK) and `lib/kit_http_chopper.dart`: `final class ChopperHttpClient extends
   InterceptedHttpClient` (other concerns: `implements` the interface).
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
make check   # get + format check + analyze (--fatal-infos) + test; all must pass
```

Never commit `env/*.json` (except `example.json`) or any real key.
