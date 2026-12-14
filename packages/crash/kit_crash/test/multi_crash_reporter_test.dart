import 'dart:async';

import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

final class _Throwing implements CrashReporter {
  _Throwing({this.async = false});

  final bool async;

  @override
  Future<void> initialize() async {}

  @override
  FutureOr<void> record(
    Object error,
    StackTrace? stack, {
    Map<String, Object>? params,
    bool fatal = false,
  }) => async
      ? Future.error(StateError('provider down later'))
      : throw StateError('provider down');

  @override
  Future<void> setUser(CrashUser user) => Future.error(StateError('down'));

  @override
  Future<void> logout() async {}
}

void main() {
  group('MultiCrashReporter', () {
    late MockLogger logger;
    late MockCrashReporter ok;

    setUp(() {
      logger = MockLogger();
      ok = MockCrashReporter();
    });

    int errorsLogged() =>
        logger.entries.where((e) => e.level == LogLevel.error).length;

    test('forwards record to every child', () {
      final other = MockCrashReporter();
      final err = Exception('x');
      MultiCrashReporter([ok, other], logger: logger).record(err, null);
      expect(ok.errors, [err]);
      expect(other.errors, [err]);
    });

    test('forwards fatal to every child', () {
      MultiCrashReporter([ok], logger: logger)
        ..record('handled', null)
        ..record('uncaught', null, fatal: true);
      expect(ok.errors, ['handled', 'uncaught']);
      expect(ok.fatalErrors, ['uncaught']);
    });

    test('logs a child throwing synchronously and reaches the others', () {
      MultiCrashReporter([_Throwing(), ok], logger: logger).record('e', null);
      expect(ok.errors, ['e']);
      expect(errorsLogged(), 1);
    });

    test('logs a child failing asynchronously, not leaking it', () async {
      final leaked = <Object>[];
      await runZonedGuarded(() async {
        MultiCrashReporter([
          _Throwing(async: true),
          ok,
        ], logger: logger).record('e', null);
        await Future<void>.delayed(Duration.zero);
      }, (e, _) => leaked.add(e));
      expect(leaked, isEmpty);
      expect(ok.errors, ['e']);
      expect(errorsLogged(), 1);
    });

    test('logs a failing setUser instead of throwing', () async {
      await MultiCrashReporter([
        _Throwing(),
        ok,
      ], logger: logger).setUser(const CrashUser(userId: '42'));
      expect(errorsLogged(), 1);
    });
  });
}
