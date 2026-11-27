
import 'package:material_ui/material_ui.dart';
import 'services/owner_service.dart';
import 'services/owner_auth_service.dart';
import 'owner_order_details_page.dart';
import 'owner_login_page.dart';

class OwnerDashboard extends StatefulWidget {
  final String ownerName;

  const OwnerDashboard({
    super.key,
    required this.ownerName,
  });

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final OwnerService ownerService = OwnerService();
  final OwnerAuthService authService = OwnerAuthService();

  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final result = await ownerService.getOrders();

      if (!mounted) return;

      setState(() {
        orders = result;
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

  Future<void> logout() async {
    await authService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const OwnerLoginPage(),
      ),
      (route) => false,
    );
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Accepted':
        return Colors.blue;
      case 'Preparing':
        return Colors.deepPurple;
      case 'Ready':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget orderCard(dynamic order) {
    final status = order['status']?.toString() ?? 'Unknown';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order['restaurant_name']?.toString() ?? '',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF78351E),
              ),
            ),

            const SizedBox(height: 10),

            Text('Order ID: ${order['restaurant_order_id']}'),
            Text('Customer Order: ${order['order_id']}'),

            const SizedBox(height: 5),

            Text('Date: ${order['order_date'] ?? '-'}'),

            const SizedBox(height: 10),

            Row(
              children: [
                const Text(
                  'Status: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OwnerOrderDetailsPage(
                        restaurantOrderId:
                            order['restaurant_order_id'].toString(),
                      ),
                    ),
                  ).then((_) => loadOrders());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB94E27),
                  foregroundColor: Colors.white,
                ),
                child: const Text('View Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),

      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        backgroundColor: const Color(0xFFA94325),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadOrders,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5E1D3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${widget.ownerName}!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF78351E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Manage your restaurant orders here.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Restaurant Orders',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF78351E),
                ),
              ),

              const SizedBox(height: 12),

              if (!isLoading && errorMessage == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Total Orders: ${orders.length}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              const SizedBox(height: 15),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (errorMessage != null)
                Center(
                  child: Column(
                    children: [
                      Text(errorMessage!),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                          });
                          loadOrders();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else if (orders.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'No orders available yet.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                )
              else
                ...orders.map((order) => orderCard(order)),
            ],
          ),
        ),
      ),
    );
  }
}
