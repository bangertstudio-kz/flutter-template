/// Opens WebSocket connections.
abstract interface class SocketService {
  /// Connects to [address] and waits for the handshake; throws when it fails.
  Future<SocketConnection> connect(Uri address);
}

/// One open WebSocket connection.
abstract interface class SocketConnection {
  /// Incoming messages: a `String` for text frames, a `List<int>` for binary.
  ///
  /// Single-subscription: listen once. Done when the connection closes.
  Stream<Object?> get messages;

  /// Sends [message]: a `String` as a text frame, a `List<int>` as binary.
  void send(Object message);

  /// Closes the connection.
  Future<void> close();
}
