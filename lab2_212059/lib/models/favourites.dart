import 'meal.dart';

class Favorites {
  // Singleton to manage favorite meals
  static final Favorites _instance = Favorites._internal();
  factory Favorites() => _instance;
  Favorites._internal();

  final List<Meal> _favorites = [];

  List<Meal> get items => _favorites;

  void add(Meal meal) {
    if (!_favorites.any((m) => m.id == meal.id)) {
      _favorites.add(meal);
    }
  }

  void remove(Meal meal) {
    _favorites.removeWhere((m) => m.id == meal.id);
  }

  bool isFavorite(Meal meal) {
    return _favorites.any((m) => m.id == meal.id);
  }
}
