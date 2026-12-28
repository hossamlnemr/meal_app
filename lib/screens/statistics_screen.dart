import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/providers/favorite_provider.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/rating_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritemealprovider);
    final ratings = ref.watch(ratingProvider);

    final totalMeals = dummyMeals.length;
    final favCount = favorites.length;

    final avgDuration = favorites.isNotEmpty
        ? (favorites.map((m) => m.duration).reduce((a, b) => a + b) / favorites.length)
        : 0.0;

    final catCount = <String, int>{};
    for (final meal in favorites) {
      for (final catId in meal.categories) {
        catCount[catId] = (catCount[catId] ?? 0) + 1;
      }
    }
    String? topCatId;
    int topCatCount = 0;
    catCount.forEach((key, value) {
      if (value > topCatCount) {
        topCatCount = value;
        topCatId = key;
      }
    });
    final topCatName = topCatId != null
        ? categoryTitle(topCatId!, ref.watch(localeProvider))
        : tr('na', ref);

    String? highestRatedName;
    double highestRating = 0;
    ratings.forEach((mealId, rating) {
      if (rating > highestRating) {
        highestRating = rating;
        highestRatedName = dummyMeals.where((m) => m.id == mealId).firstOrNull?.title;
      }
    });

    final ratedCount = ratings.values.where((r) => r > 0).length;

    return Scaffold(
      appBar: AppBar(title: Text(tr('statistics', ref))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.restaurant,
                    label: tr('total_meals', ref),
                    value: '$totalMeals',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.star,
                    label: tr('favorites', ref),
                    value: '$favCount',
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.rate_review,
                    label: tr('rated', ref),
                    value: '$ratedCount',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.schedule,
                    label: tr('avg_duration', ref),
                    value: '${avgDuration.toStringAsFixed(0)} ${tr('min', ref)}',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('insights', ref),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const Divider(),
                    _InsightTile(
                      icon: Icons.category,
                      title: tr('top_category', ref),
                      value: topCatName,
                      subtitle: topCatId != null
                          ? '$topCatCount ${tr('x_fav_meals', ref)}'
                          : tr('add_fav_stats', ref),
                    ),
                    _InsightTile(
                      icon: Icons.emoji_events,
                      title: tr('highest_rated', ref),
                      value: highestRatedName ?? tr('na', ref),
                      subtitle: highestRating > 0
                          ? '${'⭐' * highestRating.toInt()} (${highestRating.toStringAsFixed(0)}/5)'
                          : tr('rate_meals_stats', ref),
                    ),
                    _InsightTile(
                      icon: Icons.percent,
                      title: tr('favorite_rate', ref),
                      value: '${totalMeals > 0 ? (favCount / totalMeals * 100).toStringAsFixed(0) : 0}%',
                      subtitle: '$favCount ${tr('out_of', ref)} $totalMeals ${tr('meals', ref).toLowerCase()}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('fav_by_category', ref),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const Divider(),
                    if (catCount.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(child: Text(tr('no_favorites_yet', ref))),
                      )
                    else
                      ...availableCategories
                          .where((c) => catCount.containsKey(c.id))
                          .map((cat) {
                        final count = catCount[cat.id]!;
                        final maxCount = catCount.values.reduce((a, b) => a > b ? a : b);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 80,
                                child: Text(categoryTitle(cat.id, ref.watch(localeProvider)), style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: count / maxCount,
                                    backgroundColor: cat.color.withOpacity(0.15),
                                    valueColor: AlwaysStoppedAnimation(cat.color),
                                    minHeight: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    )),
            const SizedBox(height: 4),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    )),
          ],
        ),
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.icon, required this.title, required this.value, required this.subtitle});
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: Text(value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis),
    );
  }
}
