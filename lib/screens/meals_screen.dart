import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/rating_provider.dart';
import 'package:meal_app/screens/meal_details_screen.dart';
import 'package:meal_app/widgets/meal_item.dart';
import 'package:meal_app/widgets/empty_state.dart';
import '../models/meal.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key, this.title, required this.meals});
  final String? title;
  final List<Meal> meals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratings = ref.watch(ratingProvider);
    final locale = ref.watch(localeProvider);

    return title == null
        ? _buildContent(context, ref, ratings, locale)
        : Scaffold(
            appBar: AppBar(title: Text(title!)),
            body: _buildContent(context, ref, ratings, locale),
          );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Map<String, double> ratings, String locale) {
    if (meals.isEmpty) {
      return EmptyState(
        icon: Icons.no_meals,
        title: tr('no_meals', ref),
        subtitle: tr('adjust_filters', ref),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        itemCount: meals.length,
        itemBuilder: (context, index) {
          final meal = meals[index];
          return MealItem(
            meal: meal,
            rating: ratings[meal.id],
            locale: locale,
            selectedit: (Meal meal) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => MealDetail(meal: meal)),
              );
            },
          );
        },
      ),
    );
  }
}