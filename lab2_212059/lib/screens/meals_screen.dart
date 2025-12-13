import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;
  const MealsScreen({required this.category, Key? key}) : super(key: key);

  @override
  _MealsScreenState createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> meals;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    meals = apiService.getMealsByCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category, style: TextStyle(color: Colors.greenAccent)),
      ),
      body: FutureBuilder<List<Meal>>(
        future: meals,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.greenAccent));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.redAccent)));
          } else {
            final mealList = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: mealList.length,
              itemBuilder: (context, index) {
                final meal = mealList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MealCard(
                    meal: meal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id)),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
