import 'package:app/bootstrap.dart';
import 'package:app/demo/demo_routes.dart';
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
import 'package:material_ui/material_ui.dart' show Locale;

/// Every service the app uses. One field per kit_ package.
class AppContainer extends DependencyContainer {
  AppContainer({
    required this.logger,
    required this.analytics,
    required this.crash,
    required this.storage,
    required this.secureStorage,
    required this.push,
    required this.http,
    required this.socket,
    required this.review,
    required this.share,
    required this.biometrics,
    required this.geo,
    required this.mediaPicker,
    required this.notifications,
    required this.purchases,
    required this.signIn,
    required this.llm,
    required this.localLlm,
    required this.themeMode,
    required this.locale,
    this.debugTools = const [],
  });

  final Logger logger;
  final Analytics analytics;
  final CrashReporter crash;
  final KeyValueStorage storage;
  final KeyValueStorage secureStorage;
  final PushService push;
  final AppHttpClient http;
  final SocketService socket;
  final ReviewService review;
  final ShareService share;
  final Biometrics biometrics;
  final GeoService geo;
  final MediaPicker mediaPicker;
  final LocalNotifications notifications;
  final PurchasesService purchases;

  /// The sign-in buttons to show, in order.
  final List<SignInProvider> signIn;

  /// Remote LLM, or null without `LLM_API_KEY`.
  final LlmEngine? llm;

  /// On-device LLM, or null without `LLM_LOCAL_MODEL_URL` (and on web).
  final LocalLlmEngine? localLlm;

  final ThemeModeController themeMode;
  final LocaleController locale;

  /// Rows of the debug screen (logs, network, routes); empty in release.
  final List<DebugTool> debugTools;
}

/// Languages the app ships ARB files for (`lib/l10n`).
const supportedLocales = [Locale('ru'), Locale('en')];

