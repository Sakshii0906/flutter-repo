
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class CartService {
  static const String baseUrl = 'http://localhost:5000/api';

  final AuthService authService = AuthService();

  // Add menu item to cart
  Future<Map<String, dynamic>> addToCart(
    String menuItemId, {
    int quantity = 1,
  }) async {
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('Please login again.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/cart/add'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'menu_item_id': menuItemId,
        'quantity': quantity,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return data;
    } else {
      throw Exception(
  data['error'] ??
  data['message'] ??
  'Unable to add item to cart.',
);
    }
  }

Future<void> removeCartItem(String cartItemId) async {
  final token = await authService.getToken();

  if (token == null) {
    throw Exception('Please login again.');
  }

  final response = await http.delete(
    Uri.parse('$baseUrl/cart/items/$cartItemId'),
    headers: {
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode != 200) {
    final data = jsonDecode(response.body);
    throw Exception(
      data['error'] ?? data['message'] ?? 'Unable to remove item.',
    );
  }
}

Future<void> clearCart() async {
  final data = await getCart();
  final itemsValue =
      data['items'] ?? data['cart'] ?? data['value'];

  if (itemsValue is! List) {
    return;
  }

  for (final item in itemsValue) {
    final cartItemId =
        item['cart_item_id'] ?? item['cart_id'] ?? item['id'];

    if (cartItemId != null) {
      await removeCartItem(cartItemId.toString());
    }
  }
}

Future<void> updateQuantity(
  String cartItemId,
  int quantity,
) async {
  final token = await authService.getToken();

  if (token == null) {
    throw Exception('Please login again.');
  }

  final response = await http.put(
    Uri.parse('$baseUrl/cart/items/$cartItemId'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      'quantity': quantity,
    }),
  );

  if (response.statusCode != 200) {
    final data = jsonDecode(response.body);
    throw Exception(
      data['error'] ?? data['message'] ?? 'Unable to update quantity.',
    );
  }
}

Future<Map<String, dynamic>> checkout({
  required String deliveryAddress,
  required String paymentMethod,
}) async {
  final token = await authService.getToken();

  if (token == null) {
    throw Exception('Please login again.');
  }

  final response = await http.post(
    Uri.parse('$baseUrl/orders/checkout'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      'delivery_address': deliveryAddress,
      'payment_method': paymentMethod,
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200 ||
      response.statusCode == 201) {
    return data;
  } else {
    throw Exception(
      data['error'] ??
      data['message'] ??
      'Checkout failed.',
    );
  }
}


  Future<Map<String, dynamic>> getCart() async {
    final token = await authService.getToken();

    if (token == null) {
      throw Exception('Please login again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/cart'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      if (data is List) {
        return {'items': data};
      }
      throw Exception('Invalid response from cart service.');
    } else {
      throw Exception(
        data['message'] ?? 'Unable to load cart.',
      );
    }
  }
}