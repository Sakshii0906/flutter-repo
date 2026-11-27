import 'package:material_ui/material_ui.dart';

import 'services/restaurant_service.dart';
import 'restaurant_menu.dart';
import 'cart_page.dart';
import 'my_orders_page.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final RestaurantService service = RestaurantService();

  final Color background = const Color(0xFFFFFAF6);
  final Color terracotta = const Color(0xFFA94325);
  final Color welcomeColor = const Color(0xFFF5E1D3);
  final Color headingColor = const Color(0xFF78351E);

  List<dynamic> areas = [];
  List<dynamic> restaurants = [];

  String? selectedAreaId;
  String selectedArea = '';

  bool loadingAreas = true;
  bool loadingRestaurants = false;

  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadAreas();
  }

  // Load delivery areas from Flask
  Future<void> loadAreas() async {
    try {
      final data = await service.getAreas();

      if (!mounted) return;

      setState(() {
        areas = data;
        loadingAreas = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loadingAreas = false;
        errorMessage = 'Unable to load areas. Please check Flask server.';
      });
    }
  }

  // Load restaurants for selected area
  Future<void> filterRestaurants(String? areaId) async {
    if (areaId == null || areaId.isEmpty) {
      setState(() {
        selectedAreaId = null;
        selectedArea = '';
        restaurants = [];
        errorMessage = '';
      });
      return;
    }

    final area = areas.firstWhere(
      (item) => item['area_id'].toString() == areaId,
    );

    setState(() {
      selectedAreaId = areaId;
      selectedArea = area['area_name'].toString();
      loadingRestaurants = true;
      errorMessage = '';
      restaurants = [];
    });

    try {
      final data = await service.getRestaurantsByArea(areaId);

      if (!mounted) return;

      setState(() {
        restaurants = data;
        loadingRestaurants = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loadingRestaurants = false;
        restaurants = [];
        errorMessage = 'Unable to load restaurants. Please try again.';
      });
    }
  }

  // Select restaurant image according to name and cuisine
  String getRestaurantImage(dynamic restaurant) {
    final name = (restaurant['name'] ?? '').toString().toLowerCase();
    final cuisine = (restaurant['cuisine_type'] ?? '').toString().toLowerCase();

    if (name.contains('pasta')) {
      return 'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=500';
    }

    if (name.contains('pizza') || cuisine.contains('italian')) {
      return 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500';
    }

    if (name.contains('burger') || cuisine.contains('fast food')) {
      return 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500';
    }

    if (name.contains('cafe') || cuisine.contains('cafe')) {
      return 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=500';
    }

    if (name.contains('bake') || cuisine.contains('bakery')) {
      return 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500';
    }

    if (name.contains('sweet') || cuisine.contains('dessert')) {
      return 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500';
    }

    if (cuisine.contains('chinese')) {
      return 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=500';
    }

    if (cuisine.contains('gujarati')) {
      return 'https://images.unsplash.com/photo-1547592180-85f173990554?w=500';
    }

    if (cuisine.contains('continental')) {
      return 'https://images.unsplash.com/photo-1546549032-9571cd6b27df?w=500';
    }

    if (cuisine.contains('healthy') || name.contains('green leaf')) {
      return 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500';
    }

    return 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500';
  }

  Widget buildRestaurantCard(dynamic restaurant) {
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
            getRestaurantImage(restaurant),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 200,
                width: double.infinity,
                color: const Color(0xFFF3EEE9),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.restaurant,
                  size: 45,
                  color: Colors.grey,
                ),
              );
            },
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant['name']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  restaurant['cuisine_type']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  restaurant['address']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),

                const SizedBox(height: 18),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: terracotta,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RestaurantMenu(
                          restaurantId: restaurant['restaurant_id'].toString(),
                          restaurantName: restaurant['name'].toString(),
                          restaurantArea: selectedArea,
                        ),
                      ),
                    );
                  },
                  child: const Text('View Menu'),
                ),
              ],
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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

                  const SizedBox(height: 15),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 22,
                    runSpacing: 12,
                    children: [
                      navItem('Home', () {}),
                      navItem('My Orders', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyOrdersPage(),
                          ),
                        );
                      }),
                      navItem('My Cart', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CartPage(),
                          ),
                        );
                      }),
                      navItem('Logout', () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/',
                          (route) => false,
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),

            // Main dashboard content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section
                    Container(
                      width: double.infinity,
                      color: welcomeColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 40,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Chula Chalu!',
                            style: TextStyle(
                              color: headingColor,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            'Discover delicious food from restaurants near you.',
                            style: TextStyle(
                              color: Color(0xFF555555),
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 25),

                          const Text(
                            'Select Your Delivery Area:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 10),

                          SizedBox(
                            width: 260,
                            child: loadingAreas
                                ? const CircularProgressIndicator()
                                : DropdownButtonFormField<String>(
                                    initialValue: selectedAreaId,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFCCCCCC),
                                        ),
                                      ),
                                    ),
                                    hint: const Text('Choose Area'),
                                    items: areas.map((area) {
                                      return DropdownMenuItem<String>(
                                        value: area['area_id'].toString(),
                                        child: Text(
                                          area['area_name'].toString(),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: filterRestaurants,
                                  ),
                          ),
                        ],
                      ),
                    ),

                    // Restaurant section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 35,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Restaurants Near You',
                            style: TextStyle(
                              color: Color(0xFF333333),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 15),

                          if (errorMessage.isNotEmpty)
                            Text(
                              errorMessage,
                              style: const TextStyle(color: Color(0xFF777777)),
                            ),

                          if (selectedAreaId == null)
                            const Text(
                              'Please select your area to view restaurants.',
                              style: TextStyle(color: Color(0xFF777777)),
                            )
                          else ...[
                            Text(
                              'Showing restaurants in $selectedArea',
                              style: const TextStyle(color: Color(0xFF777777)),
                            ),

                            const SizedBox(height: 20),

                            if (loadingRestaurants)
                              const Center(child: CircularProgressIndicator())
                            else if (restaurants.isEmpty &&
                                errorMessage.isEmpty)
                              const Text(
                                'No restaurants available in this area.',
                                style: TextStyle(color: Color(0xFF777777)),
                              )
                            else
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final columns = constraints.maxWidth >= 750
                                      ? 2
                                      : 1;

                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: restaurants.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columns,
                                          crossAxisSpacing: 25,
                                          mainAxisSpacing: 25,
                                          mainAxisExtent: 390,
                                        ),
                                    itemBuilder: (context, index) {
                                      return buildRestaurantCard(
                                        restaurants[index],
                                      );
                                    },
                                  );
                                },
                              ),
                          ],
                        ],
                      ),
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

  Widget navItem(String title, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Text(title, style: const TextStyle(fontSize: 14)),
    );
  }
}
