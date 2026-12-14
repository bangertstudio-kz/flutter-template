import 'package:app/demo/demo_routes.dart';
import 'package:app/di/optional.dart';
import 'package:app/env/app_env.dart';
import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_analytics_amplitude/kit_analytics_amplitude.dart';
import 'package:kit_analytics_appmetrica/kit_analytics_appmetrica.dart';
import 'package:kit_analytics_facebook/kit_analytics_facebook.dart';
import 'package:kit_analytics_firebase/kit_analytics_firebase.dart';
import 'package:kit_app_info/kit_app_info.dart';
import 'package:kit_auth/kit_auth.dart';
import 'package:kit_auth_apple/kit_auth_apple.dart';
import 'package:kit_auth_google/kit_auth_google.dart';
import 'package:kit_biometrics/kit_biometrics.dart';
import 'package:kit_biometrics_local_auth/kit_biometrics_local_auth.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_crash_appmetrica/kit_crash_appmetrica.dart';
import 'package:kit_crash_firebase/kit_crash_firebase.dart';
import 'package:kit_crash_sentry/kit_crash_sentry.dart';
import 'package:kit_debug_map_route/kit_debug_map_route.dart'
    show MapRouteDebugTool;
import 'package:kit_debug_peek/kit_debug_peek.dart';
import 'package:kit_debug_talker/kit_debug_talker.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:kit_firebase_init/kit_firebase_init.dart';
import 'package:kit_firebase_push_notification/kit_firebase_push_notification.dart';
import 'package:kit_geo/kit_geo.dart';
import 'package:kit_geo_geolocator/kit_geo_geolocator.dart';
import 'package:kit_hms_push_notification/kit_hms_push_notification.dart';
import 'package:kit_http/kit_http.dart';
import 'package:kit_http_dio/kit_http_dio.dart';
import 'package:kit_llm/kit_llm.dart';
import 'package:kit_llm_local/kit_llm_local.dart';
import 'package:kit_llm_remote/kit_llm_remote.dart';
import 'package:kit_locale/kit_locale.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:kit_logger_talker/kit_logger_talker.dart';
import 'package:kit_media_picker/kit_media_picker.dart';
import 'package:kit_media_picker_image_picker/kit_media_picker_image_picker.dart';
import 'package:kit_notifications/kit_notifications.dart';
import 'package:kit_notifications_local/kit_notifications_local.dart';
import 'package:kit_purchases/kit_purchases.dart';
import 'package:kit_purchases_apphud/kit_purchases_apphud.dart';
import 'package:kit_purchases_store/kit_purchases_store.dart';
import 'package:kit_push_notification/kit_push_notification.dart';
import 'package:kit_review/kit_review.dart';
import 'package:kit_review_in_app_review/kit_review_in_app_review.dart';
import 'package:kit_share/kit_share.dart';
import 'package:kit_share_plus/kit_share_plus.dart';
import 'package:kit_socket/kit_socket.dart';
import 'package:kit_socket_channel/kit_socket_channel.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:kit_storage_secure/kit_storage_secure.dart';
import 'package:kit_storage_shared_preferences/kit_storage_shared_preferences.dart';
import 'package:kit_theme_mode/kit_theme_mode.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, Locale;

/// Every service the app uses, built once by [buildAppContainer].
class AppContainer extends DependencyContainer {
  /// Creates the container; only [buildAppContainer] and tests call this.
  AppContainer({
    required this.logger,
    required this.analytics,
    required this.crash,
    required this.storage,
    required this.secureStorage,
    required this.push,
    required this.http,
    required this.socket,
    required this.socketUrl,
    required this.review,
    required this.share,
    required this.biometrics,
    required this.geo,
    required this.mediaPicker,
    required this.notifications,
    required this.purchases,
    required this.productIds,
    required this.signIn,
    required this.llm,
    required this.localLlm,
    required this.themeMode,
    required this.locale,
    this.debugTools = const [],
  });

  /// Where the app and every package log.
  final Logger logger;

  /// Every analytics provider at once (`MultiAnalytics`).
  final Analytics analytics;

  /// Every crash provider at once (`MultiCrashReporter`).
  final CrashReporter crash;

  /// Plain settings storage (SharedPreferences); nothing secret.
  final KeyValueStorage storage;

  /// For tokens and other secrets: Keychain / EncryptedSharedPreferences.
  final KeyValueStorage secureStorage;

  /// Push tokens and taps: FCM, HMS, or a no-op without either.
  final PushService push;

  /// The backend's client (`API_BASE_URL`).
  final AppHttpClient http;

  /// Opens WebSocket connections.
  final SocketService socket;

