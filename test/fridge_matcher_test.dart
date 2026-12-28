import 'package:flutter_test/flutter_test.dart';
import 'package:meal_app/data/egyptian_recipes.dart';
import 'package:meal_app/data/ingredient_synonyms.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/models/recipe.dart';
import 'package:meal_app/providers/fridge_provider.dart';

void main() {
  test('dataset is large and covers tiers and methods', () {
    expect(egyptianRecipes.length, greaterThan(150));
    expect(famousRecipes.length, lessThan(egyptianRecipes.length));
    expect(
      egyptianRecipes.map((r) => r.tier).toSet().length,
      3,
    );
    expect(
      egyptianRecipes.map((r) => r.method).toSet().length,
      5,
    );
    for (final recipe in egyptianRecipes) {
      expect(recipe.ingredients, isNotEmpty, reason: recipe.title);
      expect(recipe.steps.length, greaterThanOrEqualTo(4),
          reason: recipe.title);
    }
  });

  test('synonyms resolve to canonical ingredient', () {
    expect(canonicalIngredient('قوطة'), 'طماطم');
    expect(canonicalIngredient('توم'), 'ثوم');
    expect(canonicalIngredient('رز'), 'أرز');
  });

  test('full matches rank before missing-one matches', () {
    final suggestions = matchFridgeIngredients(
      ['قوطة', 'بيض', 'بصل', 'فلفل رومي', 'توم', 'زيت'],
    );
    expect(suggestions, isNotEmpty);
    expect(suggestions.first.missing, isEmpty);
    final missingCounts = suggestions.map((s) => s.missing.length).toList();
    final sorted = [...missingCounts]..sort();
    expect(missingCounts, sorted);
  });

  test('empty fridge gives no suggestions', () {
    expect(matchFridgeIngredients(const []), isEmpty);
  });

  test('spoken ingredients are extracted from a sentence', () {
    expect(
      parseSpokenIngredients('عندي طماطم وبيض وبصل وفلفل رومي وتوم'),
      containsAll(['طماطم', 'بيض', 'بصل', 'فلفل أخضر', 'ثوم']),
    );
    expect(parseSpokenIngredients('قوطة ورز وفرخة'),
        containsAll(['طماطم', 'أرز', 'فراخ']));
  });

  test('categories are meal types and every category has famous meals', () {
    expect(
      availableCategories.map((c) => c.title).toList(),
      ['فطار', 'غدا', 'عشاء', 'وجبات خفيفة', 'حلويات', 'مشروبات'],
    );
    for (final category in availableCategories) {
      expect(
        dummyMeals.where((m) => m.categories.contains(category.id)),
        isNotEmpty,
        reason: category.title,
      );
    }
    // لا تصنيف مطبخ أجنبي في الواجهة.
    for (final meal in dummyMeals) {
      expect(meal.categories,
          everyElement(isIn(availableCategories.map((c) => c.id))));
    }
    final foul = egyptianRecipes.firstWhere((r) => r.title.contains('فول مدمس'));
    expect(foul.mealTypes,
        containsAll([MealType.breakfast, MealType.dinner]));
  });
}
