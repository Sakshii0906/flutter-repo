
import 'package:material_ui/material_ui.dart';
import 'services/order_detail_service.dart';

class OrderDetailsPage extends StatefulWidget {
  final String orderId;

  const OrderDetailsPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final OrderDetailService service = OrderDetailService();

  Map<String, dynamic>? order;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result = await service.getOrderDetails(widget.orderId);

      if (!mounted) return;

      setState(() {
        order = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: const Color(0xFFA94325),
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
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });
                          loadDetails();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : order == null
                  ? const Center(child: Text('Order not found'))
                  : buildOrderContent(),
    );
  }

  Widget buildOrderContent() {
    final restaurantOrders =
        order!['restaurant_orders'] as List<dynamic>? ?? [];

    final payment = order!['payment'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order!['order_id']}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF78351E),
                    ),
                  ),
                  const Divider(),
                  infoRow('Date', '${order!['order_date'] ?? '-'}'),
                  infoRow('Status', '${order!['status'] ?? '-'}'),
                  infoRow(
                    'Delivery Address',
                    '${order!['delivery_address'] ?? '-'}',
                  ),
                  infoRow(
                    'Total Amount',
                    '₹${order!['total_amount'] ?? 0}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Restaurant Orders',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF78351E),
            ),
          ),

          const SizedBox(height: 10),

          ...restaurantOrders.map((restaurant) {
            final items = restaurant['items'] as List<dynamic>? ?? [];

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${restaurant['restaurant_name']}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    infoRow(
                      'Restaurant Status',
                      '${restaurant['status'] ?? '-'}',
                    ),
                    infoRow(
                      'Delivery Fee',
                      '₹${restaurant['delivery_fee'] ?? 0}',
                    ),
                    const Divider(),

                    ...items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item['item_name']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            infoRow(
                              '${item['quantity']} × ₹${item['unit_price']}',
                              '₹${item['subtotal']}',
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 10),

          const Text(
            'Payment Information',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF78351E),
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: payment == null
                  ? const Text('Payment information not available')
                  : Column(
                      children: [
                        infoRow(
                          'Payment Method',
                          '${payment['payment_method']}',
                        ),
                        infoRow(
                          'Payment Status',
                          '${payment['payment_status']}',
                        ),
                        infoRow(
                          'Payment Amount',
                          '₹${payment['amount']}',
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