  /// Where the socket demo connects (`SOCKET_URL`), or null.
  final Uri? socketUrl;

  /// Asks for a store review, at most as often as its rules allow.
  final ReviewService review;

  /// The share sheet (clipboard on web).
  final ShareService share;

  /// Face ID / Touch ID / fingerprint checks.
  final Biometrics biometrics;

  /// The device position.
  final GeoService geo;

  /// Picks photos from the gallery or the camera.
  final MediaPicker mediaPicker;

  /// Shows and schedules notifications on the device.
  final LocalNotifications notifications;

  /// In-app purchases: Apphud, the store directly, or a no-op.
  final PurchasesService purchases;

  /// The store products the app sells (`PRODUCT_IDS`).
  final Set<String> productIds;

  /// The sign-in buttons to show, in order.
  final List<SignInProvider> signIn;

  /// Remote LLM, or null without `LLM_API_KEY`.
  final LlmEngine? llm;

  /// On-device LLM, or null without `LLM_LOCAL_MODEL_URL` (and on web).
  final LlmEngine? localLlm;

  /// The saved light / dark / system choice.
  final ThemeModeController themeMode;

  /// The saved language, or null for the system one.
  final LocaleController locale;

  /// Rows of the debug menu; empty unless the menu is on.
  final List<DebugTool> debugTools;
}

/// `context.services.analytics...` in any widget under the
/// `DependencyProvider<AppContainer>`. Does not rebuild on changes.
extension AppServices on BuildContext {
  /// The app's [AppContainer].
  AppContainer get services =>
      DependencyProvider.of<AppContainer>(this, listen: false);
}

/// Languages the app ships ARB files for (`lib/l10n`).
const supportedLocales = [Locale('ru'), Locale('en')];

/// The one place providers are wired: change a provider here, nowhere else.
///
/// An adapter whose key in [env] is empty, or that is turned off, is skipped
/// with a warning; mobile-only SDKs are skipped off iOS and Android. The
/// debug menu is on in debug builds and the dev flavor unless [debugMenu]
/// says otherwise.
Future<AppContainer> buildAppContainer(
  AppEnv env, {
  required TargetPlatform platform,
  bool web = kIsWeb,
  Logger? logger,
  bool? debugMenu,
}) async {
  final isIos = !web && platform == TargetPlatform.iOS;
  final isAndroid = !web && platform == TargetPlatform.android;
  final debugOn =
      debugMenu ?? (kDebugMode || AppFlavor.current == AppFlavor.dev);

  final talker = Talker(settings: TalkerSettings(useConsoleLogs: kDebugMode));
  final log = logger ?? TalkerLogger(talker);
  // Every HTTP call for the debug menu. Secrets are masked: a call can leave
  // the phone as a cURL or HAR.
  final peek = debugOn
      ? Peek(options: const PeekOptions(redaction: PeekRedactionPolicy()))
      : null;
  final w = _Wiring(log, isMobile: isIos || isAndroid, peek: peek);

  final firebase =
      (isIos || isAndroid) &&
      await _initFirebase(isIos ? env.firebaseIos : env.firebaseAndroid, log);
  final storage = await SharedPreferencesKeyValueStorage.create();
  final llmBase = w.url('LLM_BASE_URL', env.llmBaseUrl);
  final llmModel = w.url('LLM_LOCAL_MODEL_URL', env.llmLocalModelUrl);

  return AppContainer(
    logger: log,
    analytics: MultiAnalytics([
      LoggerAnalytics(log),
      ?w.wire(
        'AppMetricaAnalytics',
        () => AppMetricaAnalytics(apiKey: env.appmetricaKey),
        key: env.appmetricaKey,
        mobileOnly: true,
      ),
      ?w.wire(
        'AmplitudeAnalytics',
        () => AmplitudeAnalytics(apiKey: env.amplitudeKey),
        key: env.amplitudeKey,
      ),
      ?w.wire(
        'FacebookAnalytics',
        FacebookAnalytics.new,
        enabled: env.facebookEnabled,
        mobileOnly: true,
      ),
      if (firebase) const FirebaseAnalytics(),
    ], logger: log),
    crash: MultiCrashReporter([
      LoggerCrashReporter(log),
      ?w.wire(
        'AppMetricaCrashReporter',
        () => AppMetricaCrashReporter(apiKey: env.appmetricaKey),
        key: env.appmetricaKey,
        mobileOnly: true,
      ),
      ?w.wire(
        'SentryCrashReporter',
        () => SentryCrashReporter(dsn: env.sentryDsn),
        key: env.sentryDsn,
      ),
      if (firebase) const FirebaseCrashReporter(),
    ], logger: log),
    storage: storage,
    secureStorage: const SecureKeyValueStorage(),
    push:
        w.wire(
          'HmsPushService',
          HmsPushService.new,
          enabled: env.hmsPush && isAndroid,
        ) ??
        (firebase ? const FirebasePushService() : const NoopPushService()),
    http: w.observed(env.apiBaseUrl, (url) => DioHttpClient(baseUrl: url)),
    socket: const ChannelSocketService(),
    socketUrl: w.url('SOCKET_URL', env.socketUrl),
    review: ReviewService(
      storage: storage,
      store: const InAppReviewStoreReview(),
    ),
    share: web ? const ClipboardShareService() : const SharePlusShareService(),
    biometrics: LocalAuthBiometrics(),
    geo: const GeolocatorGeoService(),
    mediaPicker: ImagePickerMediaPicker(),
    notifications: web
        ? const NoopLocalNotifications()
        : FlutterLocalNotifications(),
    purchases:
        w.wire(
          'ApphudPurchasesService',
          () => ApphudPurchasesService(apiKey: env.apphudKey),
          key: env.apphudKey,
          mobileOnly: true,
        ) ??
        (isIos || isAndroid
            ? StorePurchasesService()
            : const NoopPurchasesService()),
    productIds: env.productIdSet,
    signIn: [
      if (isIos) const AppleSignInProvider(),
      ?w.wire(
        'GoogleSignInProvider',
        () => GoogleSignInProvider(
          clientId: env.googleIosClientId.isEmpty
              ? null
              : env.googleIosClientId,
          serverClientId: env.googleServerClientId,
        ),
        key: env.googleServerClientId,
        mobileOnly: true,
      ),
    ],
    // A client of its own: the backend's interceptors stay off it.
    llm: w.wire(
      'RemoteLlmEngine',
      () => RemoteLlmEngine(
        http: w.observed('$llmBase', (url) => DioHttpClient(baseUrl: url)),
        apiKey: env.llmApiKey,
        model: env.llmModel,
      ),
      key: env.llmApiKey,
      enabled: llmBase != null,
    ),
    localLlm: w.wire(
      'LocalLlmEngine',
      () => LocalLlmEngine(modelUrl: llmModel!),
      key: env.llmLocalModelUrl,
      enabled: !web && llmModel != null,
    ),
    themeMode: ThemeModeController(storage),
    locale: LocaleController(storage, supportedLocales),
    debugTools: [
      if (debugOn && logger == null) TalkerDebugTool(talker),
      if (peek != null) PeekDebugTool(peek),
      if (debugOn) MapRouteDebugTool(DemoRoutes()),
    ],
  );
}

