import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

void main() {
  group('MockLogger', () {
    test('records level, message and channel key', () {
      final logger = MockLogger()
        ..warning('slow', channel: const LogChannel('net', title: 'Network'));
      expect(logger.entries.single, (
        level: LogLevel.warning,
        message: 'slow',
        channel: 'net',
        error: null,
      ));
    });

    test('keeps the error of an error entry', () {
      final error = StateError('boom');
      final logger = MockLogger()..error('failed', error: error);
      expect(logger.entries.single.error, same(error));
      expect(logger.entries.single.level, LogLevel.error);
    });
  });
}
