/// Keys and settings from `--dart-define-from-file=env/<name>.json`.
///
/// Every field defaults to empty: an adapter whose key is empty is skipped,
/// so the app runs with `env/example.json` as it is.
class AppEnv {
  const AppEnv();

  /// The values passed at build time.
  const AppEnv.fromDefines();
}
