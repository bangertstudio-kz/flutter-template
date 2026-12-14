/// [SocketService] over web_socket_channel.
library;

import 'package:kit_socket/kit_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A [SocketService] over web_socket_channel, on every platform.
final class ChannelSocketService implements SocketService {
  /// Creates the service.
  const ChannelSocketService();

  @override
  Future<SocketConnection> connect(Uri address) async {
    final channel = WebSocketChannel.connect(address);
    // `connect` returns at once; a failed handshake surfaces here.
    await channel.ready;
    return _ChannelSocketConnection(channel);
  }
}

final class _ChannelSocketConnection implements SocketConnection {
  const _ChannelSocketConnection(this._channel);

  final WebSocketChannel _channel;

  @override
  Stream<Object?> get messages => _channel.stream;

  @override
  void send(Object message) => _channel.sink.add(message);

  @override
  Future<void> close() => _channel.sink.close();
}
