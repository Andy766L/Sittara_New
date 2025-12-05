import 'package:flutter/material.dart';
import 'package:flutter_application_24/src/features/restaurants_data.dart'; // Importa el modelo Restaurant

class RestaurantDetailScreen extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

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
    final imagePath = 'assets/images/${_getImageName(restaurant.name)}.png';

    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        backgroundColor: theme.colorScheme.background,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.colorScheme.primary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(Icons.restaurant, size: 80, color: Colors.grey[600]),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              restaurant.name,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              restaurant.description,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.payments, color: theme.colorScheme.secondary, size: 20),
                const SizedBox(width: 5),
                Text(
                  'Rango de Precios: ${restaurant.priceRange}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.category, color: theme.colorScheme.secondary, size: 20),
                const SizedBox(width: 5),
                Text(
                  'Tipo de Cocina: ${restaurant.foodTypes.join(', ')}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Add more details here (e.g., location, hours, reviews)
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/reserva', arguments: {'restaurantName': restaurant.name});
              },
              child: const Text('Reservar Mesa'),
            ),
          ],
        ),
      ),
    );
  }
}