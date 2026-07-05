import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/storage_provider.dart';

class MealsNotifier extends StateNotifier<List<Meal>> {
  MealsNotifier(this._prefs) : super(dummyMeals) {
    _loadUserMeals();
  }

  final SharedPreferences _prefs;
  static const _userMealsKey = 'user_meals';

  void _loadUserMeals() {
    final userMealsJson = _prefs.getStringList(_userMealsKey) ?? [];
    if (userMealsJson.isNotEmpty) {
      final userMeals = userMealsJson.map((jsonStr) {
        return Meal.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
      }).toList();
      state = [...dummyMeals, ...userMeals];
    }
  }

  void _saveUserMeals() {
    // Save only user-added meals (not dummy meals)
    final dummyIds = dummyMeals.map((m) => m.id).toSet();
    final userMeals = state.where((m) => !dummyIds.contains(m.id)).toList();
    final jsonList = userMeals.map((m) => jsonEncode(m.toJson())).toList();
    _prefs.setStringList(_userMealsKey, jsonList);
  }

  void addMeal(Meal meal) {
    state = [...state, meal];
    _saveUserMeals();
  }

  void removeMeal(String mealId) {
    state = state.where((m) => m.id != mealId).toList();
    _saveUserMeals();
  }
}

final mealprovider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MealsNotifier(prefs);
});