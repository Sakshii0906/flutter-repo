import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class OrderDetailService {
  static const String baseUrl = 'http://localhost:5000/api';

  final AuthService authService = AuthService();

  Future<Map<String, dynamic>> getOrderDetails(
    String orderId,
  ) async {
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('Please login again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders/$orderId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(
        data['error'] ?? 'Unable to load order details.',
      );
    }
  }
}