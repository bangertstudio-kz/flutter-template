# Template workspace: design

> **Update 2026-12-14 (during implementation):** packages are named `kit_<name>` (plain `http`, `logger`, `share` clash with pub.dev packages). `ui_kit` was dropped at the user's request; the app uses `ThemeData(colorSchemeSeed:)`.

## Intent

A Flutter starter template that brings together the best infrastructure from four work projects (attractor, emot, alltracker, client-app). New apps start from it. Each concern, and each provider inside a concern, is a separate package. Someone who does not need, say, Amplitude deletes that package's folder and one wiring line, and the Amplitude native SDK leaves the build.

The architecture follows attractor: a native pub workspace, `depend` containers, InheritedWidget scopes over `ChangeNotifier`. It is cut finer than attractor, where `attractor_core` is one large package that cannot be taken apart.

## Goals
- One interface package per concern, plus one adapter package per provider (analytics → analytics_amplitude, analytics_appmetrica, analytics_firebase, analytics_facebook, …).
- A working example app that wires every package, so you get a template that runs before anything is deleted.
- Removing a package touches at most 5 places, written down in the README.
- `flutter analyze` is clean across the workspace, and each interface package has one small test.

## Non-goals
- Business features: onboarding/paywall screens, chats, feeds, todo, emotions, MCP server.
- Route tables. Only the pattern ships: the `LocationsScope` + `AppLink` pattern and a not-found screen.
- Riverpod or bloc. Code from alltracker (riverpod) and client-app (bloc) is ported to the ChangeNotifier style.
- Real API keys and real Firebase project files.

## Anti-goals (failure even if it works)
- One adapter pulls another provider's native SDK into the build, so deleting the adapter does not remove the SDK.
- Removing a package needs edits spread across many files.
- Interface packages depend on Flutter plugins.

