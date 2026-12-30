import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import 'egyptian_recipes.dart';

/// فئات الواجهة حسب نوع الوجبة: فطار، غدا، عشاء، وجبات خفيفة،
/// وحلويات ومشروبات — تعرض الوجبات المصرية المشهورة فقط.
/// ملف الوصفات الكبير (egyptian_recipes.dart) مخصص لاقتراحات الثلاجة.
const availableCategories = [
  Category(id: 'c1', title: 'فطار', color: Colors.amber, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/34/Foul_Medamas.jpg/960px-Foul_Medamas.jpg'),
  Category(id: 'c2', title: 'غدا', color: Colors.deepOrange, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e9/Egyptian_food_Koshary.jpg/960px-Egyptian_food_Koshary.jpg'),
  Category(id: 'c3', title: 'عشاء', color: Colors.indigo, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cd/%D8%B7%D8%A8%D9%82_%D8%B4%D9%83%D8%B4%D9%88%D9%83%D8%A9.JPG/960px-%D8%B7%D8%A8%D9%82_%D8%B4%D9%83%D8%B4%D9%88%D9%83%D8%A9.JPG'),
  Category(id: 'c4', title: 'وجبات خفيفة', color: Colors.green, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Sambusak_filled_with_bulgarit_cheese_and_pesto%2C_covered_with_za%27atar.jpg/960px-Sambusak_filled_with_bulgarit_cheese_and_pesto%2C_covered_with_za%27atar.jpg'),
  Category(id: 'c5', title: 'حلويات', color: Colors.pink, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Cheese_Soft_Konafah.jpg/960px-Cheese_Soft_Konafah.jpg'),
  Category(id: 'healthy', title: 'وجبات صحية', color: Colors.lightGreen, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/28/Salata_baladi.jpg/960px-Salata_baladi.jpg'),
  Category(id: 'bakery', title: 'مخبوزات', color: Colors.brown, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5c/Croissant-newspaper-and-tea.jpg/960px-Croissant-newspaper-and-tea.jpg'),
  Category(id: 'c6', title: 'مشروبات', color: Colors.teal, imageUrl: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9a/Glass_of_Mango_Juice.jpg/960px-Glass_of_Mango_Juice.jpg'),
];

/// الوجبات المشهورة المعروضة في التطبيق (من ملف الوصفات الكبير).
final List<Meal> dummyMeals =
    famousRecipes.map((recipe) => recipe.toMeal()).toList();

/// كل الوجبات الصحية المناسبة للأنظمة الغذائية من ملف الوصفات الكبير،
/// مرتبة من الأقل سعرات للأعلى.
final List<Meal> healthyMeals = (egyptianRecipes
        .where((recipe) => recipe.isHealthy)
        .map((recipe) => recipe.toMeal())
        .toList()
      ..sort((a, b) => a.caloriesPer100.compareTo(b.caloriesPer100)));

/// كل وصفات قسم المخبوزات من ملف الوصفات الكبير.
final List<Meal> bakeryMeals = egyptianRecipes
    .where((recipe) => recipe.isBakery)
    .map((recipe) => recipe.toMeal())
    .toList();
