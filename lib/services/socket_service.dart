import 'dart:async';
import 'dart:convert';
// import 'package:web_socket_channel/io.dart';  for ios,android, desktop
import 'package:web_socket_channel/web_socket_channel.dart';

class SocketService {
  // late IOWebSocketChannel _channel;
  late WebSocketChannel _channel;

  final StreamController<Map<String, dynamic>> _socketResponseController =
      StreamController.broadcast();

  Stream<Map<String, dynamic>> get stream => _socketResponseController.stream;

  // Connects to the WebSocket server
  void connect(int userId,{bool isSecure = true}) {
    try {

      // Determine the protocol based on the isSecure flag
      final protocol = isSecure ? 'wss' : 'ws';
      final uri = Uri.parse('$protocol://accesscontrolone.com:4000');

      // Use 'wss' for secure WebSocket connection over https
      _channel = WebSocketChannel.connect(
        uri
      );
      
      // Identify the user to the server upon connection
      _channel.sink.add(jsonEncode({'type': 'connect', 'userId': userId}));
      
      // Listen for incoming messages from the server
      _channel.stream.listen(
        (message) {
          _socketResponseController.add(jsonDecode(message));
        },
        onError: (error) => _socketResponseController.addError(error),
      );
    } catch (e) {
      print("Error connecting to WebSocket: $e");
    }
  }

  // Sends a message to the server
  void sendMessage({
    required int senderId,
    required int recipientId,
    required String content,
  }) {
    final message = {
      'type': 'private_message',
      'senderId': senderId,
      'recipientId': recipientId,
      'content': content,
    };
    _channel.sink.add(jsonEncode(message));
  }

  // Closes the WebSocket connection
  void dispose() {
    _channel.sink.close();
    _socketResponseController.close();
  }
}