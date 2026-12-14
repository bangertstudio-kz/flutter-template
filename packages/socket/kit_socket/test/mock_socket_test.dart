import 'package:kit_socket/kit_socket.dart';
import 'package:test/test.dart';

void main() {
  test(
    'MockSocketConnection records sent messages and delivers added ones',
    () async {
      final service = MockSocketService();
      final conn = await service.connect(Uri.parse('wss://example.com'));
      conn.send('ping');
      expect((conn as MockSocketConnection).sent, ['ping']);
      conn.add('pong');
      expect(await conn.messages.first, 'pong');
    },
  );
}
