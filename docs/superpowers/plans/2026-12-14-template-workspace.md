# Template workspace Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the fresh Flutter app in `~/my_project/template` into a pub workspace of small, deletable infrastructure packages (interface + adapter per provider) plus an example app that wires them all.

**Architecture:** Native pub workspace. `packages/<concern>/<pkg>` folders; interface packages are pure Dart, adapters depend on their interface + one SDK. `apps/app` composes everything in one `depend` container (`app_container.dart`) and shows one demo tile per package.

**Tech Stack:** Flutter 3.50.2, Dart `^3.14.2`, depend ^5.3.0, talker, dio, ChangeNotifier + InheritedWidget scopes.

**Spec:** `docs/superpowers/specs/2026-12-14-template-workspace-design.md`

## Global Constraints

- Dart SDK `^3.14.2` in every pubspec; every member has `resolution: workspace`; inter-package deps use `path:`.
- **Package names are prefixed `kit_`** (plan decision: unprefixed `http`, `logger`, `share`, `storage` clash with real pub packages that adapters pull transitively). Folder name = package name, e.g. `packages/analytics/kit_analytics_amplitude`.
- Interface packages (`kit_analytics`, `kit_crash`, `kit_push_notification`, `kit_purchases`, `kit_auth`, `kit_llm`) are pure Dart (`meta` allowed, no `flutter`), tested with `package:test`.
- Adapters take keys via constructor; nothing hardcoded. Mobile-only SDKs (AppMetrica, Apphud, Facebook, local_auth, llamadart) are not constructed off iOS/Android; the container uses the Noop instead.
- An empty key → the container skips that adapter and logs `logger.warning('<Adapter> skipped: empty key')`.
- No cross-concern imports except: any → `kit_logger`; `kit_state` → `kit_analytics`, `kit_crash`; `kit_theme_mode`/`kit_locale` → `kit_storage`; `kit_http` → `kit_logger`; firebase adapters → `kit_firebase_init`. `kit_auth*` depends only on its SDKs.
- Never boot a simulator or run builds in parallel. Device runs only on an already-running device, after asking the user.
- No real keys or Firebase files committed. The app must launch with `env/example.json` (all values empty).
- Each package has a README (≤20 lines): purpose, native setup, removal steps.

## Review Focus

1. One adapter throwing inside `MultiAnalytics`/`MultiCrash` → the other adapters still receive the call and nothing propagates to the caller. (Test in Task 3 and Task 4.)
2. App launched with all-empty env → no crash at startup; all key-based adapters skipped with a warning. (Test in Task 5: `buildAppContainer` with empty `AppEnv`.)
3. `_optional` startup step throws (e.g. Firebase init fails) → the error is logged to crash + logger, and startup continues. (Test in Task 5.)
4. Running on macOS/web → mobile-only adapters not constructed (no MissingPluginException). (Test in Task 5: `buildAppContainer(..., isMobile: false)` contains no AppMetrica/Facebook/Apphud instances.)
5. Removing a package per the README checklist leaves the workspace analyzable. (Task 16 dry-run: delete `kit_analytics_amplitude` in a scratch copy, run `make analyze`.)

---

### Task 0: Git + workspace skeleton

**Files:**
- Move: `lib/`, `android/ ios/ macos/ web/ windows/`, `.metadata`, `analysis_options.yaml`, `pubspec.yaml` → `apps/app/`
- Delete: `template.iml`, `.idea/`, root `pubspec.lock`, `.dart_tool/`
- Create: root `pubspec.yaml`, root `analysis_options.yaml`, `Makefile`, `.gitignore` (root, extended from the existing one), `env/example.json` (`{}` for now)

**Interfaces:**
- Produces: root `pubspec.yaml` with `name: template_workspace`, `environment: sdk: ^3.14.2`, `workspace: [apps/app]`. Every later task appends its packages there.
- Produces: `Makefile` targets `get`, `analyze`, `test`, `format`. `test` runs `flutter test` in members whose pubspec has `sdk: flutter`, else `dart test`, only where a `test/` folder exists.

