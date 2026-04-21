import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'meals_provider.dart';
import 'storage_provider.dart';

enum Filter {
  gulten,
  lactoes,
  vegan,
  vegetarian,
}

class FilterMealsNotifier extends StateNotifier<Map<Filter, bool>> {
  FilterMealsNotifier(this._prefs)
      : super({
          Filter.gulten: false,
          Filter.lactoes: false,
          Filter.vegan: false,
          Filter.vegetarian: false,
        }) {
    _loadFilters();
  }

  final SharedPreferences _prefs;

  void _loadFilters() {
    state = {
      Filter.gulten: _prefs.getBool('filter_gulten') ?? false,
      Filter.lactoes: _prefs.getBool('filter_lactoes') ?? false,
      Filter.vegan: _prefs.getBool('filter_vegan') ?? false,
      Filter.vegetarian: _prefs.getBool('filter_vegetarian') ?? false,
    };
  }

  void _saveFilters() {
    _prefs.setBool('filter_gulten', state[Filter.gulten]!);
    _prefs.setBool('filter_lactoes', state[Filter.lactoes]!);
    _prefs.setBool('filter_vegan', state[Filter.vegan]!);
    _prefs.setBool('filter_vegetarian', state[Filter.vegetarian]!);
  }

  void setFilters(Map<Filter, bool> chosenfilter) {
    state = chosenfilter;
    _saveFilters();
  }

  void setFilter(Filter filter, bool isactive) {
    state = {...state, filter: isactive};
    _saveFilters();
  }
}

final filterprovider =
    StateNotifierProvider<FilterMealsNotifier, Map<Filter, bool>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return FilterMealsNotifier(prefs);
});

final filtermealprovider = Provider((ref) {
  final meals = ref.watch(mealprovider);
  final Map<Filter, bool> activfilters = ref.watch(filterprovider);

  return meals.where((meal) {
    if (activfilters[Filter.gulten]! && !meal.isGlutenFree) {
      return false;
    }
    if (activfilters[Filter.lactoes]! && !meal.isLactoseFree) {
      return false;
    }
    if (activfilters[Filter.vegan]! && !meal.isVegan) {
      return false;
    }
    if (activfilters[Filter.vegetarian]! && !meal.isVegetarian) {
      return false;
    }
    return true;
  }).toList();
});
