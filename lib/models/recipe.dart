import 'meal.dart';


/// نوع الوجبة — التصنيف الأساسي داخل التطبيق بدل تصنيف المطبخ
/// (إيطالي/فرنسي...): فطار، غدا، عشاء، وجبات خفيفة،
/// مع حلويات ومشروبات كفئتين إضافيتين.
enum MealType { breakfast, lunch, dinner, snack, dessert, drink }

extension MealTypeLabel on MealType {
  String labelFor(String locale) => locale == 'en'
      ? switch (this) {
          MealType.breakfast => 'Breakfast',
          MealType.lunch => 'Lunch',
          MealType.dinner => 'Dinner',
          MealType.snack => 'Snacks',
          MealType.dessert => 'Desserts',
          MealType.drink => 'Drinks',
        }
      : label;

  String get label => switch (this) {
        MealType.breakfast => 'فطار',
        MealType.lunch => 'غدا',
        MealType.dinner => 'عشاء',
        MealType.snack => 'وجبات خفيفة',
        MealType.dessert => 'حلويات',
        MealType.drink => 'مشروبات',
      };

  /// معرف فئة الواجهة المقابل في availableCategories.
  String get categoryId => switch (this) {
        MealType.breakfast => 'c1',
        MealType.lunch => 'c2',
        MealType.dinner => 'c3',
        MealType.snack => 'c4',
        MealType.dessert => 'c5',
        MealType.drink => 'c6',
      };
}

/// مستوى تكلفة الوصفة — يخاطب كل فئات المجتمع.
enum RecipeTier { economic, daily, occasion }

extension RecipeTierLabel on RecipeTier {
  String labelFor(String locale) => locale == 'en'
      ? switch (this) {
          RecipeTier.economic => 'Budget',
          RecipeTier.daily => 'Everyday',
          RecipeTier.occasion => 'Occasions',
        }
      : label;

  String get label => switch (this) {
        RecipeTier.economic => 'اقتصادي',
        RecipeTier.daily => 'يومي',
        RecipeTier.occasion => 'عزومات ومناسبات',
      };
}

/// طريقة الطهي — بوتجاز، فرن، أير فراير، شواية، أو بدون طبخ.
enum CookingMethod { stovetop, oven, airFryer, grill, noCook }

extension CookingMethodLabel on CookingMethod {
  String labelFor(String locale) => locale == 'en'
      ? switch (this) {
          CookingMethod.stovetop => 'Stovetop',
          CookingMethod.oven => 'Oven',
          CookingMethod.airFryer => 'Air fryer',
          CookingMethod.grill => 'Grill',
          CookingMethod.noCook => 'No cooking',
        }
      : label;

  String get label => switch (this) {
        CookingMethod.stovetop => 'بوتجاز',
        CookingMethod.oven => 'فرن',
        CookingMethod.airFryer => 'أير فراير',
        CookingMethod.grill => 'شواية / جريل',
        CookingMethod.noCook => 'بدون طبخ',
      };
}

class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    required this.quantity,
    this.substitutes = const [],
    this.optional = false,
  });

  /// الاسم الأساسي للمكون (يُستخدم في مطابقة الثلاجة).
  final String name;

  /// الكمية بالمقادير، مثال: "2 كوب".
  final String quantity;

  /// بدائل ممكنة لو المكون مش موجود.
  final List<String> substitutes;

  /// مكون اختياري لا يمنع اقتراح الوصفة.
  final bool optional;
}

