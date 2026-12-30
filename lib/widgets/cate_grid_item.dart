import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/screens/meals_screen.dart';
import '../models/category.dart';

class CategoryGridItem extends ConsumerWidget {
  const CategoryGridItem(
      {super.key, required this.category, required this.availableMeals});
  final Category category;
  final List<Meal> availableMeals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // قسم الوجبات الصحية يعرض كل الوصفات الصحية من الملف الكبير،
    // وباقي الأقسام تعرض المشهور فقط.
    final filteredMeals = category.id == 'healthy'
        ? healthyMeals
        : category.id == 'bakery'
            ? bakeryMeals
            : availableMeals
                .where((meal) => meal.categories.contains(category.id))
                .toList();

    return InkWell(
      splashColor: Theme.of(context).primaryColor,
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => MealsScreen(
              title: categoryTitle(category.id, ref.watch(localeProvider)),
              meals: filteredMeals,
            ),
          ),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          // حجم الخط يتكيف مع عرض المربع على أي جهاز.
          final titleSize = (constraints.maxWidth * 0.13).clamp(17.0, 30.0);
          final countSize = (constraints.maxWidth * 0.075).clamp(12.0, 18.0);
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // خلفية صورة مناسبة لنوع الوجبة، مع لون الفئة كبديل
                // أثناء التحميل أو عند فشل الصورة.
                if (category.imageUrl.isNotEmpty)
                  // تشويش خفيف على الصورة عشان الكلام يبرز.
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 1.6, sigmaY: 1.6),
                    child: Transform.scale(
                      scale: 1.06,
                      child: Image.network(
                        category.imageUrl,
                        fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : Container(color: category.color),
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: category.color),
                      ),
                    ),
                  )
                else
                  Container(color: category.color),
                // تدرج غامق بلون الفئة عشان الكلام يفضل واضح
                // فوق الصورة على أي مقاس شاشة.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.72),
                        category.color.withOpacity(0.38),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryTitle(category.id, ref.watch(localeProvider)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${filteredMeals.length} ${tr('x_meals', ref)}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: countSize,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
