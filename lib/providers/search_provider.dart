import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/models/meal.dart';
import 'meals_provider.dart';

class SearchNotifier extends StateNotifier<String> {
  SearchNotifier() : super('');

  void setQuery(String query) {
    state = query;
  }

  void clear() {
    state = '';
  }
}

final searchQueryProvider =
    StateNotifierProvider<SearchNotifier, String>((ref) {
  return SearchNotifier();
});

final searchResultsProvider = Provider<List<Meal>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final meals = ref.watch(mealprovider);

  if (query.isEmpty) return [];

  return meals.where((meal) {
    final titleMatch = meal.title.toLowerCase().contains(query);
    final ingredientMatch =
        meal.ingredients.any((i) => i.toLowerCase().contains(query));
    return titleMatch || ingredientMatch;
  }).toList();
});
