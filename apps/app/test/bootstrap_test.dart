import 'package:app/bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_logger/kit_logger.dart';

void main() {
  test(
    'optional() swallows a throw, logs it, records the crash, returns normally',
    () async {
      final logger = MockAppLogger();
      final crash = MockCrash();
      final err = StateError('firebase down');
      await optional('firebase', () => throw err, logger: logger, crash: crash);
      expect(logger.entries.single.level, 'error');
      expect(crash.errors, [err]);
    },
  );

  test('optional() returns the step result when it succeeds', () async {
    final ok = await optional('x', () => true, logger: MockAppLogger());
    expect(ok, isTrue);
  });
}
