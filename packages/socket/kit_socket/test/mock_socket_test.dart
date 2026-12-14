import 'package:kit_socket/kit_socket.dart';
import 'package:test/test.dart';

void main() {
  group('MockSocketService', () {
    test('records the address and opens a connection per connect', () async {
      final service = MockSocketService();
      await service.connect(Uri.parse('wss://example.com'));
      expect(service.addresses, [Uri.parse('wss://example.com')]);
      expect(service.connections, hasLength(1));
    });
  });

  group('MockSocketConnection', () {
    test('records sent messages and delivers added ones', () async {
      final service = MockSocketService();
      final connection = await service.connect(Uri.parse('wss://example.com'));
      final mock = service.connections.single;
      connection.send('ping');
      mock.add('pong');
      expect(mock.sent, ['ping']);
      expect(await connection.messages.first, 'pong');
    });

    test('close marks it closed', () async {
      final service = MockSocketService();
      await (await service.connect(Uri.parse('wss://example.com'))).close();
      expect(service.connections.single.closed, isTrue);
    });
  });
}
