import 'package:kit_crash/kit_crash.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// [CrashReporter] over Sentry.
class SentryCrashReporter extends CrashReporter {
  SentryCrashReporter({required this.dsn, this.tracesSampleRate = 0.2});

  final String dsn;
  final double tracesSampleRate;

  @override
  Future<void> initialize() => SentryFlutter.init((options) {
    options
      ..dsn = dsn
      ..tracesSampleRate = tracesSampleRate;
    // The app's own FlutterError.onError / PlatformDispatcher.onError already
    // send every error through kit_crash, Sentry included: Sentry's hooks
    // would report each one a second time.
    // ponytail: FlutterErrorIntegration is not exported, so matched by name;
    // re-check after a sentry_flutter major upgrade.
    options.integrations.removeWhere(
      (i) =>
          i is OnErrorIntegration ||
          i.runtimeType.toString() == 'FlutterErrorIntegration',
    );
  });

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) async {
    await Sentry.captureException(
      error,
      stackTrace: stack,
      withScope: params == null
          ? null
          : (scope) => scope.setContexts('params', params),
    );
  }

  @override
  Future<void> setUser(CrashUser user) async {
    await Sentry.configureScope(
      (scope) => scope.setUser(SentryUser(id: user.userId, email: user.email)),
    );
  }

  @override
  Future<void> logout() async {
    await Sentry.configureScope((scope) => scope.setUser(null));
  }
}
