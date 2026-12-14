import 'package:kit_firebase_init/kit_firebase_init.dart';

/// Keys and settings from `--dart-define-from-file=env/<name>.json`.
///
/// Every field defaults to empty: an adapter whose key is empty is skipped,
/// so the app runs with `env/example.json` as it is.
class AppEnv {
  /// Creates an env from values, for tests; the app uses [AppEnv.fromDefines].
  const AppEnv({
    this.appmetricaKey = '',
    this.amplitudeKey = '',
    this.facebookEnabled = false,
    this.hmsPush = false,
    this.sentryDsn = '',
    this.firebaseAndroid = const FirebaseEnv(),
    this.firebaseIos = const FirebaseEnv(),
    this.apiBaseUrl = 'https://example.com',
    this.socketUrl = '',
    this.apphudKey = '',
    this.productIds = '',
    this.googleIosClientId = '',
    this.googleServerClientId = '',
    this.llmBaseUrl = 'https://api.openai.com/v1',
    this.llmApiKey = '',
    this.llmModel = 'gpt-4o-mini',
    this.llmLocalModelUrl = '',
  });

  /// The values passed at build time.
  const AppEnv.fromDefines()
    : appmetricaKey = const String.fromEnvironment('APPMETRICA_KEY'),
      amplitudeKey = const String.fromEnvironment('AMPLITUDE_KEY'),
      facebookEnabled = const bool.fromEnvironment('FACEBOOK_ENABLED'),
      hmsPush = const bool.fromEnvironment('HMS_PUSH'),
      sentryDsn = const String.fromEnvironment('SENTRY_DSN'),
      firebaseAndroid = const FirebaseEnv(
        apiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      ),
      firebaseIos = const FirebaseEnv(
        apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
      ),
      socketUrl = const String.fromEnvironment('SOCKET_URL'),
      apiBaseUrl = const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://example.com',
      ),
      apphudKey = const String.fromEnvironment('APPHUD_KEY'),
      productIds = const String.fromEnvironment('PRODUCT_IDS'),
      googleIosClientId = const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID'),
      googleServerClientId = const String.fromEnvironment(
        'GOOGLE_SERVER_CLIENT_ID',
      ),
      llmBaseUrl = const String.fromEnvironment(
        'LLM_BASE_URL',
        defaultValue: 'https://api.openai.com/v1',
      ),
      llmApiKey = const String.fromEnvironment('LLM_API_KEY'),
      llmModel = const String.fromEnvironment(
        'LLM_MODEL',
        defaultValue: 'gpt-4o-mini',
      ),
      llmLocalModelUrl = const String.fromEnvironment('LLM_LOCAL_MODEL_URL');

  /// AppMetrica API key (analytics and crashes).
  final String appmetricaKey;

  /// Amplitude API key.
  final String amplitudeKey;

  /// Facebook's App ID is native config; this only turns the adapter on.
  final bool facebookEnabled;

  /// Push through Huawei Push Kit instead of FCM: AppGallery builds for
  /// Huawei phones without Google services.
  final bool hmsPush;

  /// Sentry DSN.
  final String sentryDsn;

  /// Firebase values per platform: the console gives each its own key and id.
  final FirebaseEnv firebaseAndroid;

  /// See [firebaseAndroid].
  final FirebaseEnv firebaseIos;

  /// Base URL of your backend.
  final String apiBaseUrl;

  /// A WebSocket server for the socket demo (`wss://...`); empty hides it.
  final String socketUrl;

  /// With a key purchases go through Apphud; without, straight to the store.
  final String apphudKey;

  /// Store product ids, comma-separated, e.g. `pro_monthly,pro_yearly`.
  final String productIds;

  /// Google Sign-In: the iOS OAuth client, and your backend's web client
  /// (without it Android returns no id token).
  final String googleIosClientId;

  /// See [googleIosClientId].
  final String googleServerClientId;

  /// Remote LLM: any OpenAI-compatible endpoint. A key in a shipped app is
  /// readable by anyone: use a proxy in production.
  final String llmBaseUrl;

  /// The remote LLM's API key; empty turns the remote LLM off.
  final String llmApiKey;

  /// The remote model name (`gpt-4o-mini` by default).
  final String llmModel;

  /// On-device LLM: a GGUF file URL, downloaded on first use.
  final String llmLocalModelUrl;

  /// [productIds] split, trimmed, without empty entries.
  Set<String> get productIdSet => {
    for (final id in productIds.split(','))
      if (id.trim().isNotEmpty) id.trim(),
  };
}
