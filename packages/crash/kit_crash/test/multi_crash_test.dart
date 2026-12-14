import 'dart:async';

import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

class _Throwing extends MockCrash {
  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => throw StateError('provider down');
}

void main() {
  test('MultiCrash forwards record to every child', () {
    final a = MockCrash(), b = MockCrash();
    final err = Exception('x');
    MultiCrash([a, b]).record(err, null);
    expect(a.errors, [err]);
    expect(b.errors, [err]);
  });

  test('MultiCrash: a throwing child does not stop others or propagate', () {
    final logger = MockAppLogger();
    final ok = MockCrash();
    MultiCrash([_Throwing(), ok], logger: logger).record('e', null);
    expect(ok.errors, ['e']);
    expect(logger.entries.where((e) => e.level == 'error'), hasLength(1));
  });

  test(
    'MultiCrash: a child failing asynchronously is logged, not leaked',
    () async {
      final logger = MockAppLogger();
      final ok = MockCrash();
      final leaked = <Object>[];
      await runZonedGuarded(() async {
        MultiCrash([_AsyncThrowing(), ok], logger: logger).record('e', null);
        await Future<void>.delayed(Duration.zero);
      }, (e, _) => leaked.add(e));
      expect(leaked, isEmpty);
      expect(ok.errors, ['e']);
      expect(logger.entries.where((e) => e.level == 'error'), hasLength(1));
    },
  );
}

class _AsyncThrowing extends MockCrash {
  @override
  Future<void> record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => Future.error(StateError('provider down later'));
}
