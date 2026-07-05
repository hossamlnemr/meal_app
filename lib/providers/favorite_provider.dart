import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/meals_provider.dart';
import 'storage_provider.dart';

class FavoriteMealsNotifier extends StateNotifier<List<Meal>> {
  FavoriteMealsNotifier(this._prefs, this._allMeals) : super([]) {
    _loadFavorites();
  }

  final SharedPreferences _prefs;
  final List<Meal> _allMeals;

  void _loadFavorites() {
    final favIds = _prefs.getStringList('favoriteIds') ?? [];
    state = _allMeals.where((meal) => favIds.contains(meal.id)).toList();
  }

  void _saveFavorites() {
    final ids = state.map((meal) => meal.id).toList();
    _prefs.setStringList('favoriteIds', ids);
  }

  bool toggleMealFav(Meal meal) {
    final isExisting = state.any((m) => m.id == meal.id);

    if (isExisting) {
      state = state.where((element) => element.id != meal.id).toList();
      _saveFavorites();
      return false;
    } else {
      state = [...state, meal];
      _saveFavorites();
      return true;
    }
  }
}

final favoritemealprovider =
    StateNotifierProvider<FavoriteMealsNotifier, List<Meal>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final allMeals = ref.watch(mealprovider);
  return FavoriteMealsNotifier(prefs, allMeals);
});