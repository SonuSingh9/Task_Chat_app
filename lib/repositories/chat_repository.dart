import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_model.dart';

class ChatRepository {
  final String baseUrl = 'http://45.129.87.38:6065';

  ChatRepository();

  Future<List<ChatModel>> fetchUserChats(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/chats/user-chats/$userId'),
    );

    print('Chat List API Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        return data.map<ChatModel>((json) => ChatModel.fromJson(json)).toList();
      }

      if (data is Map && data['chats'] is List) {
        return (data['chats'] as List)
            .map((json) => ChatModel.fromJson(json))
            .toList();
      }

      return [];
    } else {
      throw Exception('Failed to load chats');
    }
  }
}
