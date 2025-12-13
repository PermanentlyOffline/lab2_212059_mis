import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'meal_detail_screen.dart';
import '../widgets/meal_card.dart';

class RandomMealScreen extends StatefulWidget {
  @override
  _RandomMealScreenState createState() => _RandomMealScreenState();
}

class _RandomMealScreenState extends State<RandomMealScreen> {
  late Future<Meal> randomMeal;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    randomMeal = apiService.getRandomMeal();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Meal>(
      future: randomMeal,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
              appBar: AppBar(),
              body: Center(child: CircularProgressIndicator(color: Colors.greenAccent)));
        } else if (snapshot.hasError) {
          return Scaffold(
              appBar: AppBar(),
              body: Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.redAccent))));
        } else {
          final meal = snapshot.data!;
          return Scaffold(
            appBar: AppBar(title: Text('Random Meal', style: TextStyle(color: Colors.greenAccent))),
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: MealCard(
                meal: meal,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))),
              ),
            ),
          );
        }
      },
    );
  }
}