/// Starts Firebase for this platform's [env]; false (and a warning) when the
/// env is incomplete or the start failed.
Future<bool> _initFirebase(FirebaseEnv env, Logger log) async {
  final started =
      await optional('firebase', () => initFirebase(env), logger: log) ?? false;
  if (!started) log.warning('Firebase adapters skipped: Firebase not started');
  return started;
}

/// The small rules [buildAppContainer] applies to every provider.
final class _Wiring {
  _Wiring(this.log, {required this.isMobile, this.peek});

  final Logger log;
  final bool isMobile;
  final Peek? peek;

  /// [make] unless [key] is empty, the provider is not [enabled], or it is
  /// [mobileOnly] off a phone; then null and a warning.
  T? wire<T extends Object>(
    String name,
    T Function() make, {
    String? key,
    bool enabled = true,
    bool mobileOnly = false,
  }) {
    final String reason;
    if (key != null && key.isEmpty) {
      reason = 'empty key';
    } else if (!enabled) {
      reason = 'turned off';
    } else if (mobileOnly && !isMobile) {
      reason = 'mobile-only SDK';
    } else {
      return make();
    }
    log.warning('$name skipped: $reason');
    return null;
  }

  /// [raw] as an absolute URL, or null: a typo in a define must not stop the
  /// app from starting. Empty is null without a warning.
  Uri? url(String name, String raw) {
    if (raw.isEmpty) return null;
    final parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.hasScheme) return parsed;
    log.warning('$name is not a valid URL: "$raw"');
    return null;
  }

  /// The client [make] builds for [baseUrl], with logging and, when the debug
  /// menu is on, Peek last so it sees the final headers.
  AppHttpClient observed(
    String baseUrl,
    AppHttpClient Function(String baseUrl) make,
  ) {
    final client = make(baseUrl)..addInterceptor(LoggingInterceptor(log));
    if (peek case final peek?) {
      client.addInterceptor(PeekHttpInterceptor(peek, baseUrl: baseUrl));
    }
    return client;
  }
}
