class ChatModel {
  final String id;

  final bool isGroupChat;

  final List<dynamic> participants;

  ChatModel({
    required this.id,
    required this.isGroupChat,
    required this.participants,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['_id'] ?? '',
      isGroupChat: json['isGroupChat'] ?? false,
      participants: json['participants'] ?? [],
    );
  }

  String getOtherUserName(String currentUserId) {
    for (var p in participants) {
      if (p is Map && p['_id'] != currentUserId && p['name'] != null) {
        return p['name'];
      }
    }

    return 'Chat';
  }
}
