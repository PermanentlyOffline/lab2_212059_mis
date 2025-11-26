import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({Key? key, required this.mealId}) : super(key: key);

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal> meal;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    meal = apiService.getMealDetail(widget.mealId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Detail')),
      body: FutureBuilder<Meal>(
        future: meal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final m = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(m.thumbnail),
                  const SizedBox(height: 8),
                  Text(
                    m.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Ingredients:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...m.ingredients.map((i) => Text(i)).toList(),
                  const SizedBox(height: 8),
                  const Text('Instructions:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(m.instructions),
                  const SizedBox(height: 8),
                  if (m.youtube.isNotEmpty)
                    ElevatedButton(
                      onPressed: () async {
                        if (await canLaunch(m.youtube)) {
                          await launch(m.youtube);
                        }
                      },
                      child: const Text('Watch on YouTube'),
                    ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
