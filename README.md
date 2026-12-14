# 🧩 Flutter Template

**An AI-native Flutter starter made of small, swappable packages.** Analytics, crash reporting,
logging, HTTP, storage, push (Firebase and Huawei), purchases, sign-in, LLM, a debug menu and more:
everything an app needs on day one, already wired in an example app. Keep what you need, delete the
rest, and its SDK leaves the build with it.

---

## Features 🚀

- **AI-native:** every package ships a `CLAUDE.md` written for AI agents (how to depend, wire, use
  it, and the rules not to break), next to a `README.md` for people. The root [`AGENTS.md`](AGENTS.md)
  explains the whole workspace. Claude Code, Cursor or Codex can add a feature or a new provider
  without guessing.
- **Interface + provider packages:** every concern is a pure-Dart interface (`kit_http`), and every
  library is its own package (`kit_http_dio`, `kit_http_http`). Swapping dio for package:http, or
  Talker for another logger, is **one line**.
- **One place names the SDKs:** `apps/app/lib/di/app_container.dart`. Features only see interfaces.
- **Starts with no keys:** every adapter whose key is empty is skipped with a warning; a failing SDK
  never blocks startup.
- **Fan-out with isolation:** analytics and crash events go to every provider; one failing provider
  never breaks the others.
- **Debug menu:** a floating button over the whole app with the Talker log, every HTTP call (Peek)
  and a map of all screens (map_route). Gone in prod builds.
- **No UI lock-in:** packages give controllers and services, never widgets. Your design stays yours.
- **No cycles, checked:** the dependency graph below is generated from the code (`make graph`).

---

## Table of Contents

