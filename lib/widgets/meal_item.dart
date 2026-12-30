import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/locale_provider.dart';

class MealItem extends StatelessWidget {
  const MealItem({super.key, required this.meal, required this.selectedit, this.rating, this.locale = 'ar'});
  final Meal meal;
  final double? rating;
  final String locale;

  String get complexityText {
    switch (meal.complexity) {
      case Complexity.simple:
        return trWithLocale('simple', locale);
      case Complexity.challenging:
        return trWithLocale('challenging', locale);
      case Complexity.hard:
        return trWithLocale('hard', locale);
    }
  }

  String get affordabilityText {
    switch (meal.affordability) {
      case Affordability.affordable:
        return trWithLocale('affordable', locale);
      case Affordability.pricey:
        return trWithLocale('pricey', locale);
      case Affordability.luxurious:
        return trWithLocale('luxurious', locale);
    }
  }

  final Function(Meal meal) selectedit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.hardEdge,
      elevation: 4,
      child: InkWell(
        onTap: () => selectedit(meal),
        child: Stack(
          children: [
            Hero(
              tag: meal.id,
              child: CachedNetworkImage(
                imageUrl: meal.imageUrl,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SizedBox(
                  height: 250,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => const SizedBox(
                  height: 250,
                  child: Center(child: Icon(Icons.error, size: 40)),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 44),
                color: Colors.black54,
                child: Column(
                  children: [
                    Text(
                      meal.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (meal.caloriesPer100 > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          children: [
                            Text(
                              '${meal.caloriesPer100} ${trWithLocale('kcal', locale)} / ${trWithLocale('per_100g', locale)}',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${trWithLocale('protein', locale)} ${meal.proteinPer100.toStringAsFixed(meal.proteinPer100 % 1 == 0 ? 0 : 1)} ${trWithLocale('gram', locale)}',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            if (meal.isHealthy)
                              Text(
                                trWithLocale('healthy_badge', locale),
                                style: const TextStyle(color: Colors.lightGreenAccent, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                          ],
                        ),
                      ),
                    if (rating != null && rating! > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return Icon(
                              index < rating! ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 16,
                            );
                          }),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.schedule, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${meal.duration} ${trWithLocale('min', locale)}',
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.work, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              complexityText,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.attach_money, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              affordabilityText,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