/// وصفة كاملة في ملف البيانات المحلي الكبير.
/// الواجهة تعرض المشهور فقط ([isFamous])، وباقي الوصفات
/// تُستخدم في اقتراحات منظم الثلاجة.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.category,
    required this.tier,
    required this.method,
    required this.durationMinutes,
    required this.ingredients,
    required this.steps,
    this.isFamous = false,
    this.imageUrl = '',
    this.isVegetarian = false,
    this.isVegan = false,
  });

  final String id;
  final String title;

  /// قسم الوصفة في ملف البيانات (شعبي/رئيسية/مطاعم...) —
  /// داخلي فقط؛ تصنيف الواجهة يكون بنوع الوجبة [mealTypes].
  final String categoryId;
  final String category;
  final RecipeTier tier;
  final CookingMethod method;
  final int durationMinutes;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final bool isFamous;
  final String imageUrl;
  final bool isVegetarian;
  final bool isVegan;


  /// أنواع الوجبات المناسبة لهذه الوصفة (فطار/غدا/عشاء/خفيفة...).
  /// تُشتق من قسم الوصفة في ملف البيانات واسمها، فتظهر الوصفة
  /// الواحدة في أكثر من نوع لو تنفع (فول: فطار وعشاء مثلًا).
  List<MealType> get mealTypes {
    final t = title;
    bool has(List<String> words) => words.any(t.contains);
    // حلويات ومشروبات من قسمها الأصلي في ملف البيانات.
    if (categoryId == 'c5') return const [MealType.dessert, MealType.snack];
    if (categoryId == 'c6') return const [MealType.drink, MealType.snack];
    // قسم فطار وعشا.
    if (categoryId == 'c3') {
      return const [MealType.breakfast, MealType.dinner];
    }
    if (has(['كريب حلو'])) {
      return const [MealType.dessert, MealType.snack];
    }
    // وجبات خفيفة: سلطات ومقبلات وسناكس.
    if (has([
      'سلطة', 'بابا غنوج', 'تومية', 'كول سلو', 'تبولة', 'فتوش',
      'سمبوسك', 'كبيبة', 'بطاطس محمرة', 'بطاطس أير فراير',
      'بطاطس بالجبنة', 'حمص مقرمش', 'ناجتس', 'أجنحة',
      'باذنجان مخلل', 'قرنبيط مقلي', 'بطاطا أير فراير',
      'خضار مشكل أير فراير', 'باذنجان أير فراير',
    ])) {
      return const [MealType.snack, MealType.dinner];
    }
    // فطار وعشاء شعبي.
    if (has(['فول', 'طعمية', 'شكشوكة', 'عجة', 'بصارة'])) {
      return const [MealType.breakfast, MealType.dinner];
    }
    // أكل ينفع غدا وعشاء.
    if (has([
      'حواوشي', 'كبدة', 'سجق', 'مسقعة', 'برجر', 'بيتزا', 'شاورما',
      'كريب', 'ساندويتش', 'شوربة', 'بانيه', 'فراخ أير فراير',
      'سمك أير فراير', 'كفتة أير فراير',
    ])) {
      return const [MealType.lunch, MealType.dinner];
    }
    // الباقي أطباق غدا أساسًا.
    return const [MealType.lunch];
  }

  /// تسمية أنواع الوجبات كنص، مثال: "فطار • عشاء".
  String get mealTypeLabel => mealTypes.map((m) => m.label).join(' • ');

  String mealTypeLabelFor(String locale) =>
      mealTypes.map((m) => m.labelFor(locale)).join(' • ');

  /// المكونات الأساسية المطلوبة للمطابقة (بدون الاختياري).
  List<RecipeIngredient> get requiredIngredients =>
      ingredients.where((i) => !i.optional).toList();

  Meal toMeal() {
    return Meal(
      id: id,
      categories: mealTypes.map((m) => m.categoryId).toList(),
      title: title,
      imageUrl: imageUrl,
      ingredients: [
        for (final i in ingredients) '${i.name}: ${i.quantity}',
        'نوع الوجبة: $mealTypeLabel',
        'طريقة الطهي: ${method.label} — ${tier.label}',
      ],
      steps: steps,
      duration: durationMinutes,
      complexity: durationMinutes <= 30
          ? Complexity.simple
          : durationMinutes <= 75
              ? Complexity.challenging
              : Complexity.hard,
      affordability: switch (tier) {
        RecipeTier.economic => Affordability.affordable,
        RecipeTier.daily => Affordability.pricey,
        RecipeTier.occasion => Affordability.luxurious,
      },
      isGlutenFree: false,
      isLactoseFree: isVegan,
      isVegan: isVegan,
      isVegetarian: isVegetarian || isVegan,
    );
  }
}