- [Architecture](#architecture)
- [AI-native docs](#ai-native-docs)
- [Run](#run)
- [How it fits together](#how-it-fits-together)
- [Debug menu](#debug-menu)
- [Adding a provider](#adding-a-provider)
- [Removing a package](#removing-a-package)
- [Package catalog](#package-catalog)

---

## Architecture

![Dependency graph of the workspace](docs/images/dependency_graph.png)

The app (green) is the only node that touches providers. Each provider package (`kit_http_dio`,
`kit_crash_sentry`...) points only at its interface (`kit_http`, `kit_crash`...), and interfaces
point only at other interfaces (`kit_http` → `kit_logger`). **No cycles:** no two packages
depend on each other (the graph counts 0).

```
apps/app/                       example app: one container, one demo tile per package
                                (macOS only; add a platform with
                                `flutter create --platforms=ios,android .` in apps/app)
packages/<concern>/kit_<concern>              interface: pure Dart, Noop/Mock included
packages/<concern>/kit_<concern>_<provider>   one library each: dio, sentry, talker...
env/example.json                every key the app reads, all empty
AGENTS.md                       rules for AI agents; every package has its own CLAUDE.md
```

Regenerate the interactive graph (drag nodes, open a package, see external libraries):

```sh
make graph   # build/dependency_graph/index.html
```

---

## AI-native docs

| File | For | What is in it |
|---|---|---|
| [`AGENTS.md`](AGENTS.md) | agents, whole repo | architecture rules, how to add a provider or a concern, how to verify |
| `CLAUDE.md` (root) | Claude Code | `@AGENTS.md` |
| `packages/*/*/CLAUDE.md` | agents, one package | **Depend** (pubspec line), **Wire** (container line), **Use** (snippet), **Rules** |
| `packages/*/*/README.md` | people | features, installation, step-by-step usage, platform setup, removing |

Claude Code loads a package's `CLAUDE.md` by itself when it works inside that folder.

---

## Run

```sh
make get                                   # flutter pub get for the whole workspace
cp env/example.json env/dev.json           # fill in the keys you have; env/*.json is git-ignored
cd apps/app && flutter run --dart-define-from-file=../../env/dev.json
make check                                 # format, analyze, test
```

With every key empty the app still starts: each adapter whose key is missing is skipped with a
warning in the log, and Firebase is not initialized. Mobile-only SDKs (AppMetrica, Apphud, Facebook, Google Sign-In,
Firebase, Huawei Push) are skipped on desktop and web.

---

## How it fits together

- `apps/app/lib/di/app_container.dart` — `AppContainer` (a `depend` container),
  `context.services`, and `buildAppContainer(env, platform:)`: **the only file that names
  providers**, one entry each.
- `apps/app/lib/env/app_env.dart` — every key, read from `--dart-define-from-file`.
- `apps/app/lib/di/app_container_factory.dart` — `AppContainerFactory` for depend's
  `DependencyScope`: builds the container, sends uncaught errors to crash reporting, and starts
  every SDK as an `optional(step, …)` that logs a failure and lets the app start anyway.
- `apps/app/lib/main.dart` — `runZonedGuarded` + `DependencyScope` (a startup error is shown on
  screen), the theme, and the debug overlay over every screen.
- `apps/app/lib/demo/` — one tile per concern, listed in `demo_screen.dart`: your own widgets on
  top of the packages' services, every string from `lib/l10n/*.arb`.
- State: `ChangeNotifier` + `kit_state` (`RequestNotifier`, `PaginatedListNotifier`, `NotifierScope`).

---

## Debug menu

In debug builds and the `dev` flavor a bug button floats over every screen (drag it anywhere). It
opens:

| Row | Package | Shows |
|---|---|---|
| Logs | `kit_debug_talker` | everything written through `Logger`: HTTP, analytics, crashes, your lines |
| Network | `kit_debug_peek` | every HTTP call of every `kit_http` client, with bodies, timings, cURL / HAR export, secrets masked |
| Routes | `kit_debug_map_route` | every screen as a list and a graph; open any one with test arguments |

A new row is one class implementing `DebugTool`.

---

## Adding a provider

Say, chopper for HTTP:

1. `packages/http/kit_http_chopper/` with a class extending `InterceptedHttpClient` (one method,
   `transport`), a `README.md` and a `CLAUDE.md`.
2. Add it to the root `pubspec.yaml` `workspace:` and to `apps/app/pubspec.yaml`.
3. Change the `http:` line in `app_container.dart`.

Interceptors, retries, logging, Peek and every repository keep working unchanged.

---

## Removing a package

1. Delete `packages/<concern>/<package>`.
2. Remove it from the root `pubspec.yaml` `workspace:` list.
3. Remove it from `apps/app/pubspec.yaml`.
4. Remove its line(s) in `apps/app/lib/di/app_container.dart` (and its keys in `AppEnv` and
   `env/example.json`, and any native keys its README lists).
5. Delete its demo tile in `apps/app/lib/demo/` and its line in `demo_screen.dart`.
6. Delete its mentions in `apps/app/test/app_container_test.dart`.

Then `make get && make analyze`. Each package's README lists its exact lines. Interface packages
go only together with their providers.

---

## Package catalog

| Package | What | External deps |
|---|---|---|
| [`kit_analytics`](packages/analytics/kit_analytics) | Analytics interface with Multi, Noop and Logger implementations. Providers live in kit_analytics_* packages. | — |
| [`kit_analytics_amplitude`](packages/analytics/kit_analytics_amplitude) | Amplitude analytics adapter for kit_analytics. | amplitude_flutter |
| [`kit_analytics_appmetrica`](packages/analytics/kit_analytics_appmetrica) | AppMetrica analytics adapter for kit_analytics. | appmetrica_plugin |
| [`kit_analytics_facebook`](packages/analytics/kit_analytics_facebook) | Facebook App Events analytics adapter for kit_analytics. | facebook_app_events |
| [`kit_analytics_firebase`](packages/analytics/kit_analytics_firebase) | Firebase Analytics adapter for kit_analytics. | firebase_analytics |
| [`kit_app_info`](packages/app_info/kit_app_info) | App version/build and the build flavor. | package_info_plus |
| [`kit_auth`](packages/auth/kit_auth) | Sign-in provider interface that returns the provider id token; the backend exchange stays in the app. | — |
| [`kit_auth_apple`](packages/auth/kit_auth_apple) | Sign in with Apple provider for kit_auth. | sign_in_with_apple |
| [`kit_auth_google`](packages/auth/kit_auth_google) | Google Sign-In provider for kit_auth. | google_sign_in |
| [`kit_biometrics`](packages/biometrics/kit_biometrics) | Biometrics interface (Face ID, Touch ID, fingerprint). | — |
| [`kit_biometrics_local_auth`](packages/biometrics/kit_biometrics_local_auth) | Biometrics over local_auth. | local_auth |
| [`kit_crash`](packages/crash/kit_crash) | Crash reporting interface with Multi, Noop, Logger and Mock implementations. Providers live in kit_crash_* packages. | — |
| [`kit_crash_appmetrica`](packages/crash/kit_crash_appmetrica) | AppMetrica crash reporting adapter for kit_crash. | appmetrica_plugin |
| [`kit_crash_firebase`](packages/crash/kit_crash_firebase) | Firebase Crashlytics adapter for kit_crash. | firebase_crashlytics |
| [`kit_crash_sentry`](packages/crash/kit_crash_sentry) | Sentry crash reporting adapter for kit_crash. | sentry_flutter |
| [`kit_debug_map_route`](packages/debug/kit_debug_map_route) | Route map (map_route) as a kit_debug_tools tool - every screen as a list and a graph, opened with test arguments. | map_route, material_ui |
| [`kit_debug_peek`](packages/debug/kit_debug_peek) | Network inspector (Peek) for kit_debug_tools, fed by a kit_http interceptor. | material_ui, peek |
| [`kit_debug_talker`](packages/debug/kit_debug_talker) | Talker log screen as a kit_debug_tools tool. | material_ui, talker_flutter |
| [`kit_debug_tools`](packages/debug/kit_debug_tools) | Debug menu - a draggable button over the app opening a screen of debug tools (logs, network...). | material_ui |
| [`kit_firebase_init`](packages/firebase/kit_firebase_init) | Firebase.initializeApp from dart-define options; skipped when they are empty. | firebase_core |
| [`kit_geo`](packages/geo/kit_geo) | Location interface - permission and current position. | — |
| [`kit_geo_geolocator`](packages/geo/kit_geo_geolocator) | GeoService over geolocator. | geolocator |
| [`kit_http`](packages/http/kit_http) | HTTP client interface with interceptors, typed failures and a mock. | — |
| [`kit_http_dio`](packages/http/kit_http_dio) | AppHttpClient over dio. | dio |
| [`kit_http_http`](packages/http/kit_http_http) | AppHttpClient over package http. | http |
| [`kit_llm`](packages/llm/kit_llm) | LLM engine interface that streams a reply to a prompt. | — |
| [`kit_llm_local`](packages/llm/kit_llm_local) | On-device LLM engine for kit_llm over llamadart (llama.cpp), with model download and cache. | llamadart, path_provider |
| [`kit_llm_remote`](packages/llm/kit_llm_remote) | OpenAI-compatible chat completions engine for kit_llm, streamed over SSE through kit_http. | — |
| [`kit_logger`](packages/logger/kit_logger) | Logger interface with Noop and Mock implementations. | — |
| [`kit_logger_talker`](packages/logger/kit_logger_talker) | Logger over Talker. | talker |
| [`kit_media_picker`](packages/media/kit_media_picker) | Photo picker interface (gallery, camera); files are cross_file XFile. | cross_file |
| [`kit_media_picker_image_picker`](packages/media/kit_media_picker_image_picker) | MediaPicker over image_picker. | image_picker |
| [`kit_notifications`](packages/notifications/kit_notifications) | Local notifications interface with a Noop implementation. Providers live in kit_notifications_* packages. | — |
| [`kit_notifications_local`](packages/notifications/kit_notifications_local) | LocalNotifications over flutter_local_notifications, in the device time zone. | flutter_local_notifications, flutter_timezone, timezone |
| [`kit_purchases`](packages/purchases/kit_purchases) | In-app purchase interface with a Noop implementation. Providers live in kit_purchases_* packages. | — |
| [`kit_purchases_apphud`](packages/purchases/kit_purchases_apphud) | Apphud adapter for kit_purchases. | apphud |
| [`kit_purchases_store`](packages/purchases/kit_purchases_store) | App Store / Google Play adapter for kit_purchases over in_app_purchase. | in_app_purchase |
| [`kit_firebase_push_notification`](packages/push_notification/kit_firebase_push_notification) | Firebase Cloud Messaging adapter for kit_push_notification. | firebase_core, firebase_messaging |
| [`kit_hms_push_notification`](packages/push_notification/kit_hms_push_notification) | Huawei Push Kit (HMS) adapter for kit_push_notification - for Huawei phones without Google services. | huawei_push |
| [`kit_push_notification`](packages/push_notification/kit_push_notification) | Push notification interface with a Noop implementation. Providers live in kit_<provider>_push_notification packages. | — |
| [`kit_review`](packages/review/kit_review) | Asks for a store review at most once per cooldown; StoreReview interface. | — |
| [`kit_review_in_app_review`](packages/review/kit_review_in_app_review) | StoreReview over in_app_review. | in_app_review |
| [`kit_locale`](packages/settings/kit_locale) | Persisted app language controller (system by default). | material_ui |
| [`kit_theme_mode`](packages/settings/kit_theme_mode) | Persisted light/dark/system theme mode controller. | material_ui |
| [`kit_share`](packages/share/kit_share) | Share interface (links, text, files) with a clipboard fallback. | — |
| [`kit_share_plus`](packages/share/kit_share_plus) | ShareService over share_plus. | share_plus |
| [`kit_socket`](packages/socket/kit_socket) | WebSocket interface with a mock. | — |
| [`kit_socket_channel`](packages/socket/kit_socket_channel) | SocketService over web_socket_channel. | web_socket_channel |
| [`kit_state`](packages/state/kit_state) | ChangeNotifier request/list/keyed notifiers and InheritedWidget scopes. | — |
| [`kit_storage`](packages/storage/kit_storage) | Key-value storage interface with a Mock implementation. | — |
| [`kit_storage_secure`](packages/storage/kit_storage_secure) | KeyValueStorage over flutter_secure_storage (Keychain, Keystore). | flutter_secure_storage |
| [`kit_storage_shared_preferences`](packages/storage/kit_storage_shared_preferences) | KeyValueStorage over shared_preferences. | shared_preferences |
