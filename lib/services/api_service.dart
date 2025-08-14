import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://45.129.87.38:6065/';

  Future<Map<String, dynamic>> login(
      String email, String password, String role) async {
    final url = Uri.parse('${baseUrl}user/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': role,
      }),
    );
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getUserChats(String userId) async {
    final url = Uri.parse('${baseUrl}chats/user-chats/$userId');
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getChatMessages(String chatId) async {
    final url = Uri.parse('${baseUrl}messages/get-messagesformobile/$chatId');
    final response = await http.get(url);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> body) async {
    final url = Uri.parse('${baseUrl}messages/sendMessage');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }
}
