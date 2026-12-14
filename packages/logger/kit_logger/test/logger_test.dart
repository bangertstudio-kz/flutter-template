import 'package:kit_logger/kit_logger.dart';
import 'package:talker/talker.dart';
import 'package:test/test.dart';

void main() {
  test('MockAppLogger records level, message and channel', () {
    final logger = MockAppLogger();
    logger.warning('x', channel: const LogChannel('net', title: 'Network'));
    expect(logger.entries.single, (
      level: 'warning',
      message: 'x',
      channel: 'net',
    ));
  });

  test('TalkerAppLogger.error forwards the error object', () {
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    final err = StateError('boom');
    TalkerAppLogger(talker).error('failed', error: err);
    expect(talker.history.last.exception, same(err));
  });
}
