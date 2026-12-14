import 'package:kit_logger_talker/kit_logger_talker.dart';
import 'package:test/test.dart';

void main() {
  test('TalkerLogger.error forwards the error object', () {
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    final err = StateError('boom');
    TalkerLogger(talker).error('failed', error: err);
    expect(talker.history.last.exception, same(err));
  });
}
