import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // Desktop sathi 'localhost', Android Emulator sathi '10.0.2.2' use kara
  static const String baseUrl = 'http://127.0.0.1:5000/api'; 

  static Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username.trim(),
          'password': password.trim(),
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
    } catch (e) {
      print('Connection Error: $e');
    }
    return false;
  }
}