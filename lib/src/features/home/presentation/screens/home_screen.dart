import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_24/src/features/home/presentation/screens/restaurant_detail_screen.dart';
import 'package:flutter_application_24/src/shared/theme/app_theme.dart';
import 'package:flutter_application_24/src/features/profile/presentation/screens/profile_screen.dart';
import '../../../restaurants_data.dart';
import 'dart:developer';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Restaurant> _allRestaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  String? _selectedFoodType;
  Map<String, dynamic>? _profile;
  String? _avatarUrl;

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
    _fetchProfile();
    final session = Supabase.instance.client.auth.currentSession;
    log('Current session user email: ${session?.user.email}');
    _allRestaurants = elegantRestaurantsMerida;
    _filteredRestaurants = _allRestaurants;
  }

  Future<void> _fetchProfile() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      setState(() {
        _profile = data;
        _avatarUrl = _profile?['avatar_url'];
      });
    } catch (e) {
      if (mounted) {
        // Handle error, e.g., show a snackbar, but don't block UI
        log('Error fetching profile in HomeScreen: $e', name: 'HomeScreen');
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _showFoodTypeMenu() {
    final menuItems = ['Todos', ..._foodTypes];
    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        // Position the menu near the filter icon
        Rect.fromPoints(
          const Offset(20, kToolbarHeight + 60), // Arbitrary start point
          const Offset(20, kToolbarHeight + 60), // Arbitrary end point
        ),
        Offset.zero & MediaQuery.of(context).size, // Screen bounds
      ),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: CustomScrollView(
        slivers: [
                              SliverAppBar(
                                backgroundColor: theme.colorScheme.primary,
                                expandedHeight: 180.0, // Reduced height
                                floating: true, // Allows app bar to float in and out
                                pinned: true, // Stays visible at the top
                                actions: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const ProfileScreen()),
                                        );
                                      },
                                      child: CircleAvatar(
                                        radius: 22, // Slightly larger
                                        backgroundColor: Colors.white, // Contrasting background
                                        backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                                        child: _avatarUrl == null
                                            ? Icon(Icons.person, size: 28, color: theme.colorScheme.primary)
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                                flexibleSpace: FlexibleSpaceBar(
                                  background: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          theme.colorScheme.primary.withOpacity(0.9), // Slightly less opaque
                                          theme.colorScheme.primary,
                                        ],
                                      ),
                                    ),
                                    child: SafeArea(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            ClipOval(
                                              child: Image.asset(
                                                'assets/images/LogoFinal.png',
                                                height: 60, // Increased size for visibility
                                                width: 60,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(height: 15), // Spacing between logo and search field
                                            TextField(
                                              controller: _searchController,
                                              onChanged: _filterRestaurants,
                                              decoration: InputDecoration(
                                                hintText: 'Buscar restaurantes...',
                                                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                                                hintStyle: const TextStyle(color: Colors.white70),
                                                suffixIcon: _selectedFoodType != null
                                                    ? IconButton(
                                                        icon: const Icon(Icons.close, color: Colors.white),
                                                        onPressed: () {
                                                          setState(() {
                                                            _selectedFoodType = null;
                                                            _filterRestaurants(_searchController.text);
                                                          });
                                                        },
                                                      )
                                                    : null,
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(12.0),
                                                  borderSide: BorderSide.none,
                                                ),
                                                filled: true,
                                                fillColor: Colors.white.withOpacity(0.2),
                                              ),
                                              style: const TextStyle(color: Colors.white),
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
                                                  backgroundColor: Colors.white.withOpacity(0.8),
                                                  labelStyle: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final restaurant = _filteredRestaurants[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: RestaurantListItem(restaurant: restaurant),
                );
              },
              childCount: _filteredRestaurants.length,
            ),
          ),
        ],
      ),
    );
  }
}

class RestaurantListItem extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantListItem({super.key, required this.restaurant});

  // Helper to get image path, assuming a consistent naming convention
  String _getImageName(String name) {
    if (name == 'Teya Santa Lucía') return 'Teya Santa Lucia';
    if (name == 'Babe’s') return 'Babes';
    if (name == 'Pita Mediterránea') return 'Pita Mediterranea';
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String imagePath = 'assets/images/${_getImageName(restaurant.name)}.png';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RestaurantDetailScreen(restaurant: restaurant),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  imagePath,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: Center(
                        child: Icon(Icons.restaurant, size: 80, color: Colors.grey[600]),
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black.withOpacity(0.6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            restaurant.name,
                            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildRatingStars(restaurant.name == 'Teya Santa Lucía' ||
                                restaurant.name == 'Coyote Maya' ||
                                restaurant.name == 'Babe’s'
                            ? 4.5
                            : restaurant.name == 'Apoala' ||
                                    restaurant.name == 'Bistrola 57' ||
                                    restaurant.name == 'Pita Mediterránea'
                                ? 4.0
                                : 0.0, theme.colorScheme.secondary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.description,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: restaurant.foodTypes.map((type) => Chip(
                      label: Text(type),
                      backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                      labelStyle: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                      padding: EdgeInsets.zero,
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingStars(double rating, Color color) {
    List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      if (i <= rating) {
        stars.add(Icon(Icons.star, color: color, size: 18));
      } else if (i - rating < 1) {
        stars.add(Icon(Icons.star_half, color: color, size: 18));
      } else {
        stars.add(Icon(Icons.star_border, color: color, size: 18));
      }
    }
    return Row(children: stars);
  }
}