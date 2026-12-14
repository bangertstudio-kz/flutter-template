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
  });

  /// The values passed at build time.
  const AppEnv.fromDefines()
    : appmetricaKey = const String.fromEnvironment('APPMETRICA_KEY'),
      amplitudeKey = const String.fromEnvironment('AMPLITUDE_KEY'),
      facebookEnabled = const bool.fromEnvironment('FACEBOOK_ENABLED'),
      sentryDsn = const String.fromEnvironment('SENTRY_DSN');

  final String appmetricaKey;
  final String amplitudeKey;

  /// Facebook's App ID is native config; this only turns the adapter on.
  final bool facebookEnabled;
  final String sentryDsn;
}
