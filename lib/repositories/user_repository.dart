import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user_model.dart';

class UserRepository {
  final String baseUrl = 'http://45.129.87.38:6065';

  UserRepository();

  Future<UserModel> login(String email, String password, String role) async {
    final response = await http.post(
      Uri.parse('$baseUrl/user/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    print('Login API Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['data'] != null &&
          data['data']['user'] != null &&
          data['data']['token'] != null) {
        final userJson = data['data']['user'];
        userJson['token'] = data['data']['token'];
        return UserModel.fromJson(userJson);
      } else {
        throw Exception('Invalid response structure: ${response.body}');
      }
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }
}
