import 'package:material_ui/material_ui.dart';

import 'order_details_page.dart';

import 'services/order_service.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key, this.orderService});

  final OrderService? orderService;

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  late final OrderService orderService;

  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;

  static const Color terracotta = Color(0xFFB94E27);

  String formatOrderAmount(dynamic order) {
    final value =
        order['total_amount'] ?? order['total'] ?? order['grand_total'];
    final amount = value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '');

    return amount == null ? 'N/A' : amount.toStringAsFixed(2);
  }

  @override
  void initState() {
    super.initState();
    orderService = widget.orderService ?? OrderService();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final result = await orderService.getOrderHistory();

      if (!mounted) return;

      setState(() {
        orders = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadOrders,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            )
          : orders.isEmpty
          ? const Center(
              child: Text(
                'You have not placed any orders yet!',
                style: TextStyle(fontSize: 17),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadOrders,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final orderId = order['order_id'] ?? order['id'];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: orderId == null
                          ? null
                          : () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (context) => OrderDetailsPage(
                                    orderId: orderId.toString(),
                                  ),
                                ),
                              );
                            },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order ID: ${orderId ?? 'N/A'}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: terracotta,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              'Date: ${order['order_date'] ?? order['created_at'] ?? 'N/A'}',
                            ),

                            Text('Status: ${order['status'] ?? 'N/A'}'),

                            Text(
                              'Payment Method: ${order['payment_method'] ?? 'N/A'}',
                            ),

                            Text(
                              'Payment Status: ${order['payment_status'] ?? 'N/A'}',
                            ),

                            const Divider(height: 24),

                            Text(
                              'Delivery Address: ${order['delivery_address'] ?? 'N/A'}',
                            ),

                            const SizedBox(height: 12),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Amount',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '₹${formatOrderAmount(order)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: terracotta,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
