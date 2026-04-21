import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/models/meal.dart';

class MealsNotifier extends StateNotifier<List<Meal>> {
  MealsNotifier() : super(dummyMeals);

  void addMeal(Meal meal) {
    state = [...state, meal];
  }

  void removeMeal(String mealId) {
    state = state.where((m) => m.id != mealId).toList();
  }
}

final mealprovider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  return MealsNotifier();
});