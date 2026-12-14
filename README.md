# Flutter template

A pub workspace of small infrastructure packages plus an example app that wires them all.
Every concern is an interface package; every provider (Amplitude, AppMetrica, Sentry, Apphud…)
is its own adapter package. Delete what you don't need: its SDK leaves the build with it.

```
apps/app/                       example app (macOS only; add a platform with
                                `flutter create --platforms=ios,android .` in apps/app)
                               : one container, one demo tile per package
packages/<concern>/<package>/   kit_* packages (see the catalog)
env/example.json                every key the app reads, all empty
```

## Run

```sh
make get                                   # flutter pub get for the whole workspace
cp env/example.json env/dev.json           # fill in the keys you have; env/*.json is git-ignored
cd apps/app && flutter run --dart-define-from-file=../../env/dev.json
make analyze && make test
```

With every key empty the app still starts: each adapter whose key is missing is skipped with a
warning in the log, and Firebase is not initialized. Mobile-only SDKs (AppMetrica, Apphud, Facebook,
Firebase, local_auth) are skipped on desktop and web.

## How it fits together

- `apps/app/lib/di/app_container.dart` — `AppContainer` (a `depend` container) and
  `buildAppContainer(env, isMobile:)`: **the only file that names providers**, one line each.
- `apps/app/lib/env/app_env.dart` — every key, read from `--dart-define-from-file`.
- `apps/app/lib/main.dart` — error zones (`runZonedGuarded`, `FlutterError.onError`,
  `PlatformDispatcher.onError` → crash reporting) and `optional(step, …)` startup steps that log a
  failure and let the app start anyway.
- `apps/app/lib/demo/` — one tile file per package, listed in `demo_screen.dart`.
- State: `ChangeNotifier` + `kit_state` (`RequestNotifier`, `PaginatedListNotifier`, `NotifierScope`).

## Removing a package

1. Delete `packages/<concern>/<package>`.
2. Remove it from the root `pubspec.yaml` `workspace:` list.
3. Remove it from `apps/app/pubspec.yaml`.
4. Remove its line(s) in `apps/app/lib/di/app_container.dart` (and its keys in `AppEnv` and
   `env/example.json`, and any native keys its README lists).
5. Delete `apps/app/lib/demo/<package>_tile.dart` and its line in `demo_screen.dart`.
6. Delete its mentions in `apps/app/test/app_container_test.dart` (import, key in `_allKeys`, type in
   the expectations).

Then `make get && make analyze`. Each package's README lists its exact lines. Interface packages
(`kit_analytics`, `kit_crash`, `kit_push`, `kit_purchases`, `kit_auth`, `kit_llm`) go only together
with their adapters.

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
| [`kit_biometrics`](packages/biometrics/kit_biometrics) | Face ID / Touch ID / fingerprint check over local_auth. | local_auth |
| [`kit_crash`](packages/crash/kit_crash) | Crash reporting interface with Multi, Noop, Logger and Mock implementations. Providers live in kit_crash_* packages. | — |
| [`kit_crash_appmetrica`](packages/crash/kit_crash_appmetrica) | AppMetrica crash reporting adapter for kit_crash. | appmetrica_plugin |
| [`kit_crash_firebase`](packages/crash/kit_crash_firebase) | Firebase Crashlytics adapter for kit_crash. | firebase_crashlytics |
| [`kit_crash_sentry`](packages/crash/kit_crash_sentry) | Sentry crash reporting adapter for kit_crash. | sentry_flutter |
| [`kit_debug_tools`](packages/debug/kit_debug_tools) | In-app log viewer (Talker) behind a debug-only button. | material_ui, talker_flutter |
| [`kit_firebase_init`](packages/firebase/kit_firebase_init) | Firebase.initializeApp from dart-define options; skipped when they are empty. | firebase_core |
| [`kit_geo`](packages/geo/kit_geo) | Location permission and current position over geolocator. | geolocator |
| [`kit_http`](packages/http/kit_http) | HTTP client interface over dio with interceptors, typed failures and a mock. | dio |
| [`kit_llm`](packages/llm/kit_llm) | LLM engine interface that streams a reply to a prompt. | — |
| [`kit_llm_local`](packages/llm/kit_llm_local) | On-device LLM engine for kit_llm over llamadart (llama.cpp), with model download and cache. | llamadart, path_provider |
| [`kit_llm_remote`](packages/llm/kit_llm_remote) | OpenAI-compatible chat completions engine for kit_llm, streamed over SSE. | http |
| [`kit_logger`](packages/logger/kit_logger) | AppLogger interface with Talker, Noop and Mock implementations. | talker |
| [`kit_media_picker`](packages/media/kit_media_picker) | Pick photos from the gallery or camera over image_picker. | image_picker |
| [`kit_navigation`](packages/navigation/kit_navigation) | LocationsScope for feature route interfaces, app links and a not-found screen. | material_ui |
| [`kit_local_notifications`](packages/notifications/kit_local_notifications) | Local notifications - init with time zones, permission, schedule, cancel. | flutter_local_notifications, flutter_timezone, timezone |
| [`kit_purchases`](packages/purchases/kit_purchases) | In-app purchase interface with a Noop implementation. Providers live in kit_purchases_* packages. | — |
| [`kit_purchases_apphud`](packages/purchases/kit_purchases_apphud) | Apphud adapter for kit_purchases. | apphud |
| [`kit_purchases_store`](packages/purchases/kit_purchases_store) | App Store / Google Play adapter for kit_purchases over in_app_purchase. | in_app_purchase |
| [`kit_push`](packages/push/kit_push) | Push notification interface with a Noop implementation. Providers live in kit_push_* packages. | — |
| [`kit_push_fcm`](packages/push/kit_push_fcm) | Firebase Cloud Messaging adapter for kit_push. | firebase_messaging |
| [`kit_review`](packages/review/kit_review) | In-app review with a cooldown between asks. | in_app_review |
| [`kit_locale`](packages/settings/kit_locale) | Persisted app language controller (system by default) and settings row. | material_ui |
| [`kit_theme_mode`](packages/settings/kit_theme_mode) | Persisted light/dark/system theme mode controller and settings row. | material_ui |
| [`kit_share`](packages/share/kit_share) | Share links, text and files via the system sheet, with a clipboard fallback on web. | share_plus |
| [`kit_socket`](packages/socket/kit_socket) | WebSocket interface over web_socket_channel with a mock. | web_socket_channel |
| [`kit_state`](packages/state/kit_state) | ChangeNotifier request/list/keyed notifiers and InheritedWidget scopes. | — |
| [`kit_storage`](packages/storage/kit_storage) | Key-value storage interface with SharedPreferences, secure storage and Mock implementations. | flutter_secure_storage, shared_preferences |
