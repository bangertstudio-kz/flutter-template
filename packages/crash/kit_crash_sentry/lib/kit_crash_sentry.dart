import 'package:kit_crash/kit_crash.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// [BaseCrash] over Sentry.
class SentryCrash extends BaseCrash {
  SentryCrash({required this.dsn, this.tracesSampleRate = 0.2});

  final String dsn;
  final double tracesSampleRate;

  @override
  Future<void> initialize() => SentryFlutter.init(
    (options) => options
      ..dsn = dsn
      ..tracesSampleRate = tracesSampleRate,
  );

  @override
  void record(Object error, StackTrace? stack, [Map<String, Object?>? params]) =>
      Sentry.captureException(
        error,
        stackTrace: stack,
        withScope: params == null
            ? null
            : (scope) => scope.setContexts('params', params),
      );

  @override
  void setUser(CrashUser user) => Sentry.configureScope(
    (scope) => scope.setUser(SentryUser(id: user.userId, email: user.email)),
  );

  @override
  void logout() => Sentry.configureScope((scope) => scope.setUser(null));
}
