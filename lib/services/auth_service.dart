import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
  // Login Function
  Future<bool> login(String username, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      print("RESPONSE BODY DARI BACKEND: ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String token = data['token'];
        String user = data['user']['username'];
        String role = data['user']['role']; 
        print("Role yang ditangkap Flutter: $role");

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('username', user);
        await prefs.setString('role', role); 
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error Login: $e");
      return false;
    }
  }

  // Register Function
  Future<bool> register(String username, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      print("Status Code Backend: ${response.statusCode}");
      print("Response Body: ${response.body}");
      return response.statusCode == 201;
    } catch (e) {
      print("ERROR FLUTTER: $e");
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}