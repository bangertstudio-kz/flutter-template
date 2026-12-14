import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:kit_crash/kit_crash.dart';

/// [CrashReporter] over AppMetrica. iOS and Android only.
final class AppMetricaCrashReporter implements CrashReporter {
  /// Creates the provider for the AppMetrica [apiKey].
  const AppMetricaCrashReporter({required this.apiKey});

  /// The AppMetrica API key.
  final String apiKey;

  /// Activates AppMetrica, so this works without `kit_analytics_appmetrica`;
  /// activating it again with the same key is harmless.
  @override
  Future<void> initialize() =>
      AppMetrica.activate(AppMetricaConfig(apiKey, locationTracking: false));

  /// Records [error]; [params] are not sent. Without a [stack] the report
  /// carries an empty one.
  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) {
    final description = AppMetricaErrorDescription.fromObjectAndStackTrace(
      error,
      stack ?? StackTrace.empty,
    );
    return fatal
        ? AppMetrica.reportUnhandledException(description)
        : AppMetrica.reportError(
            message: error.toString(),
            errorDescription: description,
          );
  }

  @override
  Future<void> setUser(CrashUser user) =>
      AppMetrica.setUserProfileID(user.userId);

  @override
  Future<void> logout() => AppMetrica.setUserProfileID(null);
}
