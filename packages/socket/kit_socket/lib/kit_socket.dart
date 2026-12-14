/// WebSocket: [SocketService] interface, [WebSocketService], and a mock.
library;

import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Opens socket connections.
abstract interface class SocketService {
  /// Connects to [address]. Throws when the handshake fails.
  Future<SocketConnection> connect(Uri address);
}

/// One open connection.
abstract interface class SocketConnection {
  Stream<Object?> get messages;
  void send(Object message);
  Future<void> close();
}

/// [SocketService] over web_socket_channel (all platforms).
class WebSocketService implements SocketService {
  const WebSocketService();

  @override
  Future<SocketConnection> connect(Uri address) async {
    final channel = WebSocketChannel.connect(address);
    // `connect` answers at once; a handshake that fails is only heard here.
    await channel.ready;
    return _WebSocketConnection(channel);
  }
}

class _WebSocketConnection implements SocketConnection {
  _WebSocketConnection(this._channel);

  final WebSocketChannel _channel;

  @override
  Stream<Object?> get messages => _channel.stream;

  @override
  void send(Object message) => _channel.sink.add(message);

  @override
  Future<void> close() => _channel.sink.close();
}

/// Records every connect; each connection is a [MockSocketConnection].
final class MockSocketService implements SocketService {
  final addresses = <Uri>[];
  final connections = <MockSocketConnection>[];

  @override
  Future<SocketConnection> connect(Uri address) async {
    addresses.add(address);
    final connection = MockSocketConnection();
    connections.add(connection);
    return connection;
  }
}

/// A connection a test drives: [add] delivers, [sent] records, [drop] ends.
final class MockSocketConnection implements SocketConnection {
  final _messages = StreamController<Object?>();
  final sent = <Object>[];
  var _closed = false;

  bool get closed => _closed;

  @override
  Stream<Object?> get messages => _messages.stream;

  void add(Object? message) => _messages.add(message);

  void drop() => unawaited(_messages.close());

  @override
  void send(Object message) => sent.add(message);

  @override
  Future<void> close() async {
    _closed = true;
    // Not awaited: a stream nobody listened to never delivers its done event.
    unawaited(_messages.close());
  }
}
