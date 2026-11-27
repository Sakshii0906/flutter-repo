
import 'dart:convert';
import 'package:http/http.dart' as http;

class RestaurantService {
  static const String baseUrl = 'http://localhost:5000/api';

  Future<List<dynamic>> getMenuByRestaurant(String restaurantId) async {
  final response = await http.get(
    Uri.parse('$baseUrl/restaurants/$restaurantId/menu'),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data is List) return data;
    return data['value'] ?? [];
  } else {
    throw Exception('Unable to load restaurant menu');
  }
}
  Future<List<dynamic>> getAreas() async {
    final response = await http.get(
      Uri.parse('$baseUrl/areas'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        return data;
      }

      return data['value'] ?? [];
    } else {
      throw Exception('Unable to load delivery areas');
    }
  }

  Future<List<dynamic>> getRestaurantsByArea(String areaId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/areas/$areaId/restaurants'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        return data;
      }

      return data['value'] ?? [];
    } else {
      throw Exception('Unable to load restaurants');
    }
  }
}
