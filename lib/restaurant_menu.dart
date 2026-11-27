
import 'package:material_ui/material_ui.dart';
import 'services/restaurant_service.dart';
import 'services/cart_service.dart';
import 'cart_page.dart';

class RestaurantMenu extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  final String restaurantArea;

  const RestaurantMenu({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantArea,
  });

  @override
  State<RestaurantMenu> createState() => _RestaurantMenuState();
}

class _RestaurantMenuState extends State<RestaurantMenu> {
  final RestaurantService service = RestaurantService();
  final CartService cartService = CartService();

Set<String> addingItems = {};

  final Color terracotta = const Color(0xFFA94325);
  final Color background = const Color(0xFFFFFAF6);

  List<dynamic> menuItems = [];
  bool loading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadMenu();
  }
  Future<void> addToCart(dynamic item) async {
  final itemId = (item['menu_item_id'] ??
          item['item_id'] ??
          item['id'])
      ?.toString();

  if (itemId == null || itemId.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to add this item: item ID is missing.'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  setState(() {
    addingItems.add(itemId);
  });

  try {
    await cartService.addToCart(itemId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['name']} added to cart!'),
        backgroundColor: Colors.green,
      ),
    );
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        addingItems.remove(itemId);
      });
    }
  }
}
  // Fetch menu items from Flask
  Future<void> loadMenu() async {
    try {
      final data = await service.getMenuByRestaurant(
        widget.restaurantId,
      );

      if (!mounted) return;

      setState(() {
        menuItems = data.where((item) {
          final availability = item['is_available'];

          return availability == 'Yes' ||
              availability == true ||
              availability == 1;
        }).toList();

        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'Unable to load menu. Please try again.';
      });
    }
  }

  // Get food image according to menu item name
  String getMenuImage(dynamic item) {
    final name = (item['name'] ?? '').toString().trim().toLowerCase();

    final images = <String, String>{
      'margherita pizza':
          'https://images.unsplash.com/photo-1579751626657-72bc17010498?w=500',
      'farmhouse pizza':
          'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?w=500',
      'veg burger':
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
      'cheese burger':
          'https://images.unsplash.com/photo-1550547660-d9450f859349?w=500',
      'paneer butter masala':
          'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=500',
      'dal tadka':
          'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500',
      'butter naan':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'veg biryani':
          'https://images.unsplash.com/photo-1516684732162-798a0062be99?w=500',
      'chole bhature':
          'https://images.unsplash.com/photo-1626132647523-66f5bf380027?w=500',
      'cheese margherita':
          'https://images.unsplash.com/photo-1579751626657-72bc17010498?w=500',
      'white sauce pasta':
          'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=500',
      'red sauce pasta':
          'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=500',
      'garlic bread':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'veg supreme pizza':
          'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?w=500',
      'veg hakka noodles':
          'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=500',
      'veg fried rice':
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=500',
      'veg manchurian':
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=500',
      'chilli paneer':
          'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?w=500',
      'spring rolls':
          'https://images.unsplash.com/photo-1544025162-d76694265947?w=500',
      'cold coffee':
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',
      'veg sandwich':
          'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=500',
      'chocolate brownie':
          'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',
      'cappuccino':
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',
      'cheese garlic toast':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'gujarati thali':
          'https://images.unsplash.com/photo-1547592180-85f173990554?w=500',
      'dhokla':
          'https://images.unsplash.com/photo-1626132647523-66f5bf380027?w=500',
      'thepla':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'khandvi':
          'https://images.unsplash.com/photo-1547592180-85f173990554?w=500',
      'dal dhokli':
          'https://images.unsplash.com/photo-1547592180-85f173990554?w=500',
      'cheese sandwich':
          'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=500',
      'french fries':
          'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=500',
      'veg pizza':
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
      'paneer wrap':
          'https://images.unsplash.com/photo-1626700051175-6818013e1d4f?w=500',
      'chocolate cake':
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500',
      'brownie':
          'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',
      'gulab jamun':
          'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',
      'ice cream':
          'https://images.unsplash.com/photo-1501446529957-6226bd447c46?w=500',
      'chocolate pastry':
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500',
      'veg sizzler':
          'https://images.unsplash.com/photo-1546549032-9571cd6b27df?w=500',
      'grilled sandwich':
          'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=500',
      'cheese garlic bread':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'veg puff':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
      'chocolate muffin':
          'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?w=500',
    };

    if (images.containsKey(name)) {
      return images[name]!;
    }

    final databaseImage = item['image']?.toString() ?? '';

    if (databaseImage.startsWith('http://') ||
        databaseImage.startsWith('https://')) {
      return databaseImage;
    }

    return 'https://placehold.co/500x350?text=Food+Image';
  }

  Widget buildMenuCard(dynamic item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            getMenuImage(item),
            height: 175,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 175,
                color: const Color(0xFFF3EEE9),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.fastfood,
                  size: 45,
                  color: Colors.grey,
                ),
              );
            },
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['category']?.toString() ?? '',
                    style: TextStyle(
                      color: terracotta,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    item['name']?.toString() ?? '',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),

                  const SizedBox(height: 7),

                  Expanded(
                    child: Text(
                      item['description']?.toString() ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${item['price']}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: terracotta,
                        ),
                      ),

                     ElevatedButton(
  onPressed: addingItems.contains(
    item['menu_item_id'].toString(),
  )
      ? null
      : () => addToCart(item),
  style: ElevatedButton.styleFrom(
    backgroundColor: terracotta,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 9,
    ),
  ),
  child: Text(
    addingItems.contains(item['menu_item_id'].toString())
        ? 'Adding...'
        : 'Add to Cart',
  ),
),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // Navigation bar
            Container(
              width: double.infinity,
              color: terracotta,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              child: Column(
                children: [
                  const Text(
                    'Chula Chalu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                   alignment: WrapAlignment.center,
                   spacing: 22,
                   runSpacing: 12,
                   children: [
                     InkWell(
                       onTap: () => Navigator.pop(context),
                       child: const Text(
                         'Home',
                         style: TextStyle(color: Colors.white),
                       ),
                     ),
                     const Text(
                       'My Orders',
                       style: TextStyle(color: Colors.white),
                     ),
                     InkWell(
                       onTap: () {
                         Navigator.push(
                           context,
                           MaterialPageRoute<void>(
                             builder: (context) => const CartPage(),
                           ),
                         );
                       },
                       child: const Text(
                         'My Cart',
                         style: TextStyle(
                           color: Colors.white,
                           fontWeight: FontWeight.bold,
                         ),
                       ),
                     ),
                   ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back to Restaurants'),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      widget.restaurantName,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF78351E),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Delicious food prepared fresh for you!',
                      style: TextStyle(
                        color: Color(0xFF666666),
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 25),

                    if (loading)
                      const Center(
                        child: CircularProgressIndicator(),
                      )
                    else if (errorMessage.isNotEmpty)
                      Center(
                        child: Column(
                          children: [
                            Text(
                              errorMessage,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: loadMenu,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )
                    else if (menuItems.isEmpty)
                      const Center(
                        child: Text('No available menu items found.'),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns =
                              constraints.maxWidth >= 850
                                  ? 3
                                  : constraints.maxWidth >= 550
                                      ? 2
                                      : 1;

                          return GridView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            itemCount: menuItems.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              mainAxisExtent: 365,
                            ),
                            itemBuilder: (context, index) {
                              return buildMenuCard(menuItems[index]);
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
