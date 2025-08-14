import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();

  factory SocketService() => _instance;

  late IO.Socket socket;

  SocketService._internal();

  void connect(String userId) {
    socket = IO.io(
      'http://45.129.87.38:6065',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setQuery({'userId': userId})
          .build(),
    );

    socket.connect();
  }

  void sendMessage(Map<String, dynamic> message) {
    socket.emit('send_message', message);
  }

  void onMessage(Function(dynamic) callback) {
    socket.on('receive_message', callback);
  }

  void disconnect() {
    socket.disconnect();
  }
}
