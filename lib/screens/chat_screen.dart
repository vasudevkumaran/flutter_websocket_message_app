import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/chat_message_model.dart';
import '../services/socket_service.dart';

class ChatScreen extends StatefulWidget {
  final User recipient;
  const ChatScreen({super.key, required this.recipient});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final SocketService _socketService = SocketService();
  final _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  int? _currentUserId;
  StreamSubscription? _socketSubscription;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  void _initializeChat() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getInt('userId');

    if (_currentUserId == null) return;

    _socketService.connect(_currentUserId!);

    _socketSubscription = _socketService.stream.listen((data) {
      if (data['type'] == 'private_message' && data['senderId'] == widget.recipient.id) {
        final message = ChatMessage(
          senderId: data['senderId'],
          content: data['content'],
          isSentByMe: false,
        );
        if (mounted) setState(() => _messages.add(message));
      }
    });
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty && _currentUserId != null) {
      final text = _messageController.text;
      _socketService.sendMessage(
        senderId: _currentUserId!,
        recipientId: widget.recipient.id,
        content: text,
      );

      setState(() {
        _messages.add(ChatMessage(senderId: _currentUserId!, content: text, isSentByMe: true));
      });
      _messageController.clear();
    }
  }

  @override
  void dispose() {
    _socketSubscription?.cancel();
    _socketService.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipient.fullName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: msg.isSentByMe ? Colors.blueAccent : Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(msg.content, style: TextStyle(color: msg.isSentByMe ? Colors.white : Colors.black)),
                  ),
                );
              },
            ),
          ),
          _buildMessageComposer(),
        ],
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration.collapsed(hintText: 'Send a message...'),
            ),
          ),
          IconButton(icon: const Icon(Icons.send), onPressed: _sendMessage),
        ],
      ),
    );
  }
}