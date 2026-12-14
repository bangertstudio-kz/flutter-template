import 'package:kit_firebase_init/kit_firebase_init.dart';

/// Keys and settings from `--dart-define-from-file=env/<name>.json`.
///
/// Every field defaults to empty: an adapter whose key is empty is skipped,
/// so the app runs with `env/example.json` as it is.
class AppEnv {
  const AppEnv({
    this.appmetricaKey = '',
    this.amplitudeKey = '',
    this.facebookEnabled = false,
    this.sentryDsn = '',
    this.firebaseAndroid = const FirebaseEnv(),
    this.firebaseIos = const FirebaseEnv(),
    this.apiBaseUrl = 'https://example.com',
  });

  /// The values passed at build time.
  const AppEnv.fromDefines()
    : appmetricaKey = const String.fromEnvironment('APPMETRICA_KEY'),
      amplitudeKey = const String.fromEnvironment('AMPLITUDE_KEY'),
      facebookEnabled = const bool.fromEnvironment('FACEBOOK_ENABLED'),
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
      apiBaseUrl = const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://example.com',
      );

  final String appmetricaKey;
  final String amplitudeKey;

  /// Facebook's App ID is native config; this only turns the adapter on.
  final bool facebookEnabled;
  final String sentryDsn;

  /// Firebase values per platform: the console gives each its own key and id.
  final FirebaseEnv firebaseAndroid;
  final FirebaseEnv firebaseIos;

  /// Base URL of your backend.
  final String apiBaseUrl;
}
