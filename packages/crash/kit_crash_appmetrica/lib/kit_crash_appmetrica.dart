import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:kit_crash/kit_crash.dart';

/// [CrashReporter] over AppMetrica. iOS and Android only.
///
/// Activates AppMetrica itself, so it works without kit_analytics_appmetrica;
/// a second activation with the same key is harmless.
class AppMetricaCrashReporter extends CrashReporter {
  AppMetricaCrashReporter({required this.apiKey});

  final String apiKey;

  @override
  Future<void> initialize() =>
      AppMetrica.activate(AppMetricaConfig(apiKey, locationTracking: false));

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => AppMetrica.reportError(
    message: error.toString(),
    errorDescription: AppMetricaErrorDescription.fromObjectAndStackTrace(
      error,
      stack ?? StackTrace.current,
    ),
  );

  @override
  Future<void> setUser(CrashUser user) =>
      AppMetrica.setUserProfileID(user.userId);

  @override
  Future<void> logout() => AppMetrica.setUserProfileID(null);
}
