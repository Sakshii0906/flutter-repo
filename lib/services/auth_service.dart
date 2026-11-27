
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:5000/api';

  Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': email.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('auth_token', data['token']);
      await prefs.setString('user_id', data['user_id'].toString());
      await prefs.setString('customer_id', data['customer_id'].toString());

      return data;
    } else {
      throw Exception(
        data['message'] ?? 'Login failed. Please check your credentials.',
      );
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('customer_id');
  }
  Future<Map<String, dynamic>> register({
  required String name,
  required String phone,
  required String email,
  required String password,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/register'),
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'username': name.trim(),
      'email': email.trim(),
      'password': password,
      'phone': phone.trim(),
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200 ||
      response.statusCode == 201) {
    return data;
  } else {
    throw Exception(
      data['message'] ?? 'Registration failed.',
    );
  }
}
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
}
