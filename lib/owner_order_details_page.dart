
import 'package:material_ui/material_ui.dart';
import 'services/owner_service.dart';

class OwnerOrderDetailsPage extends StatefulWidget {
  final String restaurantOrderId;

  const OwnerOrderDetailsPage({
    super.key,
    required this.restaurantOrderId,
  });

  @override
  State<OwnerOrderDetailsPage> createState() =>
      _OwnerOrderDetailsPageState();
}

class _OwnerOrderDetailsPageState
    extends State<OwnerOrderDetailsPage> {
  final OwnerService service = OwnerService();

  Map<String, dynamic>? order;
  bool isLoading = true;
  bool isUpdating = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result = await service.getOrderDetails(
        widget.restaurantOrderId,
      );

      if (!mounted) return;

      setState(() {
        order = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> updateDecision(String decision) async {
    setState(() {
      isUpdating = true;
    });

    try {
      await service.updateDecision(
        widget.restaurantOrderId,
        decision,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order $decision successfully')),
      );

      await loadDetails();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  Future<void> updateStatus(String status) async {
    setState(() {
      isUpdating = true;
    });

    try {
      await service.updateStatus(
        widget.restaurantOrderId,
        status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order updated to $status')),
      );

      await loadDetails();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(width: 10),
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

  Widget actionButton(
    String text,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isUpdating ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(text),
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
                      const SizedBox(height: 10),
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
                  : buildContent(),
    );
  }

  Widget buildContent() {
    final status = order!['status']?.toString() ?? '';
    final items = order!['items'] as List<dynamic>? ?? [];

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
                    '${order!['restaurant_name']}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF78351E),
                    ),
                  ),
                  const Divider(),
                  infoRow(
                    'Restaurant Order ID',
                    '${order!['restaurant_order_id']}',
                  ),
                  infoRow(
                    'Customer Order ID',
                    '${order!['order_id']}',
                  ),
                  infoRow(
                    'Order Date',
                    '${order!['order_date'] ?? '-'}',
                  ),
                  infoRow(
                    'Status',
                    status,
                  ),
                  infoRow(
                    'Delivery Address',
                    '${order!['delivery_address'] ?? '-'}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Ordered Items',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF78351E),
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: items.isEmpty
                  ? const Text('No items found')
                  : Column(
                      children: items.map((item) {
                        final quantity =
                            item['quantity'] as num? ?? 0;
                        final price =
                            item['unit_price'] as num? ?? 0;

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item['item_name']} × $quantity',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '₹${(quantity * price).toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Manage Order',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF78351E),
            ),
          ),

          const SizedBox(height: 10),

          if (status == 'Pending') ...[
            actionButton(
              'Accept Order',
              Colors.green,
              () => updateDecision('Accepted'),
            ),
            actionButton(
              'Reject Order',
              Colors.red,
              () => updateDecision('Rejected'),
            ),
          ] else if (status == 'Accepted') ...[
            actionButton(
              'Start Preparing',
              Colors.deepPurple,
              () => updateStatus('Preparing'),
            ),
          ] else if (status == 'Preparing') ...[
            actionButton(
              'Mark as Ready',
              Colors.green,
              () => updateStatus('Ready'),
            ),
          ] else if (status == 'Ready') ...[
            const Text(
              'Order is ready for delivery.',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ] else if (status == 'Rejected') ...[
            const Text(
              'This order has been rejected.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],

          if (isUpdating)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
