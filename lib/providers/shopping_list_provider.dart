import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_provider.dart';

class ShoppingListNotifier extends StateNotifier<Map<String, bool>> {
  ShoppingListNotifier(this._prefs) : super({}) {
    _loadList();
  }

  final SharedPreferences _prefs;

  void _loadList() {
    final items = _prefs.getStringList('shopping_items') ?? [];
    final checked = _prefs.getStringList('shopping_checked') ?? [];
    final Map<String, bool> loaded = {};
    for (final item in items) {
      loaded[item] = checked.contains(item);
    }
    state = loaded;
  }

  void _saveList() {
    _prefs.setStringList('shopping_items', state.keys.toList());
    _prefs.setStringList(
      'shopping_checked',
      state.entries.where((e) => e.value).map((e) => e.key).toList(),
    );
  }

  void addItems(List<String> items) {
    final newState = Map<String, bool>.from(state);
    for (final item in items) {
      if (!newState.containsKey(item)) {
        newState[item] = false;
      }
    }
    state = newState;
    _saveList();
  }

  void toggleItem(String item) {
    if (state.containsKey(item)) {
      state = {...state, item: !state[item]!};
      _saveList();
    }
  }

  void removeItem(String item) {
    final newState = Map<String, bool>.from(state);
    newState.remove(item);
    state = newState;
    _saveList();
  }

  void clearAll() {
    state = {};
    _saveList();
  }

  void clearChecked() {
    final newState = Map<String, bool>.from(state);
    newState.removeWhere((key, value) => value);
    state = newState;
    _saveList();
  }
}

final shoppingListProvider =
    StateNotifierProvider<ShoppingListNotifier, Map<String, bool>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ShoppingListNotifier(prefs);
});
