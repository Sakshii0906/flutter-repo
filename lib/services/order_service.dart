import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class OrderService {
  static const String baseUrl = 'http://localhost:5000/api';

  final AuthService authService = AuthService();

  Future<List<dynamic>> getOrderHistory() async {
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('Please login again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/orders/history'),
      headers: {'Authorization': 'Bearer $token'},
    );

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'The order service returned an invalid response '
        '(HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode == 200) {
      final orders = data is List
          ? data
          : data is Map
          ? data['orders'] ?? data['value']
          : null;

      if (orders is List) {
        return orders.map((order) {
          if (order is Map) {
            return Map<String, dynamic>.from(order);
          }
          throw Exception('The order service returned an invalid order.');
        }).toList();
      }

      throw Exception('The order service returned an invalid order list.');
    }

    final message = data is Map ? data['error'] ?? data['message'] : null;
    throw Exception(message?.toString() ?? 'Unable to load order history.');
  }
}
