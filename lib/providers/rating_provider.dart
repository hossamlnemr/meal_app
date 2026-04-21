import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_provider.dart';

class RatingNotifier extends StateNotifier<Map<String, double>> {
  RatingNotifier(this._prefs) : super({}) {
    _loadRatings();
  }

  final SharedPreferences _prefs;

  void _loadRatings() {
    final keys = _prefs.getKeys().where((k) => k.startsWith('rating_'));
    final Map<String, double> loaded = {};
    for (final key in keys) {
      final mealId = key.replaceFirst('rating_', '');
      loaded[mealId] = _prefs.getDouble(key) ?? 0;
    }
    state = loaded;
  }

  void setRating(String mealId, double rating) {
    state = {...state, mealId: rating};
    _prefs.setDouble('rating_$mealId', rating);
  }

  double getRating(String mealId) {
    return state[mealId] ?? 0;
  }
}

final ratingProvider =
    StateNotifierProvider<RatingNotifier, Map<String, double>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return RatingNotifier(prefs);
});
