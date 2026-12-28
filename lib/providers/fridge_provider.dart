import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/egyptian_recipes.dart';
import '../data/ingredient_synonyms.dart';
import '../models/recipe.dart';

/// نتيجة مطابقة وصفة مع مكونات الثلاجة.
class FridgeSuggestion {
  const FridgeSuggestion({
    required this.recipe,
    required this.available,
    required this.missing,
  });

  final Recipe recipe;

  /// مكونات أساسية متوفرة (أو لها بديل متوفر).
  final List<RecipeIngredient> available;

  /// مكونات أساسية ناقصة.
  final List<RecipeIngredient> missing;

  double get matchRatio => recipe.requiredIngredients.isEmpty
      ? 1
      : available.length / recipe.requiredIngredients.length;
}

/// مطابقة محلية بالكامل: ترتّب كل وصفات الملف الكبير حسب
/// اكتمال المكونات — الكاملة أولًا، ثم الناقصها مكون واحد، وهكذا.
/// تُراعى المرادفات الشعبية (قوطة = طماطم) وبدائل المكونات،
/// والمكونات الاختيارية لا تُحسب في النقص.
List<FridgeSuggestion> matchFridgeIngredients(
  Iterable<String> fridgeItems, {
  List<Recipe> recipes = egyptianRecipes,
}) {
  final fridge = fridgeItems.map(canonicalIngredient).toSet();
  if (fridge.isEmpty) return const [];

  bool has(String name) =>
      fridge.contains(canonicalIngredient(name)) ||
      fridge.contains(normalizeIngredient(name));

  final suggestions = <FridgeSuggestion>[];
  for (final recipe in recipes) {
    final available = <RecipeIngredient>[];
    final missing = <RecipeIngredient>[];
    for (final ingredient in recipe.requiredIngredients) {
      final ok = has(ingredient.name) ||
          ingredient.substitutes.any(has);
      (ok ? available : missing).add(ingredient);
    }
    // لا نقترح وصفة لا يتوفر منها أي مكون أساسي.
    if (available.isEmpty) continue;
    suggestions.add(FridgeSuggestion(
      recipe: recipe,
      available: available,
      missing: missing,
    ));
  }

  suggestions.sort((a, b) {
    final byMissing = a.missing.length.compareTo(b.missing.length);
    if (byMissing != 0) return byMissing;
    final byRatio = b.matchRatio.compareTo(a.matchRatio);
    if (byRatio != 0) return byRatio;
    return a.recipe.durationMinutes.compareTo(b.recipe.durationMinutes);
  });
  return suggestions;
}

/// حالة منظم الثلاجة: المكونات التي أدخلها المستخدم.
class FridgeNotifier extends StateNotifier<List<String>> {
  FridgeNotifier() : super(const []);

  void addIngredient(String raw) {
    // يقبل إدخال عدة مكونات مفصولة بفاصلة أو سطر جديد.
    final items = raw
        .split(RegExp(r'[،,\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .map(canonicalIngredient);
    final next = [...state];
    for (final item in items) {
      if (!next.contains(item)) next.add(item);
    }
    state = next;
  }

  /// إضافة مكونات منطوقة بالمايك: "عندي طماطم وبيض وبصل".
  /// تُستخرج المكونات المعروفة ومرادفاتها من الجملة كلها.
  void addSpokenIngredients(String spoken) {
    final known = <String>{
      for (final recipe in egyptianRecipes)
        for (final ingredient in recipe.ingredients) ingredient.name,
    };
    final items = parseSpokenIngredients(spoken, knownIngredients: known);
    final next = [...state];
    for (final item in items) {
      if (!next.contains(item)) next.add(item);
    }
    state = next;
  }

  void removeIngredient(String item) {
    state = state.where((i) => i != item).toList();
  }

  void clear() => state = const [];
}

final fridgeProvider =
    StateNotifierProvider<FridgeNotifier, List<String>>((ref) {
  return FridgeNotifier();
});

/// الاقتراحات المرتبة بناءً على مكونات الثلاجة الحالية.
final fridgeSuggestionsProvider = Provider<List<FridgeSuggestion>>((ref) {
  final items = ref.watch(fridgeProvider);
  return matchFridgeIngredients(items);
});

/// كل أسماء المكونات المعروفة (لاقتراحات الإكمال أثناء الكتابة).
final knownIngredientsProvider = Provider<List<String>>((ref) {
  final names = <String>{
    for (final recipe in egyptianRecipes)
      for (final ingredient in recipe.ingredients) ingredient.name,
    ...ingredientSynonyms.keys,
  }.toList()
    ..sort();
  return names;
});
