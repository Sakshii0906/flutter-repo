
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OwnerAuthService {
  static const String baseUrl = 'http://localhost:5000/api';

  Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/owner/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('owner_token', data['token']);
      await prefs.setString(
        'owner_id',
        data['owner_id'].toString(),
      );
      await prefs.setString(
        'owner_name',
        data['owner_name'],
      );

      return data;
    } else {
      throw Exception(
        data['error'] ?? 'Owner login failed.',
      );
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('owner_token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('owner_token');
    await prefs.remove('owner_id');
    await prefs.remove('owner_name');
  }
}
