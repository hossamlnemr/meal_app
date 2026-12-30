import 'dart:convert';

enum Complexity {
  simple,
  challenging,
  hard,
}

enum Affordability {
  affordable,
  pricey,
  luxurious,
}

class Meal {
  const Meal({
    required this.id,
    required this.categories,
    required this.title,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.duration,
    required this.complexity,
    required this.affordability,
    required this.isGlutenFree,
    required this.isLactoseFree,
    required this.isVegan,
    required this.isVegetarian,
    this.caloriesPer100 = 0,
    this.proteinPer100 = 0,
    this.carbsPer100 = 0,
    this.fatPer100 = 0,
    this.isHealthy = false,
  });

  final String id;
  final List<String> categories;
  final String title;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final int duration;
  final Complexity complexity;
  final Affordability affordability;
  final bool isGlutenFree;
  final bool isLactoseFree;
  final bool isVegan;
  final bool isVegetarian;

  /// قيم غذائية تقريبية لكل 100 جرام.
  final int caloriesPer100;
  final double proteinPer100;
  final double carbsPer100;
  final double fatPer100;

  /// مناسبة للأنظمة الغذائية (قليلة السعرات نسبيًا وغير مقلية).
  final bool isHealthy;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categories': categories,
      'title': title,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'steps': steps,
      'duration': duration,
      'complexity': complexity.index,
      'affordability': affordability.index,
      'isGlutenFree': isGlutenFree,
      'isLactoseFree': isLactoseFree,
      'isVegan': isVegan,
      'isVegetarian': isVegetarian,
      'caloriesPer100': caloriesPer100,
      'proteinPer100': proteinPer100,
      'carbsPer100': carbsPer100,
      'fatPer100': fatPer100,
      'isHealthy': isHealthy,
    };
  }

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] as String,
      categories: List<String>.from(json['categories']),
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      ingredients: List<String>.from(json['ingredients']),
      steps: List<String>.from(json['steps']),
      duration: json['duration'] as int,
      complexity: Complexity.values[json['complexity'] as int],
      affordability: Affordability.values[json['affordability'] as int],
      isGlutenFree: json['isGlutenFree'] as bool,
      isLactoseFree: json['isLactoseFree'] as bool,
      isVegan: json['isVegan'] as bool,
      isVegetarian: json['isVegetarian'] as bool,
      caloriesPer100: (json['caloriesPer100'] as num?)?.toInt() ?? 0,
      proteinPer100: (json['proteinPer100'] as num?)?.toDouble() ?? 0,
      carbsPer100: (json['carbsPer100'] as num?)?.toDouble() ?? 0,
      fatPer100: (json['fatPer100'] as num?)?.toDouble() ?? 0,
      isHealthy: json['isHealthy'] as bool? ?? false,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Meal.fromJsonString(String jsonString) {
    return Meal.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}
