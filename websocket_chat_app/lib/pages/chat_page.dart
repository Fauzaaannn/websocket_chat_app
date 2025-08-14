import 'package:flutter/material.dart';
import 'package:websocket_chat_app/model/message.dart';
import '../services/ws_service.dart';

class ChatPage extends StatefulWidget {
  final String username;
  final String peer;

  const ChatPage({super.key, required this.username, required this.peer});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final wsService = WebSocketService();
  final messageController = TextEditingController();
  final List<Message> messages = [];

  @override
  void initState() {
    super.initState();
    wsService.connect(widget.username);
    wsService.onMessageReceived = (data) {
      setState(() {
        messages.add(Message.fromJson(data));
      });
    };
  }

  void sendMessage() {
    final text = messageController.text;
    if (text.isNotEmpty) {
      wsService.sendMessage(widget.peer, text);
      setState(() {
        messages.add(Message(
          from: widget.username,
          text: text,
          timestamp: DateTime.now(),
        ));
        messageController.clear();
      });
    }
  }

  @override
  void dispose() {
    wsService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat with ${widget.peer}")),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: messages.map((msg) {
                bool isMe = msg.from == widget.username;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[100] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text("${msg.from}: ${msg.text}"),
                  ),
                );
              }).toList(),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: messageController,
                  decoration: const InputDecoration(
                    hintText: "Ketik pesan...",
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: sendMessage,
              )
            ],
          )
        ],
      ),
    );
  }
}