## Constraints
- Flutter 3.50.2, Dart SDK `^3.14.2` everywhere (the current template's value).
- Native pub workspace (`workspace:` in the root pubspec, `resolution: workspace` in members), not melos. Inter-package deps use `path:`. There is one lockfile.
- Global user rule: never boot simulators or create devices, and never run parallel builds. Verification on a device runs only on an already-running device, sequentially, after asking.
- Not a git repo yet. Run `git init` as the first step.
- Verification on a device is allowed only on an already-running device, after asking.

## Approaches
- **A. Interface + adapters (chosen).** `analytics` holds `BaseAnalytics`, `MultiAnalytics`, `NoopAnalytics` and `LoggerAnalytics`. Each provider is its own package depending on `analytics` + its SDK. Removing a provider removes its SDK. The cost is many packages (~35).
- B. One package per concern, all providers inside. Fewer packages, but every SDK is always linked and removing a provider means editing code. Rejected: it works against the goal.
- C. One core package (attractor style). Rejected: that is exactly the problem being solved.

## Layout

```
template/
  pubspec.yaml            # workspace root: lists every member
  Makefile                # get / analyze / test / format over all members
  README.md               # package catalog + "how to remove a package"
  apps/app/               # the example app (current root app moves here, with its platform folders)
  packages/
    analytics/   analytics, analytics_amplitude, analytics_appmetrica, analytics_firebase, analytics_facebook
    crash/       crash, crash_sentry, crash_firebase, crash_appmetrica
    logger/      logger            (talker; Noop/Mock inside)
    storage/     storage           (key-value interface + shared_prefs + secure_storage impls)
    http/        http              (dio client, interceptors, typed failures, mock, talker dio logs)
    socket/      socket            (web_socket_channel)
    push/        push, push_fcm
    notifications/ local_notifications (flutter_local_notifications + timezone: init, permission, schedule)
    purchases/   purchases, purchases_store (in_app_purchase), purchases_apphud
    auth/        auth, auth_apple, auth_google   (provider sign-in only: returns the provider id token; backend exchange and token storage stay in the app)
    firebase/    firebase_init     (shared Firebase.initializeApp from dart-define options; used only by the firebase adapters)
    review/      review            (in_app_review + "when to ask" rule)
    share/       share             (share_plus + clipboard fallback)
    biometrics/  biometrics        (local_auth)
    geo/         geo               (geolocator)
    media/       media_picker      (image_picker, photo_manager, cached images)
    llm/         llm, llm_local (llamadart), llm_remote (OpenAI-style http)
    state/       state             (RequestNotifier, PaginatedListNotifier, KeyedNotifier, NotifierScope, MultiScope, Params)
    ui/          ui_kit            (tokens, light/dark theme, base widgets, breakpoints/content width)
    settings/    theme_mode, locale (persisted controller + settings row each)
    navigation/  navigation        (LocationsScope + AppLink pattern, not-found screen)
    debug/       debug_tools       (talker_flutter log screen, debug button)
    app_info/    app_info          (package_info_plus, env/flavor shape)
```

Concerns with a single provider (logger, storage, http, …) are one package holding the interface plus implementation. Adapters are split out only where there really are several providers. A second provider can be split out later.

## Package rules
- Interface package: pure Dart where possible, with an abstract class plus `Noop`, `Mock` and (for analytics/crash) `Multi` implementations.
- Adapter: `implements` the interface, takes keys/config through its constructor (nothing hardcoded; the AppMetrica key hardcoded in alltracker becomes a parameter), and depends only on its interface + its SDK.
- Packages never import adapters of another concern. Allowed cross-concern deps: anything → `logger`; `state` → `analytics`, `crash` (as emot does); `theme_mode`/`locale` → `storage`; `http` → `logger`; firebase adapters → `firebase_init`. `auth` depends on nothing but its SDKs.
- Each package has a 10–20 line README: what it is, its native setup (Info.plist / AndroidManifest keys), and how to remove it.

## App composition (apps/app)
- `lib/main.dart`: `runZonedGuarded` + `FlutterError.onError` + `PlatformDispatcher.onError` (from attractor), and alltracker's `_optional(step, fn)` so that a failed optional init step is logged and the app still starts.
- `lib/di/app_container.dart`: a `depend` container. **Every adapter is wired in this one file**, one line per provider (e.g. `MultiAnalytics([AmplitudeAnalytics(env.amplitudeKey), AppMetricaAnalytics(env.appmetricaKey), …])`).
- Keys come from `--dart-define-from-file=env/dev.json`. `env/example.json` with empty values is committed. An adapter with an empty key is skipped and logs a warning.
- The example screen shows each wired service with a button that calls it (send event, schedule notification, pick photo, …), so you can check everything on a device.
- **The app must launch on a device with no real keys.** Firebase: no google-services Gradle plugin and no plist; `firebase_init` builds `FirebaseOptions` from dart-defines and skips init (adapters fall back to Noop) when they are empty, so deleting the three firebase adapters plus `firebase_init` removes the SDK. Facebook: a placeholder App ID / client token in Info.plist and AndroidManifest so the native SDK does not crash.
- Platforms: only macos is kept (user decision 2026-12-14; android, ios, web and windows removed — `flutter create --platforms=<p> .` in apps/app brings one back, then redo the native setup each package README lists). Adapters whose SDK is mobile-only (AppMetrica, Apphud, Facebook, local_auth, llamadart) become Noop on other platforms.
- Demo screen: one tile file per package in `apps/app/lib/demo/<pkg>_tile.dart`, listed in `demo_screen.dart`.
- Native config placeholders (Facebook App ID, Google sign-in URL scheme, location / Face ID / photo usage strings) live in the app's Info.plist and AndroidManifest, marked `TODO(template)`.

## Removing a package (README checklist)
1. Delete `packages/<concern>/<pkg>`.
2. Remove it from the root `pubspec.yaml` `workspace:` list.
3. Remove it from `apps/app/pubspec.yaml`.
4. Remove its line in `apps/app/lib/di/app_container.dart` (plus its native keys, which its README lists).
5. Delete `apps/app/lib/demo/<pkg>_tile.dart` and its line in `demo_screen.dart`.

No removal script (my call: the steps are short, and a script that edits Dart is fragile). It can be added later.

## Sources (where code is ported from)
| Package | From |
|---|---|
| logger, storage, share, analytics, analytics_appmetrica, crash, crash_appmetrica | emot `lib/core/dependencies/` |
| analytics_amplitude, analytics_firebase, crash_firebase, http, socket, push_fcm, state (bases), navigation, debug_tools, app_info, main.dart error zones | attractor `packages/attractor_core` (`state` uses emot's lower-coupled copy of the notifiers) |
| theme_mode, locale | attractor `packages/features/theme`, `language` |
| ui_kit | attractor_ui tokens/theme/basic widgets, without branding (Manrope, wordmark) and without pickers |
| analytics_facebook, crash_sentry, purchases_apphud, auth_apple, auth_google, media_picker, geo | client-app `lib/core/dependencies`, `src/paywall/data/apphud`, `src/auth/data`, `core/ui/app_*_picker` |
| purchases_store, review, local_notifications, llm_local, llm_remote | alltracker (riverpod parts rewritten as plain classes / ChangeNotifier) |
| biometrics | emot `features/lock/data/biometrics.dart` |

## Verification
- `make analyze` (all members) is clean, and `make test` passes.
- `flutter build` for one platform runs once, sequentially, only after asking the user. No simulator boot.

## Left to the builder
- Exact class and file names inside packages, and how much of each source to keep. Port the minimum that works, and drop app-specific bits (e.g. attractor's `profile_retry_interceptor`).
- Which base widgets go into ui_kit (aim: buttons, text field, cards, loaders, empty/error states).
- Makefile targets beyond get/analyze/test/format.
- Order of the work. Suggested: workspace skeleton + app → logger/storage/state → analytics/crash → the rest.
