import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({required this.mealId, Key? key}) : super(key: key);

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal> mealFuture;
  final ApiService apiService = ApiService();
  final favService = FavoritesService.instance;

  @override
  void initState() {
    super.initState();
    mealFuture = apiService.getMealDetail(widget.mealId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Meal>(
      future: mealFuture,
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
            appBar: AppBar(
              title: Text(meal.name, style: TextStyle(color: Colors.greenAccent)),
              actions: [
                IconButton(
                  icon: Icon(
                    favService.isFavorite(meal) ? Icons.favorite : Icons.favorite_border,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => setState(() {
                    if (favService.isFavorite(meal)) {
                      favService.removeFavorite(meal);
                    } else {
                      favService.addFavorite(meal);
                    }
                  }),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.network(meal.thumbnail, height: 200, fit: BoxFit.cover),
                  const SizedBox(height: 12),
                  Text('Ingredients', style: TextStyle(fontSize: 20, color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                  ...meal.ingredients.map((i) => Text(i, style: TextStyle(color: Colors.white))),
                  const SizedBox(height: 12),
                  Text('Instructions', style: TextStyle(fontSize: 20, color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                  Text(meal.instructions, style: TextStyle(color: Colors.white)),
                  if (meal.youtube.isNotEmpty)
                    TextButton(
                      onPressed: () async {
                        final url = Uri.parse(meal.youtube);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url);
                        }
                      },
                      child: Text('Watch on YouTube', style: TextStyle(color: Colors.greenAccent)),
                    ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}