/// The one place providers are wired: one line per adapter.
///
/// An adapter whose key in [env] is empty is skipped with a warning; one whose
/// SDK is mobile-only is skipped when [isMobile] is false.
Future<AppContainer> buildAppContainer(
  AppEnv env, {
  required bool isMobile,
  Logger? logger,
  bool? debug,
}) async {
  // Debug tools in debug builds and the dev flavor; never in a prod release.
  final debugOn = debug ?? (kDebugMode || AppFlavor.current == AppFlavor.dev);
  final talker = logger == null
      ? Talker(settings: TalkerSettings(useConsoleLogs: kDebugMode))
      : null;
  final log = logger ?? TalkerLogger(talker!);

  /// [make] when [key] is set (and the SDK runs here), else null + a warning.
  T? wire<T>(
    String name,
    String key,
    T Function() make, {
    bool mobileOnly = false,
  }) {
    if (key.isEmpty) {
      log.warning('$name skipped: empty key');
      return null;
    }
    if (mobileOnly && !isMobile) {
      log.warning('$name skipped: mobile-only SDK');
      return null;
    }
    return make();
  }

  // Firebase: only on phones, and only with a complete env for this platform.
  final firebaseEnv = defaultTargetPlatform == TargetPlatform.iOS
      ? env.firebaseIos
      : env.firebaseAndroid;
  final firebase =
      isMobile &&
      firebaseEnv.isComplete &&
      await optional(
            'firebase',
            () => initFirebase(firebaseEnv),
            logger: log,
          ) ==
          true;
  if (!firebase) {
    log.warning('Firebase adapters skipped: Firebase not initialized');
  }

  /// [raw] as an absolute URL, or null + a warning: a typo in a define must
  /// not stop the app from starting.
  Uri? url(String name, String raw) {
    final parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.hasScheme) return parsed;
    log.warning('$name is not a valid URL: "$raw"');
    return null;
  }

  final analytics = MultiAnalytics([
    LoggerAnalytics(log),
    ?wire(
      'AppMetricaAnalytics',
      env.appmetricaKey,
      () => AppMetricaAnalytics(apiKey: env.appmetricaKey),
      mobileOnly: true,
    ),
    ?wire(
      'AmplitudeAnalytics',
      env.amplitudeKey,
      () => AmplitudeAnalytics(apiKey: env.amplitudeKey),
    ),
    ?wire(
      'FacebookAnalytics',
      env.facebookEnabled ? 'on' : '',
      FacebookAnalytics.new,
      mobileOnly: true,
    ),
    if (firebase) FirebaseAnalytics(),
  ], logger: log);

  final crash = MultiCrashReporter([
    LoggerCrashReporter(log),
    ?wire(
      'AppMetricaCrashReporter',
      env.appmetricaKey,
      () => AppMetricaCrashReporter(apiKey: env.appmetricaKey),
      mobileOnly: true,
    ),
    ?wire(
      'SentryCrashReporter',
      env.sentryDsn,
      () => SentryCrashReporter(dsn: env.sentryDsn),
    ),
    if (firebase) FirebaseCrashReporter(),
  ], logger: log);

  // Every HTTP call, for the "Network" debug tool. Secrets are masked: a
  // call can leave the phone as a cURL or HAR.
  final peek = debugOn
      ? Peek(options: const PeekOptions(redaction: PeekRedactionPolicy()))
      : null;

  /// [client] with logging, and Peek last so it sees the final headers.
  AppHttpClient observed(AppHttpClient client, String baseUrl) {
    client.addInterceptor(LoggingInterceptor(log));
    if (peek != null) {
      client.addInterceptor(PeekHttpInterceptor(peek, baseUrl: baseUrl));
    }
    return client;
  }

  final storage = await SharedPreferencesKeyValueStorage.create();

  return AppContainer(
    logger: log,
    analytics: analytics,
    crash: crash,
    storage: storage,
    secureStorage: SecureKeyValueStorage(),
    push:
        wire<PushService?>(
          'HmsPushService',
          env.hmsPush && defaultTargetPlatform == TargetPlatform.android
              ? 'on'
              : '',
          HmsPushService.new,
          mobileOnly: true,
        ) ??
        (firebase ? FirebasePushService() : const NoopPushService()),
    http: observed(DioHttpClient(baseUrl: env.apiBaseUrl), env.apiBaseUrl),
    socket: const ChannelSocketService(),
    review: ReviewService(storage, store: const InAppReviewStoreReview()),
    share: kIsWeb
        ? const ClipboardShareService()
        : const SharePlusShareService(),
    biometrics: LocalAuthBiometrics(),
    geo: const GeolocatorGeoService(),
    mediaPicker: ImagePickerMediaPicker(),
    notifications: FlutterLocalNotifications(),
    purchases:
        wire(
          'ApphudPurchasesService',
          env.apphudKey,
          () => ApphudPurchasesService(apiKey: env.apphudKey),
          mobileOnly: true,
        ) ??
        (isMobile ? StorePurchasesService() : const NoopPurchasesService()),
    signIn: [
      if (isMobile && defaultTargetPlatform == TargetPlatform.iOS)
        const AppleSignInProvider(),
      ?wire(
        'GoogleSignInProvider',
        env.googleServerClientId,
        () => GoogleSignInProvider(
          clientId: env.googleIosClientId.isEmpty
              ? null
              : env.googleIosClientId,
          serverClientId: env.googleServerClientId,
        ),
        mobileOnly: true,
      ),
    ],
    llm: wire<LlmEngine?>(
      'RemoteLlmEngine',
      env.llmApiKey,
      () => switch (url('LLM_BASE_URL', env.llmBaseUrl)) {
        // A client of its own: the backend's interceptors stay off it.
        final base? => RemoteLlmEngine(
          http: observed(DioHttpClient(baseUrl: '$base'), '$base'),
          apiKey: env.llmApiKey,
          model: env.llmModel,
        ),
        null => null,
      },
    ),
    localLlm: kIsWeb
        ? null
        : wire<LocalLlmEngine?>(
            'LocalLlmEngine',
            env.llmLocalModelUrl,
            () => switch (url('LLM_LOCAL_MODEL_URL', env.llmLocalModelUrl)) {
              final model? => LocalLlmEngine(modelUrl: model),
              null => null,
            },
          ),
    themeMode: ThemeModeController(storage),
    locale: LocaleController(storage, supportedLocales),
    debugTools: [
      if (debugOn && talker != null) TalkerDebugTool(talker),
      if (peek != null) PeekDebugTool(peek),
      if (debugOn) MapRouteDebugTool(DemoRoutes()),
    ],
  );
}
