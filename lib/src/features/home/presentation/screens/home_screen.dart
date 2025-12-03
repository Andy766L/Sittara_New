import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Import the ApoalaScreen
import 'package:flutter_application_24/src/features/home/presentation/screens/coyote_screen.dart'; // Import the CoyoteScreen
// Import the BabesScreen
import '../../../restaurants_data.dart';
import 'dart:developer'; // Import for log function

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Restaurant> _allRestaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  String? _selectedFoodType; // Para el tipo de comida seleccionado

  // Lista de todos los tipos de comida disponibles
  final List<String> _foodTypes = [
    'Yucateca',
    'Mexicana',
    'Contemporánea',
    'Bistró',
    'Internacional',
    'Italiana',
    'Francesa',
    'Asiática',
    'Tailandesa',
    'Noodles',
  ];

  @override
  void initState() {
    super.initState();
    // Session is valid, no check required
    final session = Supabase.instance.client.auth.currentSession;
    log('Current session user email: ${session?.user.email}');
    _allRestaurants = elegantRestaurantsMerida;
    _filteredRestaurants = _allRestaurants;
  }

  void _filterRestaurants(String query) {
    setState(() {
      _filteredRestaurants = _allRestaurants.where((restaurant) {
        final matchesQuery =
            restaurant.name.toLowerCase().contains(query.toLowerCase());
        final matchesFoodType = _selectedFoodType == null ||
            restaurant.foodTypes.contains(_selectedFoodType);
        return matchesQuery && matchesFoodType;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top section with gradient
          Container(
            height: MediaQuery.of(context).size.height *
                0.15, // Increased height to make it taller
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 138, 158, 141), Color(0xFFFFFFFF)],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
            child: SafeArea(
              // Removed const here to allow IconButton
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment
                      .spaceBetween, // Distribuye los elementos
                  children: [
                    IconButton(
                      padding: const EdgeInsets.all(20),
                      icon: const Icon(Icons.menu,
                          size: 30, color: Colors.black87),
                      onPressed: () {
                        Navigator.pushNamed(context, '/menu');
                      },
                    ),
                    const CircleAvatar(
                      radius: 25, // Reduced radius for top bar
                      backgroundColor: Colors.white,
                      backgroundImage:
                          AssetImage('assets/images/LogoFinal.png'),
                    ),
                    const SizedBox(
                        width:
                            60), // Añadir espacio para balancear, ya que el IconButton está a la izquierda
                  ],
                ),
              ),
            ),
          ),
          // Search bar and Food Type Filter
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      flex: 3,
                      child: TextField(
                        controller: _searchController,
                        onChanged: _filterRestaurants,
                        decoration: InputDecoration(
                          hintText: 'Buscar restaurantes...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () {
                        final menuItems = ['Todos', ..._foodTypes];
                        showMenu(
                          context: context,
                          position: RelativeRect.fromLTRB(
                              MediaQuery.of(context).size.width,
                              kToolbarHeight +
                                  40, // Adjust position to avoid overlap
                              0,
                              0),
                          items: menuItems.map((type) {
                            return PopupMenuItem<String>(
                              value: type,
                              child: Text(type),
                            );
                          }).toList(),
                        ).then((value) {
                          if (value != null) {
                            setState(() {
                              if (value == 'Todos') {
                                _selectedFoodType = null;
                              } else {
                                _selectedFoodType = value;
                              }
                              _filterRestaurants(_searchController.text);
                            });
                          }
                        });
                      },
                    ),
                  ],
                ),
                if (_selectedFoodType != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Chip(
                      label: Text(_selectedFoodType!),
                      onDeleted: () {
                        setState(() {
                          _selectedFoodType = null;
                          _filterRestaurants(_searchController.text);
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          // Remaining content on white background
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: _filteredRestaurants.map((restaurant) {
                  // Helper to get image path, assuming a consistent naming convention
                  // This is a simplification and should be improved if image names vary greatly
                  String getImageName(String name) {
                    if (name == 'Teya Santa Lucía') return 'Teya Santa Lucia';
                    if (name == 'Babe’s') return 'Babes';
                    if (name == 'Pita Mediterránea') return 'Pita Mediterranea';
                    return name;
                  }

                  String imagePath =
                      'assets/images/${getImageName(restaurant.name)}.png';

                  // Determine the navigation target based on restaurant name
                  void navigationAction() {
                    if (restaurant.name == 'Coyote Maya') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CoyoteScreen()),
                      );
                    } else {
                      Navigator.pushNamed(context, '/reserva',
                          arguments: {'restaurantName': restaurant.name});
                    }
                  }

                  return Column(
                    children: [
                      RestaurantCard(
                        imagePath: imagePath,
                        name: restaurant.name,
                        rating: restaurant.name == 'Teya Santa Lucía' ||
                                restaurant.name == 'Coyote Maya' ||
                                restaurant.name == 'Babe’s'
                            ? 4.5 // Original ratings from hardcoded list
                            : restaurant.name == 'Apoala' ||
                                    restaurant.name == 'Bistrola 57' ||
                                    restaurant.name == 'Pita Mediterránea'
                                ? 4.0 // Original ratings from hardcoded list
                                : 0.0, // Default if not found
                        onTap: navigationAction,
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RestaurantCard extends StatelessWidget {
  final String imagePath;
  final String name;
  final double rating;
  final VoidCallback? onTap; // New property

  const RestaurantCard({
    super.key,
    required this.imagePath,
    required this.name,
    required this.rating,
    this.onTap, // New property
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        // Wrapped with InkWell
        onTap: onTap, // Assign the onTap callback
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(2, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      imagePath,
                      width: double.infinity, // Fill available width
                      fit: BoxFit.fitWidth, // Scale proportionally to fit width
                    ),
                    Container(
                      color: Colors.black.withAlpha(102),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          Row(
                            children: List.generate(5, (index) {
                              double starValue = index + 1;
                              if (starValue <= rating) {
                                return const Icon(Icons.star,
                                    color: Colors.amber, size: 18);
                              } else if (starValue - rating < 1) {
                                return const Icon(Icons.star_half,
                                    color: Colors.amber, size: 18);
                              } else {
                                return const Icon(Icons.star_border,
                                    color: Colors.amber, size: 18);
                              }
                            }),
                          )
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
