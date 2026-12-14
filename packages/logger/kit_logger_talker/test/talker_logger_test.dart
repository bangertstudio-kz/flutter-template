import 'package:kit_logger/kit_logger.dart' show LogChannel;
import 'package:kit_logger_talker/kit_logger_talker.dart';
import 'package:test/test.dart';

void main() {
  group('TalkerLogger', () {
    late Talker talker;

    setUp(
      () => talker = Talker(settings: TalkerSettings(useConsoleLogs: false)),
    );

    test('error forwards the error object', () {
      final error = StateError('boom');
      TalkerLogger(talker).error('failed', error: error);
      expect(talker.history.last.exception, same(error));
    });

    test('an entry on a channel goes under its key and title', () {
      TalkerLogger(talker)
          .info('GET /me', channel: const LogChannel('net', title: 'Network'));
      expect(talker.history.last.key, 'net');
      expect(talker.history.last.title, 'Network');
    });
  });
}
