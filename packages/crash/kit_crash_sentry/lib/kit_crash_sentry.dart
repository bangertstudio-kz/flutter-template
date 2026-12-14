import 'package:kit_crash/kit_crash.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
// Not exported by sentry_flutter; imported to remove the integration by type,
// which survives `--obfuscate` (a runtimeType name match does not). Re-check
// the path after a sentry_flutter major upgrade.
// ignore: implementation_imports
import 'package:sentry_flutter/src/integrations/flutter_error_integration.dart';

/// [CrashReporter] over Sentry.
final class SentryCrashReporter implements CrashReporter {
  /// Creates the provider for the project [dsn], sampling
  /// [tracesSampleRate] of transactions.
  const SentryCrashReporter({required this.dsn, this.tracesSampleRate = 0.2});

  /// The Sentry project DSN.
  final String dsn;

  /// The share of transactions sent for performance tracing, 0 to 1.
  final double tracesSampleRate;

  /// Starts Sentry without its own `FlutterError.onError` and
  /// `PlatformDispatcher.onError` hooks: the app's hooks already send every
  /// error through `kit_crash`, Sentry included, so Sentry's would report
  /// each one twice.
  @override
  Future<void> initialize() => SentryFlutter.init((options) {
    options
      ..dsn = dsn
      // No IP address, cookies or request headers with the events.
      ..sendDefaultPii = false
      ..tracesSampleRate = tracesSampleRate;
    options.integrations.removeWhere(
      (i) => i is OnErrorIntegration || i is FlutterErrorIntegration,
    );
  });

  /// Records [error], with [params] as the `params` context.
  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) => Sentry.captureException(
    error,
    stackTrace: stack,
    withScope: (scope) {
      if (fatal) scope.level = SentryLevel.fatal;
      if (params != null) scope.setContexts('params', params);
    },
  );

  @override
  Future<void> setUser(CrashUser user) async {
    await Sentry.configureScope(
      (scope) => scope.setUser(SentryUser(id: user.userId)),
    );
  }

  @override
  Future<void> logout() async {
    await Sentry.configureScope((scope) => scope.setUser(null));
  }
}
