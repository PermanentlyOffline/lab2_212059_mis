import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favMeals = FavoritesService.instance.favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Recipes', style: TextStyle(color: Colors.greenAccent))),
      body: favMeals.isEmpty
          ? const Center(child: Text('No favorites yet!', style: TextStyle(color: Colors.white, fontSize: 18)))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: favMeals.length,
        itemBuilder: (context, index) {
          final meal = favMeals[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MealCard(
              meal: meal,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))),
            ),
          );
        },
      ),
    );
  }
}
