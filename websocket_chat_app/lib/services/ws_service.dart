import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  Function(Map<String, dynamic>)? onMessageReceived;

  void connect(String username) {
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://localhost:3001'),
    );
    _channel!.sink.add(jsonEncode({
      "type": "init",
      "username": username
    }));

    _channel!.stream.listen((event) {
      final data = jsonDecode(event);
      if (onMessageReceived != null) {
        onMessageReceived!(data);
      }
    });
  }

  void sendMessage(String to, String text) {
    _channel?.sink.add(jsonEncode({
      "type": "chat",
      "to": to,
      "text": text
    }));
  }

  void disconnect() {
    _channel?.sink.close();
  }
}
