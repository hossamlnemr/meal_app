import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/favorite_provider.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/rating_provider.dart';
import 'package:meal_app/providers/shopping_list_provider.dart';
import 'package:meal_app/widgets/rating_bar.dart';

class MealDetail extends ConsumerWidget {
  const MealDetail({super.key, required this.meal});
  final Meal meal;

  void _shareMeal(String locale) {
    final text = '''
🍽️ ${meal.title}

⏱️ ${trWithLocale('duration_min', locale)}: ${meal.duration} ${trWithLocale('min', locale)}

📝 ${trWithLocale('ingredients', locale)}:
${meal.ingredients.map((i) => '• $i').join('\n')}

👨‍🍳 ${trWithLocale('steps', locale)}:
${meal.steps.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}

${trWithLocale('app_title', locale)} 🍴
''';
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Meal> favoritemeal = ref.watch(favoritemealprovider);
    final bool isfav = favoritemeal.any((m) => m.id == meal.id);
    final ratings = ref.watch(ratingProvider);
    final currentRating = ratings[meal.id] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(meal.title),
        actions: [
          IconButton(
            onPressed: () => _shareMeal(ref.read(localeProvider)),
            icon: const Icon(Icons.share),
            tooltip: tr('share', ref),
          ),
          IconButton(
            onPressed: () {
              final wasAdded =
                  ref.read(favoritemealprovider.notifier).toggleMealFav(meal);
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    wasAdded
                        ? tr('meal_added_fav', ref)
                        : tr('meal_removed_fav', ref),
                  ),
                ),
              );
            },
            icon: AnimatedSwitcher(
              duration: const Duration(seconds: 1),
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: Tween<double>(begin: 0.8, end: 1).animate(animation),
                  child: child,
                );
              },
              child: Icon(
                isfav ? Icons.star : Icons.star_border,
                color: Colors.amber,
                key: ValueKey(isfav),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Hero(
              tag: meal.id,
              child: CachedNetworkImage(
                imageUrl: meal.imageUrl,
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => const SizedBox(
                  height: 300,
                  child: Center(child: Icon(Icons.error, size: 40)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              tr('rate_meal', ref),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
            ),
            const SizedBox(height: 4),
            RatingBar(
              rating: currentRating,
              onRatingChanged: (rating) {
                ref.read(ratingProvider.notifier).setRating(meal.id, rating);
              },
            ),
            const SizedBox(height: 14),
            if (meal.caloriesPer100 > 0) ...[
              Text(
                tr('nutrition', ref),
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text('${tr('calories', ref)}: ${meal.caloriesPer100} ${tr('kcal', ref)}')),
                    Chip(label: Text('${tr('protein', ref)}: ${meal.proteinPer100.toStringAsFixed(meal.proteinPer100 % 1 == 0 ? 0 : 1)} ${tr('gram', ref)}')),
                    Chip(label: Text('${tr('carbs', ref)}: ${meal.carbsPer100.toStringAsFixed(meal.carbsPer100 % 1 == 0 ? 0 : 1)} ${tr('gram', ref)}')),
                    Chip(label: Text('${tr('fat', ref)}: ${meal.fatPer100.toStringAsFixed(meal.fatPer100 % 1 == 0 ? 0 : 1)} ${tr('gram', ref)}')),
                    if (meal.isHealthy)
                      Chip(
                        label: Text(tr('healthy_badge', ref)),
                        backgroundColor: Colors.lightGreen.shade100,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  tr('nutrition_note', ref),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              tr('ingredients', ref),
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            for (final ingr in meal.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ingr,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: () {
                  ref.read(shoppingListProvider.notifier).addItems(meal.ingredients);
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr('ingredients_added', ref))),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(tr('add_to_shopping', ref)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              tr('steps', ref),
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < meal.steps.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text('${i + 1}',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        meal.steps[i],
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}