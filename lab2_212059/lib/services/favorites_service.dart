import '../models/meal.dart';

class FavoritesService {
  FavoritesService._internal();

  static final FavoritesService instance = FavoritesService._internal();

  final List<Meal> _favorites = [];

  List<Meal> get favorites => _favorites;

  bool isFavorite(Meal meal) {
    return _favorites.any((m) => m.id == meal.id);
  }

  void addFavorite(Meal meal) {
    if (!isFavorite(meal)) _favorites.add(meal);
  }

  void removeFavorite(Meal meal) {
    _favorites.removeWhere((m) => m.id == meal.id);
  }
}
