import 'package:kit_socket/kit_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// [SocketService] over web_socket_channel (all platforms).
class ChannelSocketService implements SocketService {
  const ChannelSocketService();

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
