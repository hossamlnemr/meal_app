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
    if (categoryId == 'c8') return const [MealType.breakfast, MealType.snack];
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


  /// من قسم المخبوزات: وصفات القسم الجديد أو مخبوزات موجودة أصلًا.
  bool get isBakery {
    if (categoryId == 'c8') return true;
    const bakeryTitles = [
      'فطير مشلتت', 'بان كيك', 'كيكة برتقال', 'كيكة شوكولاتة',
      'سينابون', 'جلاش حلو', 'تشيز كيك', 'كريب حلو',
    ];
    return bakeryTitles.any(title.contains);
  }

  /// قيم غذائية تقريبية لكل 100 جرام (سعرات، بروتين، كربوهيدرات، دهون)
  /// محسوبة من طبيعة الطبق وطريقة طهيه — تقدير إرشادي لا قياس معملي.
  ({int calories, double protein, double carbs, double fat}) get nutrition {
    final t = title;
    bool has(List<String> words) => words.any(t.contains);
    ({int calories, double protein, double carbs, double fat}) v(
            int c, double p, double cb, double f) =>
        (calories: c, protein: p, carbs: cb, fat: f);
    // مخبوزات
    if (categoryId == 'c8' || isBakery) {
      if (has(['عيش بلدي'])) return v(260, 9, 52, 2);
      if (has(['بقسماط'])) return v(390, 11, 68, 8);
      if (has(['قرص'])) return v(330, 8, 50, 11);
      if (has(['مناقيش'])) return v(300, 7, 42, 12);
      if (has(['فطاير'])) return v(280, 10, 36, 10);
      if (has(['دوناتس'])) return v(420, 6, 50, 22);
      if (has(['براونيز'])) return v(430, 6, 52, 23);
      if (has(['كوكيز'])) return v(460, 6, 62, 21);
      if (has(['كرواسون بالشوكولاتة'])) return v(430, 7, 46, 24);
      if (has(['كرواسون'])) return v(405, 8, 45, 21);
      if (has(['مافن'])) return v(380, 7, 52, 16);
      if (has(['كيكة'])) return v(340, 6, 50, 13);
      return v(340, 7, 48, 13);
    }
    // حلويات
    if (categoryId == 'c5') {
      if (has(['سلطة فواكه'])) return v(70, 1, 17, 0.5);
      if (has(['رز بلبن', 'مهلبية', 'بليلة', 'عاشورة', 'شعيرية باللبن']))
        return v(140, 4, 24, 3);
      if (has(['أم علي', 'قرع عسل', 'بطاطا بالبشاميل', 'آيس كريم']))
        return v(220, 5, 30, 9);
      if (has(['كنافة', 'بسبوسة', 'جلاش حلو', 'قطايف', 'بلح الشام', 'زلابية']))
        return v(380, 6, 52, 16);
      if (has(['غريبة', 'كحك'])) return v(450, 6, 55, 23);
      return v(330, 6, 48, 13);
    }
    // مشروبات
    if (categoryId == 'c6') {
      if (has(['قهوة', 'شاي', 'كركديه'])) return v(15, 0.5, 3, 0);
      if (has(['ليمون بالنعناع', 'عرقسوس'])) return v(35, 0.5, 9, 0);
      if (has(['سحلب', 'كاكاو', 'سوبيا', 'دوم'])) return v(95, 3, 16, 2.5);
      if (has(['حمص الشام'])) return v(80, 4, 13, 1.5);
      if (has(['باللبن'])) return v(85, 3, 14, 2);
      return v(55, 1, 13, 0.5);
    }
    // سلطات ومقبلات خفيفة
    if (has(['سلطة بلدي', 'تبولة', 'فتوش', 'سلطة زبادي']))
      return v(50, 1.5, 7, 2);
    if (has(['سلطة طحينة', 'بابا غنوج', 'تومية'])) return v(180, 5, 10, 14);
    if (has(['كول سلو'])) return v(130, 1, 12, 9);
    if (has(['باذنجان مخلل'])) return v(70, 1.5, 8, 3.5);
    // شوربات
    if (has(['شوربة عدس'])) return v(95, 5, 15, 2);
    if (has(['شوربة خضار'])) return v(50, 2, 8, 1);
    if (has(['شوربة سي فود'])) return v(85, 9, 5, 3);
    if (has(['شوربة كريمة'])) return v(110, 3, 9, 7);
    if (has(['شوربة'])) return v(75, 3, 11, 2);
    // أير فراير
    if (method == CookingMethod.airFryer) {
      if (has(['بطاطس', 'بطاطا'])) return v(135, 2.5, 25, 3);
      if (has(['خضار', 'باذنجان'])) return v(80, 2, 10, 3.5);
      if (has(['حمص مقرمش'])) return v(190, 7, 24, 7);
      if (has(['سمك'])) return v(150, 21, 3, 6);
      if (has(['سمبوسك'])) return v(240, 7, 28, 11);
      if (has(['أجنحة'])) return v(210, 19, 1, 14);
      if (has(['ناجتس'])) return v(220, 15, 12, 12);
      if (has(['كفتة'])) return v(210, 19, 5, 13);
      if (has(['بانيه'])) return v(205, 22, 8, 9);
      return v(180, 25, 1, 8);
    }
    // مشويات
    if (method == CookingMethod.grill) {
      if (has(['كباب', 'ريش'])) return v(240, 24, 1, 15);
      if (has(['كفتة'])) return v(230, 20, 4, 15);
      return v(175, 26, 2, 7);
    }
    // مقليات وأكلات ثقيلة
    if (has(['بطاطس محمرة'])) return v(300, 3.5, 40, 15);
    if (has(['طعمية'])) return v(285, 9, 21, 18);
    if (has(['بانيه', 'ستربس', 'مقرمشة'])) return v(250, 19, 13, 13);
    if (has(['سمبوسك', 'كبيبة'])) return v(290, 8, 30, 15);
    if (has(['قرنبيط مقلي', 'جمبري مقلي', 'سبيط مقلي']))
      return v(210, 10, 14, 12);
    if (has(['سمك مقلي'])) return v(215, 20, 8, 11);
    if (has(['حواوشي'])) return v(285, 13, 28, 13);
    if (has(['برجر'])) return v(255, 15, 20, 13);
    if (has(['بيتزا'])) return v(265, 11, 33, 10);
    if (has(['سجق', 'بسطرمة'])) return v(300, 14, 6, 24);
    if (has(['فطير مشلتت'])) return v(340, 6, 42, 16);
    if (has(['عسل وطحينة', 'مربى وقشطة'])) return v(360, 7, 48, 15);
    // أطباق شعبية وخضار
    if (has(['فول'])) return v(135, 7.5, 18, 4);
    if (has(['بصارة'])) return v(120, 6, 17, 3.5);
    if (has(['شكشوكة', 'عجة'])) return v(115, 6, 6, 7.5);
    if (has(['جبنة قريش'])) return v(110, 11, 4, 5);
    if (has(['شوفان'])) return v(120, 4.5, 19, 3);
    if (has(['زبادي بالعسل'])) return v(130, 5, 16, 5);
    if (has(['بيض بال', 'بيض أومليت', 'مهروسة بالبيض'])) return v(165, 11, 3, 12);
    if (has(['ملوخية'])) return v(75, 4.5, 6, 4);
    if (has(['سبانخ', 'بامية', 'فاصوليا', 'لوبيا', 'بسلة', 'قلقاس']))
      return v(95, 4, 13, 3);
    if (has(['مسقعة'])) return v(145, 3.5, 11, 10);
    if (has(['كشري'])) return v(165, 5, 29, 3.5);
    if (has(['حمام محشي'])) return v(240, 20, 8, 14);
    if (has(['بطاطس بالجبنة'])) return v(195, 6, 20, 10.5);
    if (has(['محشي', 'ورق عنب'])) return v(145, 3.5, 21, 5);
    if (has(['ممبار', 'كوارع'])) return v(230, 12, 14, 14);
    if (has(['كفتة أرز'])) return v(210, 12, 16, 11);
    if (has(['تورلي'])) return v(110, 3, 14, 4);
    if (has(['فتة'])) return v(195, 9, 24, 7);
    if (has(['ساندويتش'])) return v(235, 13, 26, 8);
    if (has(['كبدة'])) return v(175, 22, 5, 7);
    if (has(['شاورما'])) return v(225, 16, 18, 9);
    if (has(['كريب'])) return v(240, 10, 26, 10);
    if (has(['مكرونة بشاميل', 'نجرسكو', 'لازانيا', 'طاجن مكرونة']))
      return v(215, 10, 24, 9);
    if (has(['مكرونة', 'باستا'])) return v(185, 7, 30, 4.5);
    if (has(['أرز', 'رز'])) return v(175, 3.5, 32, 3.5);
    if (has(['بطاطس'])) return v(130, 2.5, 22, 3.5);
    if (has(['فراخ', 'دجاج'])) return v(185, 24, 2, 9);
    if (has(['لحمة', 'لحم', 'كفتة'])) return v(220, 22, 3, 13);
    if (has(['سمك', 'جمبري'])) return v(160, 21, 2, 7);
    if (has(['رقاق', 'جلاش'])) return v(270, 10, 28, 13);
    if (has(['بشاميل', 'كريمة', 'ستروجانوف'])) return v(200, 9, 14, 12);
    if (has(['حمام', 'بط'])) return v(240, 20, 8, 14);
    if (has(['ساندويتش', 'توست', 'كورن فليكس', 'بان كيك']))
      return v(230, 8, 32, 8);
    // افتراضي حسب طريقة الطهي
    return switch (method) {
      CookingMethod.oven => v(190, 10, 16, 9),
      CookingMethod.noCook => v(150, 6, 16, 7),
      _ => v(165, 8, 18, 7),
    };
  }

  /// مناسبة للأنظمة الغذائية: سعرات ودهون معتدلة، غير مقلية،
  /// وليست حلويات أو مشروبات محلاة.
  bool get isHealthy {
    if (categoryId == 'c5' || categoryId == 'c6' || categoryId == 'c8') return false;
    final n = nutrition;
    if (n.calories > 200 || n.fat > 10) return false;
    final t = title;
    const heavy = [
      'مقلي', 'محمرة', 'محمر', 'بانيه', 'سمبوسك', 'طعمية', 'حواوشي',
      'برجر', 'بيتزا', 'سجق', 'كبيبة', 'ممبار', 'كوارع', 'فطير',
      'بشاميل', 'كريمة', 'ستروجانوف', 'رقاق', 'جلاش', 'كريب',
      'لازانيا', 'نجرسكو', 'مقرمشة', 'ستربس', 'بسطرمة', 'وايت صوص',
      'ساندويتش', 'أجنحة', 'ناجتس',
    ];
    if (heavy.any(t.contains)) return false;
    // بروتين كويس، أو طبق خفيف السعرات أصلًا (خضار/شوربة/سلطة).
    return n.protein >= 6 || n.calories <= 160;
  }

  Meal toMeal() {
    return Meal(
      id: id,
      categories: [
        ...mealTypes.map((m) => m.categoryId),
        if (isHealthy) 'healthy',
        if (isBakery) 'bakery',
      ],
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
      caloriesPer100: nutrition.calories,
      proteinPer100: nutrition.protein,
      carbsPer100: nutrition.carbs,
      fatPer100: nutrition.fat,
      isHealthy: isHealthy,
    );
  }
}
