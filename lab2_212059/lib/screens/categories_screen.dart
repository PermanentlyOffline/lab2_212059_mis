import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'random_meal_screen.dart';
import 'favorites_screen.dart';

class CategoriesScreen extends StatefulWidget {
  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> categories;
  final ApiService apiService = ApiService();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    categories = apiService.getCategories();
  }

  // Add test data to Firestore
  Future<void> addTestData() async {
    await FirebaseFirestore.instance.collection('test').add({
      'message': 'Hello Firebase!',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories', style: TextStyle(color: Colors.greenAccent)),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => FavoritesScreen())),
          ),
          IconButton(
            icon: Icon(Icons.shuffle),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => RandomMealScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              style: TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search, color: Colors.greenAccent),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                fillColor: Color(0xFFEFEFEF),
                filled: true,
              ),
              onChanged: (val) => setState(() => searchQuery = val),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(
                          color: Colors.greenAccent));
                } else if (snapshot.hasError) {
                  return Center(
                      child: Text('Error: ${snapshot.error}',
                          style: TextStyle(color: Colors.redAccent)));
                } else {
                  final filtered = snapshot.data!
                      .where((c) => c.name
                      .toLowerCase()
                      .contains(searchQuery.toLowerCase()))
                      .toList();
                  return ListView(
                    children: [
                      ...filtered.map((category) => CategoryCard(
                        category: category,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    MealsScreen(category: category.name))),
                      )),
                      Divider(),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Firestore Test Data',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('test')
                            .orderBy('timestamp', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(
                                child: CircularProgressIndicator(
                                    color: Colors.greenAccent));
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Center(child: Text('No Firestore data'));
                          }
                          final docs = snapshot.data!.docs;
                          return Column(
                            children: docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return ListTile(
                                title: Text(data['message'] ?? ''),
                                subtitle: Text(
                                  data['timestamp'] != null
                                      ? (data['timestamp'] as Timestamp)
                                      .toDate()
                                      .toString()
                                      : '',
                                  style: TextStyle(fontSize: 12),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addTestData,
        backgroundColor: Colors.greenAccent,
        child: Icon(Icons.send, color: Colors.black),
      ),
    );
  }
}
