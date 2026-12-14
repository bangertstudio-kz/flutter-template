import 'dart:async';

import 'package:kit_socket/src/socket_service.dart';

/// A [SocketService] that records every connect and opens a
/// [MockSocketConnection] for each.
final class MockSocketService implements SocketService {
  /// Every address passed to [connect], in order.
  final addresses = <Uri>[];

  /// Every connection opened, in order.
  final connections = <MockSocketConnection>[];

  @override
  Future<SocketConnection> connect(Uri address) async {
    addresses.add(address);
    final connection = MockSocketConnection();
    connections.add(connection);
    return connection;
  }
}

/// A [SocketConnection] a test drives: [add] delivers a message, [sent]
/// records what was sent, [drop] ends it from the server side.
final class MockSocketConnection implements SocketConnection {
  final _messages = StreamController<Object?>();

  /// Every message passed to [send], in order.
  final sent = <Object>[];

  /// Whether [close] was called.
  bool get closed => _closed;
  var _closed = false;

  @override
  Stream<Object?> get messages => _messages.stream;

  /// Delivers [message] as if the server sent it.
  void add(Object? message) => _messages.add(message);

  /// Ends [messages] as if the server closed the connection.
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
