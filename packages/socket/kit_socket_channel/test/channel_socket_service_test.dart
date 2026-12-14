import 'dart:io';

import 'package:kit_socket_channel/kit_socket_channel.dart';
import 'package:test/test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  group('ChannelSocketService', () {
    late HttpServer server;

    setUp(() async {
      // A local echo server: no outside network needed.
      server = (await HttpServer.bind(InternetAddress.loopbackIPv4, 0))
        ..listen((request) async {
          final socket = await WebSocketTransformer.upgrade(request);
          socket.listen(socket.add);
        });
    });

    tearDown(() => server.close(force: true));

    test('sends a message and receives the reply', () async {
      final connection = await const ChannelSocketService().connect(
        Uri.parse('ws://localhost:${server.port}'),
      );
      connection.send('ping');
      expect(await connection.messages.first, 'ping');
      await connection.close();
    });

    test('connect throws when the handshake fails', () async {
      final port = server.port;
      await server.close(force: true);
      await expectLater(
        const ChannelSocketService().connect(Uri.parse('ws://localhost:$port')),
        throwsA(isA<WebSocketChannelException>()),
      );
    });
  });
}
