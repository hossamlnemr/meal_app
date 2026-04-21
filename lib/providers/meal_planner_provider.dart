import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_provider.dart';

class MealPlannerNotifier extends StateNotifier<Map<String, Map<String, String?>>> {
  MealPlannerNotifier(this._prefs)
      : super({
          'Saturday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Sunday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Monday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Tuesday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Wednesday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Thursday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
          'Friday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
        }) {
    _loadPlan();
  }

  final SharedPreferences _prefs;

  void _loadPlan() {
    final data = _prefs.getString('meal_plan');
    if (data != null) {
      final Map<String, dynamic> decoded = json.decode(data);
      final Map<String, Map<String, String?>> plan = {};
      decoded.forEach((day, slots) {
        plan[day] = Map<String, String?>.from(slots as Map);
      });
      state = plan;
    }
  }

  void _savePlan() {
    _prefs.setString('meal_plan', json.encode(state));
  }

  void setMeal(String day, String slot, String? mealId) {
    final newState = Map<String, Map<String, String?>>.from(
      state.map((key, value) => MapEntry(key, Map<String, String?>.from(value))),
    );
    newState[day]![slot] = mealId;
    state = newState;
    _savePlan();
  }

  void clearDay(String day) {
    final newState = Map<String, Map<String, String?>>.from(
      state.map((key, value) => MapEntry(key, Map<String, String?>.from(value))),
    );
    newState[day] = {'Breakfast': null, 'Lunch': null, 'Dinner': null};
    state = newState;
    _savePlan();
  }

  void clearAll() {
    state = {
      'Saturday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Sunday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Monday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Tuesday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Wednesday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Thursday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
      'Friday': {'Breakfast': null, 'Lunch': null, 'Dinner': null},
    };
    _savePlan();
  }
}

final mealPlannerProvider = StateNotifierProvider<MealPlannerNotifier,
    Map<String, Map<String, String?>>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MealPlannerNotifier(prefs);
});