- [ ] **Step 1:** `git init`; commit the untouched project as `chore: initial flutter app`.
- [ ] **Step 2:** `git mv` the files listed above; rename app package to `app`, add `resolution: workspace`; drop `material_ui` dependency, switch `main.dart` to `package:flutter/material.dart`.
- [ ] **Step 3:** Write root pubspec, analysis_options (`include: package:flutter_lints/flutter.yaml`), Makefile.
- [ ] **Step 4:** Run `make get && make analyze`. Expected: `No issues found!`
- [ ] **Step 5:** Commit `chore: convert to pub workspace`.

### Task 1: kit_logger

**Files:** `packages/logger/kit_logger/{pubspec.yaml,README.md,lib/kit_logger.dart,lib/src/*.dart,test/talker_app_logger_test.dart}`

**Interfaces:**
- Produces: `abstract interface class AppLogger { void debug(String m, {LogChannel? channel}); void info(...); void warning(...); void error(String m, {Object? error, StackTrace? stackTrace, LogChannel? channel}); }`, `class LogChannel(String key, {required String title})`, `TalkerAppLogger(Talker talker)` with getter `Talker talker`, `NoopAppLogger`, `MockAppLogger` (records `List<(String level, String message)> records`). Port from emot `lib/core/dependencies/logger/`.

- [ ] **Step 1: Failing test** `MockAppLogger records level and message`: `logger.warning('x'); expect(logger.records, [('warning','x')])`. And `TalkerAppLogger.error forwards error object`: `talker.history.last.exception == err`.
- [ ] **Step 2:** Run `cd packages/logger/kit_logger && dart test`. Expected: FAIL (missing classes).
- [ ] **Step 3:** Port the classes (pure Dart, `talker` dep).
- [ ] **Step 4:** Run test. Expected: PASS. Add to root `workspace:`. `make analyze` clean.
- [ ] **Step 5:** Commit `feat(kit_logger): logger interface + talker impl`.

### Task 2: kit_storage

**Files:** `packages/storage/kit_storage/{pubspec.yaml,README.md,lib/kit_storage.dart,lib/src/*.dart,test/mock_storage_test.dart}`

**Interfaces:**
- Produces: `abstract class KeyValueStorage { FutureOr<void> setString(String k, String v); FutureOr<String?> getString(String k); FutureOr<void> remove(String k); FutureOr<bool?> getBool(String k); FutureOr<void> setBool(String k, bool v); }`; `SharedKeyValueStorage(SharedPreferencesAsync prefs)`, `SecureKeyValueStorage(FlutterSecureStorage storage)`, `MockKeyValueStorage` (in-memory map). Port from emot `locale_storage/` (renamed: "LocaleStorage" was a misnomer).

- [ ] **Step 1: Failing test** `MockKeyValueStorage round-trips string and bool, remove clears`.
- [ ] **Step 2–4:** Run (FAIL), port, run (PASS), add to workspace, `make analyze` clean.
- [ ] **Step 5:** Commit.

### Task 3: kit_analytics (interface)

**Files:** `packages/analytics/kit_analytics/{lib/kit_analytics.dart,lib/src/{base_analytics,multi_analytics,noop_analytics,logger_analytics}.dart,test/multi_analytics_test.dart}`

