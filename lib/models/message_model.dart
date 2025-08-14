class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final String messageType;
  final String fileUrl;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.fileUrl,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    String senderIdStr = '';
    final sender = json['senderId'];
    if (sender is String) {
      senderIdStr = sender;
    } else if (sender is Map<String, dynamic>) {
      senderIdStr = sender['name'] ?? sender['_id'] ?? '';
    }
    return MessageModel(
      id: json['_id'] ?? '',
      senderId: senderIdStr,
      content: json['content'] ?? '',
      messageType: json['messageType'] ?? 'text',
      fileUrl: json['fileUrl'] ?? '',
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
