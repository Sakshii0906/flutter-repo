import 'package:material_ui/material_ui.dart';

import 'services/cart_service.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartService cartService = CartService();

  List<dynamic> cartItems = [];
  double totalAmount = 0;
  bool isLoading = true;
  String errorMessage = '';

  static const Color terracotta = Color(0xFFB94E27);

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> clearEntireCart() async {
    try {
      await cartService.clearCart();
      await loadCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart cleared successfully!')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> changeQuantity(String cartItemId, int quantity) async {
    try {
      await cartService.updateQuantity(cartItemId, quantity);
      await loadCart();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> loadCart() async {
    try {
      final data = await cartService.getCart();

      if (!mounted) return;

      setState(() {
        final items = data['items'] ?? data['cart'] ?? data['value'];
        cartItems = items is List ? items : [];

        final rawTotal =
            data['total_amount'] ?? data['total'] ?? data['grand_total'];
        totalAmount = rawTotal is num
            ? rawTotal.toDouble()
            : double.tryParse(rawTotal?.toString() ?? '') ?? 0;

        if (totalAmount == 0 && cartItems.isNotEmpty) {
          totalAmount = cartItems.fold<double>(0, (sum, item) {
            final rawSubtotal =
                item['subtotal'] ?? item['total'] ?? item['price'];
            final rawQuantity = item['quantity'];
            final subtotal = rawSubtotal is num
                ? rawSubtotal.toDouble()
                : double.tryParse(rawSubtotal?.toString() ?? '') ?? 0;
            final quantity = rawQuantity is num
                ? rawQuantity.toDouble()
                : double.tryParse(rawQuantity?.toString() ?? '1') ?? 1;
            return sum + (subtotal * (item['subtotal'] == null ? quantity : 1));
          });
        }

        isLoading = false;
        errorMessage = '';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        cartItems = [];
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
        actions: [
          if (cartItems.isNotEmpty)
            TextButton(
              onPressed: clearEntireCart,
              child: const Text(
                'Clear Cart',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: loadCart,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          : cartItems.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty!',
                style: TextStyle(fontSize: 18),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final name =
                          item['name'] ?? item['item_name'] ?? 'Menu item';
                      final price = item['price'] ?? item['unit_price'] ?? 0;
                      final rawQuantity = item['quantity'] ?? 1;
                      final quantity = rawQuantity is num
                          ? rawQuantity.toInt()
                          : int.tryParse(rawQuantity.toString()) ?? 1;
                      final cartItemId =
                          (item['cart_item_id'] ??
                                  item['cart_id'] ??
                                  item['id'])
                              .toString();
                      final subtotal =
                          item['subtotal'] ??
                          item['total'] ??
                          (price is num ? price * quantity : 0);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.toString(),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text('Price: ₹$price'),

                              Text('Subtotal: ₹$subtotal'),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  IconButton(
                                    onPressed: quantity > 1
                                        ? () => changeQuantity(
                                            cartItemId,
                                            quantity - 1,
                                          )
                                        : null,
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),

                                  Text(
                                    quantity.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () => changeQuantity(
                                      cartItemId,
                                      quantity + 1,
                                    ),
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),

                                  const Spacer(),

                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await cartService.removeCartItem(
                                          cartItemId,
                                        );
                                        await loadCart();
                                      } catch (error) {
                                        if (!context.mounted) return;

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(error.toString()),
                                              ),
                                            );
                                      }
                                    },
                                    child: const Text(
                                      'Remove',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              color: terracotta,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CheckoutPage(),
                              ),
                            );

                            if (result == true && mounted) {
                              await loadCart();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: terracotta,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: const Text(
                            'Proceed to Checkout',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
