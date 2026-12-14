import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

void main() {
  test('MockLogger records level, message and channel', () {
    final logger = MockLogger();
    logger.warning('x', channel: const LogChannel('net', title: 'Network'));
    expect(logger.entries.single, (
      level: 'warning',
      message: 'x',
      channel: 'net',
    ));
  });
}
