import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/message_model.dart';

class MessageRepository {
  final String baseUrl = 'http://45.129.87.38:6065';

  MessageRepository();

  Future<List<MessageModel>> fetchMessages(String chatId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/messages/get-messagesformobile/$chatId'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data['messages'] is List) {
        return (data['messages'] as List)
            .map((json) => MessageModel.fromJson(json))
            .toList();
      }
      if (data is List) {
        return data
            .map<MessageModel>((json) => MessageModel.fromJson(json))
            .toList();
      }
      return [];
    } else {
      String errorMsg = 'Failed to load messages.';
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['error'] != null) {
          errorMsg = data['error'].toString();
        }
      } catch (_) {}
      throw Exception(errorMsg);
    }
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    String messageType = 'text',
    String fileUrl = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/messages/sendMessage'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'chatId': chatId,
        'senderId': senderId,
        'content': content,
        'messageType': messageType,
        'fileUrl': fileUrl,
      }),
    );
    print('Send Message API Response: ${response.body}');
    // Accept any valid message object as success, not just status code
    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['status'] == 'sent' && data['_id'] != null) {
          // Message sent successfully
          return;
        }
      } catch (_) {
        // If not valid JSON, still treat as success for status 200
        return;
      }
      // If status 200 but not valid message, still treat as success
      return;
    } else {
      String errorMsg = 'Failed to send message.';
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data['error'] != null) {
          errorMsg = data['error'].toString();
        }
      } catch (_) {}
      throw Exception(errorMsg);
    }
  }
}