**Interfaces:**
- Consumes: `AppLogger` (Task 1).
- Produces: `class AnalyticsUser({required String userId, String? email, String? phone, String? name, Map<String,String>? attributes})`; `abstract class BaseAnalytics { FutureOr<void> initialize(); FutureOr<void> logEvent(String name, [Map<String,Object?>? params]); FutureOr<void> setUser(AnalyticsUser user); FutureOr<void> logout(); }` (drop emot's 1-min `sendToServer` timer — adapters flush themselves); `MultiAnalytics(List<BaseAnalytics> children, {AppLogger? logger})`; `NoopAnalytics`; `LoggerAnalytics(AppLogger)`.

- [ ] **Step 1: Failing tests:** `MultiAnalytics forwards logEvent to every child`; `MultiAnalytics: child throwing does not stop others or propagate` (child A throws `StateError`, child B still records the event, `await multi.logEvent('e')` completes, logger got one `error` record).
- [ ] **Step 2–4:** FAIL → implement (each child call wrapped in try/catch, run with `Future.wait`) → PASS → workspace + analyze.
- [ ] **Step 5:** Commit.

### Task 4: kit_crash (interface)

Same shape as Task 3, under `packages/crash/kit_crash`.

**Interfaces:**
- Produces: `class CrashUser({required String userId, String? email, String? phone, Map<String,String>? attributes})`; `abstract class BaseCrash { FutureOr<void> initialize(); void record(Object error, StackTrace? stack, [Map<String,Object?>? params]); void setUser(CrashUser u); void logout(); }`; `MultiCrash(List<BaseCrash>, {AppLogger? logger})`; `NoopCrash`; `LoggerCrash(AppLogger)`; `MockCrash` (records `List<Object> errors`).

- [ ] **Step 1: Failing tests:** `MultiCrash forwards record`; `MultiCrash: throwing child isolated`.
- [ ] **Step 2–5:** as Task 3.

### Task 5: App composition (main, env, container, demo screen)

**Files:**
- Create: `apps/app/lib/env/app_env.dart`, `apps/app/lib/di/app_container.dart`, `apps/app/lib/bootstrap.dart`, `apps/app/lib/demo/demo_screen.dart`, `apps/app/lib/demo/{logger,analytics,crash}_tile.dart`, `apps/app/test/{app_container_test,bootstrap_test}.dart`
- Modify: `apps/app/lib/main.dart`, `apps/app/pubspec.yaml`, `env/example.json`

**Interfaces:**
- Consumes: Tasks 1–4.
- Produces: `class AppEnv` with `const factory AppEnv.fromDefines()` reading `String.fromEnvironment` per key (each later adapter task adds its key here and to `env/example.json` as `""`).
- Produces: `class AppContainer extends DependencyContainer` with fields `AppLogger logger; BaseAnalytics analytics; BaseCrash crash; KeyValueStorage storage; KeyValueStorage secureStorage;` (later tasks add one field each).
- Produces: `Future<AppContainer> buildAppContainer(AppEnv env, {required bool isMobile})` — the single wiring file; each adapter is one entry guarded by `if (isMobile && env.key.isNotEmpty)` else warning.
- Produces: `Future<void> optional(String step, FutureOr<void> Function() fn, {required AppLogger logger, BaseCrash? crash})` in `bootstrap.dart` (port alltracker `_optional`).
- Produces: `main()` = `runZonedGuarded` + `FlutterError.onError` + `PlatformDispatcher.instance.onError` → `crash.record` (port attractor `apps/*/lib/main.dart`), `run with --dart-define-from-file=env/dev.json`.
- Produces: `DemoScreen` = `ListView` of `List<Widget> demoTiles` defined at top of `demo_screen.dart`; each tile is a `ListTile` with a button calling its service via `DependencyProvider.of<AppContainer>(context)`.

- [ ] **Step 1: Failing tests:** `buildAppContainer with empty env returns Noop/Logger impls and logs nothing at error level`; `optional() swallows throw, logs error, records crash, returns normally`.
- [ ] **Step 2–4:** FAIL → implement → PASS. `make analyze` clean.
- [ ] **Step 5:** Ask the user whether a device is already running; if yes run `flutter run -d <id> --dart-define-from-file=env/example.json` from `apps/app`, tap the three tiles, confirm talker output. If not, skip and say so.
- [ ] **Step 6:** Commit `feat(app): container, bootstrap, demo screen`.

### Task 6: kit_state

**Files:** `packages/state/kit_state/{lib/kit_state.dart,lib/src/{params,request_notifier,paginated_list_notifier,keyed_notifier,notifier_scope}.dart,test/*}`

**Interfaces:**
- Consumes: `BaseAnalytics`, `BaseCrash`.
- Produces (port emot `lib/core/` versions, renaming crashlytics → crash): `sealed class RequestState<T>` {`RequestInitial`, `RequestLoading(T? data)`, `RequestSuccess(T data)`, `RequestError(String message, [Object? exception])`}; `abstract class RequestNotifier<T, P extends Params?> extends ChangeNotifier { Future<T> fetch(P params); Future<void> request(P params); }`; `sealed class ListState<T>`, `abstract class PaginatedListNotifier<T, P extends Params> { Future<ListData<T>> fetchPage(ListParams<P>); request(P); refresh(); loadMore(); }`; `KeyedNotifier`; `NotifierScope<N extends Listenable>` with `static N of<N>(BuildContext)` / `read<N>`; `MultiScope({required List<Widget Function(Widget)> wrappers, required Widget child})`.

- [ ] **Step 1: Failing tests:** `RequestNotifier: fetch throws → RequestError, previous data kept, crash.record called`; `PaginatedListNotifier.loadMore while loading is ignored (fetchPage called once)`.
- [ ] **Step 2–5:** FAIL → port → PASS → analyze → commit. Add a counter `RequestNotifier` tile to the demo.

### Task 7: Analytics & crash adapters (non-Firebase)

Packages (each: pubspec, README, one class, no tests — thin SDK wrappers):
- `kit_analytics_appmetrica` → `AppMetricaAnalytics(String apiKey)` (emot)
- `kit_analytics_amplitude` → `AmplitudeAnalytics(String apiKey)` (attractor_core)
- `kit_analytics_facebook` → `FacebookAnalytics()` (client-app; App ID comes from native config)
- `kit_crash_appmetrica` → `AppMetricaCrash()` (shares AppMetrica activation; README notes it needs `kit_analytics_appmetrica` initialized first or call `AppMetrica.activate` itself if absent — implement the latter, guarded by `AppMetrica.isActivated`-equivalent)
- `kit_crash_sentry` → `SentryCrash(String dsn)` (client-app)

- [ ] **Step 1:** Port each, add to workspace, `apps/app/pubspec.yaml`, `AppEnv` (`appmetricaKey`, `amplitudeKey`, `facebookEnabled` bool, `sentryDsn`), `env/example.json`, one line each in `buildAppContainer`.
- [ ] **Step 2:** Extend Task 5 test: `empty env → MultiAnalytics children contain no AppMetrica/Amplitude/Facebook`; `isMobile:false with keys set → none constructed`.
- [ ] **Step 3:** Native: Facebook placeholder `FacebookAppID`=`0000000000`, `FacebookClientToken`=`TODO_template` in `ios/Runner/Info.plist` and `android/app/src/main/res/values/strings.xml` + manifest meta-data, commented `TODO(template)`.
- [ ] **Step 4:** `make analyze && make test` clean. Commit.

### Task 8: Firebase family + push

Packages:
- `kit_firebase_init` → `Future<bool> initFirebase(FirebaseEnv env)`; `class FirebaseEnv({apiKey, appId, messagingSenderId, projectId, iosBundleId})`; returns `false` without calling Firebase when any required field is empty. No google-services Gradle plugin, no plist.
- `kit_analytics_firebase` → `FirebaseAnalyticsAdapter()`; `kit_crash_firebase` → `FirebaseCrash()` (attractor_core).
- `kit_push_notification` (pure Dart) → `abstract class PushService { Future<bool> requestPermission(); Future<String?> token(); Stream<PushMessage> get onMessage; }`, `class PushMessage(String? title, String? body, Map<String,Object?> data)`, `NoopPush`.
- `kit_firebase_push_notification` → `FcmPush()` (attractor_core `dependencies/notification/`).

- [ ] **Step 1: Failing test** in `kit_firebase_init`: `initFirebase with empty FirebaseEnv returns false` (flutter_test, no platform channel touched).
- [ ] **Step 2–3:** FAIL → implement → PASS. Container: firebase adapters + FcmPush only if `await optional('firebase', …)` returned true; else Noop. Add `AppEnv` firebase keys. Push tile in demo.
- [ ] **Step 4:** `make analyze && make test`. Commit.

### Task 9: kit_http + kit_socket

- `kit_http` (port attractor_core `dependencies/http/`, drop `profile_retry_interceptor`, drop `peek`): `abstract class AppHttpClient { Future<T> get<T>(String path, {Map<String,Object?>? query}); post/put/patch/delete same shape with `Object? body` }`, `DioHttpClient(Dio dio, {List<Interceptor> interceptors})`, `sealed class HttpFailure` (network, timeout, unauthorized, server(int code), unknown), `MockHttpClient`; talker dio logging via `talker_dio_logger` when a `TalkerAppLogger` is passed.
- `kit_socket`: `abstract class AppSocket { Stream<String> get messages; void send(String); Future<void> close(); }`, `WebSocketChannelSocket(Uri)`, `MockSocket`.

- [ ] **Step 1: Failing tests:** `DioHttpClient maps 401 to HttpFailure.unauthorized` and `connection timeout to HttpFailure.timeout` (via `dio` `HttpClientAdapter` stub); `MockSocket echoes sent messages`.
- [ ] **Step 2–4:** FAIL → port → PASS. Container field `http` with `AppEnv.apiBaseUrl` (default `https://example.com`). Commit.

### Task 10: Single-plugin packages

Each: pubspec, README with native setup, one class, Mock, demo tile, container field. No unit tests (thin plugin wrappers) except where logic noted.
- `kit_share` → `ShareService.shareFile(...)` signature from emot + `shareText(String)`; clipboard fallback from attractor.
- `kit_review` → `ReviewService(KeyValueStorage storage, InAppReview review)`, `Future<void> maybeAsk()` with rule ported from alltracker `features/review/`. **Test:** `maybeAsk does not request before threshold, requests once after` (fake InAppReview).
- `kit_biometrics` → `abstract interface class Biometrics { Future<bool> isAvailable(); Future<bool> authenticate(String reason); }`, `LocalAuthBiometrics` (emot). Info.plist `NSFaceIDUsageDescription` placeholder.
- `kit_geo` → `GeoService { Future<bool> requestPermission(); Future<GeoPoint?> current(); }` over geolocator (client-app `location_builder.dart`). Location usage strings.
- `kit_media_picker` → `MediaPicker { Future<List<XFile>> pickImages({int max}); Future<XFile?> takePhoto(); }` (client-app `app_image_picker`, `app_gallery_picker`). Photo/camera usage strings.

- [ ] **Step 1:** Review test FAIL → implement → PASS.
- [ ] **Step 2:** Port the rest, wire, `make analyze && make test`. Commit per package.

### Task 11: kit_local_notifications

- `LocalNotifications(FlutterLocalNotificationsPlugin plugin)`: `Future<void> init()` (incl. timezone init from alltracker `main.dart`), `Future<bool> requestPermission()`, `Future<void> schedule({required int id, required String title, required String body, required DateTime at})`, `Future<void> cancel(int id)`. Scheduling rules stay in apps.
- [ ] **Step 1: Failing test** `schedule converts local DateTime to TZDateTime in device zone` (inject `tz.Location`).
- [ ] **Step 2–4:** FAIL → port → PASS; demo tile schedules in 10 s; Android manifest receivers + permission. Commit.

### Task 12: Purchases

- `kit_purchases` (pure Dart): `abstract class PurchasesService { Future<List<Product>> products(Set<String> ids); Future<PurchaseResult> buy(String productId); Future<void> restore(); Stream<Set<String>> get activeEntitlements; }`, `Product(id, title, price)`, `sealed PurchaseResult {success, cancelled, failed(String)}`, `NoopPurchases`.
- `kit_purchases_store` → `StorePurchases(InAppPurchase)` (alltracker repository, riverpod removed).
- `kit_purchases_apphud` → `ApphudPurchases(String apiKey)` (client-app `apphud_service.dart`).
- [ ] **Step 1: Failing test** `NoopPurchases.buy returns failed('unavailable')`.
- [ ] **Step 2–4:** FAIL → implement → PASS; port adapters; container chooses Apphud if `apphudKey` set, else Store on mobile, else Noop; `AppEnv.productIds` (comma-separated). Commit.

### Task 13: Auth (sign-in only)

- `kit_auth` (pure Dart): `abstract interface class SignInProvider { String get id; Future<SignInResult> signIn(); Future<void> signOut(); }`, `sealed SignInResult {SignInSuccess(String idToken, {String? email, String? name}), SignInCancelled, SignInFailed(String)}`.
- `kit_auth_apple` → `AppleSignIn()`; `kit_auth_google` → `GoogleSignIn(String? serverClientId)` (client-app `apple_data_source`, `google_data_source`, backend exchange dropped).
- [ ] **Step 1:** Port; demo tile shows returned idToken prefix. Native: Sign in with Apple capability note in README; Google reversed client ID URL scheme placeholder in Info.plist.
- [ ] **Step 2:** `make analyze`. Commit.

### Task 14: LLM

- `kit_llm` (pure Dart): `abstract interface class LlmEngine { Stream<String> generate(String prompt, {String? system}); Future<void> dispose(); }`.
- `kit_llm_remote` → `RemoteLlm({required Uri baseUrl, required String apiKey, required String model})` (OpenAI-style chat completions, SSE streaming; alltracker `remote_ai.dart`).
- `kit_llm_local` → `LocalLlm(ModelCache cache, {required Uri modelUrl})` + `ModelCache` (alltracker `local_engine.dart`, `model_cache.dart`; drop the hardcoded model catalog).
- [ ] **Step 1: Failing test** `RemoteLlm parses SSE chunks into tokens and stops at [DONE]` (mock http client).
- [ ] **Step 2–4:** FAIL → port → PASS; container: remote if key set; local only on mobile/desktop and only when user taps "download model" in demo. Commit.

### Task 15: UI and app-level packages

- `kit_ui` → tokens (`AppColors`, `AppSpacing`, `AppRadius`), `AppTheme.light()/dark()`, breakpoints + `ContentWidth`, widgets: `AppButton`, `AppTextField`, `AppCard`, `AppLoader`, `EmptyState`, `ErrorState` (from attractor_ui minus Manrope/wordmark/pickers).
- `kit_theme_mode` → `ThemeModeController(KeyValueStorage) extends ValueNotifier<ThemeMode>` + `ThemeModeTile`.
- `kit_locale` → `LocaleController(KeyValueStorage, List<Locale> supported) extends ValueNotifier<Locale?>` + `LocaleTile` (attractor `features/language`).
- `kit_navigation` → `LocationsScope<T>` + `AppLink` + `NotFoundScreen` (attractor_core `navigation/`).
- `kit_debug_tools` → `DebugButton`, `DebugScreen(Talker)` (attractor_core).
- `kit_app_info` → `AppInfo.load()` over package_info_plus + `AppFlavor` enum `{dev, prod}` from `--dart-define=FLAVOR`.
- [ ] **Step 1: Failing tests:** `ThemeModeController persists and restores mode`; `LocaleController ignores unsupported saved locale`.
- [ ] **Step 2–4:** FAIL → implement → PASS; app uses kit_ui theme, controllers via `NotifierScope`, debug button in demo AppBar, l10n config in `apps/app/l10n.yaml` (ru template, en). Commit per package.

### Task 16: Docs + removal dry-run

- [ ] **Step 1:** Root `README.md`: package catalog table (package, what, deps, removal notes) and the 5-step removal checklist from the spec.
- [ ] **Step 2:** Dry-run: `cp -R` repo to scratchpad, remove `kit_analytics_amplitude` following only the README, run `make get && make analyze` there. Expected: `No issues found!`. Fix README if a step was missing.
- [ ] **Step 3:** Final `make analyze && make test` in the repo. Ask the user before one `flutter build apk --debug` (sequential, no simulator boot).
- [ ] **Step 4:** Commit `docs: package catalog and removal guide`.
