
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'owner_auth_service.dart';

class OwnerService {
  static const String baseUrl = 'http://localhost:5000/api';

  final OwnerAuthService authService = OwnerAuthService();

  Future<Map<String, String>> getHeaders() async {
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('Please login again.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<dynamic>> getOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/owner/orders'),
      headers: await getHeaders(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['orders'] ?? [];
    }

    throw Exception(data['error'] ?? 'Unable to load orders.');
  }

  Future<Map<String, dynamic>> getOrderDetails(
    String restaurantOrderId,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/owner/orders/$restaurantOrderId'),
      headers: await getHeaders(),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['error'] ?? 'Unable to load order details.');
  }

  Future<void> updateDecision(
    String restaurantOrderId,
    String decision,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/owner/orders/$restaurantOrderId/decision',
      ),
      headers: await getHeaders(),
      body: jsonEncode({'decision': decision}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Unable to update decision.');
    }
  }

  Future<void> updateStatus(
    String restaurantOrderId,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/owner/orders/$restaurantOrderId/status',
      ),
      headers: await getHeaders(),
      body: jsonEncode({'status': status}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['error'] ?? 'Unable to update order status.');
    }
  }
}
