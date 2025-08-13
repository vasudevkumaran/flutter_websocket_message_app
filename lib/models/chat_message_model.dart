class ChatMessage {
  final int senderId;
  final String content;
  final bool isSentByMe;

  ChatMessage({
    required this.senderId,
    required this.content,
    required this.isSentByMe,
  });
}