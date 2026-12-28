import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import 'egyptian_recipes.dart';

/// فئات الواجهة حسب نوع الوجبة: فطار، غدا، عشاء، وجبات خفيفة،
/// وحلويات ومشروبات — تعرض الوجبات المصرية المشهورة فقط.
/// ملف الوصفات الكبير (egyptian_recipes.dart) مخصص لاقتراحات الثلاجة.
const availableCategories = [
  Category(id: 'c1', title: 'فطار', color: Colors.amber),
  Category(id: 'c2', title: 'غدا', color: Colors.deepOrange),
  Category(id: 'c3', title: 'عشاء', color: Colors.indigo),
  Category(id: 'c4', title: 'وجبات خفيفة', color: Colors.green),
  Category(id: 'c5', title: 'حلويات', color: Colors.pink),
  Category(id: 'c6', title: 'مشروبات', color: Colors.teal),
];

/// الوجبات المشهورة المعروضة في التطبيق (من ملف الوصفات الكبير).
final List<Meal> dummyMeals =
    famousRecipes.map((recipe) => recipe.toMeal()).toList();
