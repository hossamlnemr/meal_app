import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/search_provider.dart';
import 'package:meal_app/providers/rating_provider.dart';
import 'package:meal_app/screens/meal_details_screen.dart';
import 'package:meal_app/widgets/empty_state.dart';
import 'package:meal_app/widgets/meal_item.dart';
import 'package:meal_app/models/meal.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);
    final ratings = ref.watch(ratingProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: tr('search_hint', ref),
            hintStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            border: InputBorder.none,
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      ref.read(searchQueryProvider.notifier).clear();
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).setQuery(value);
          },
        ),
      ),
      body: query.isEmpty
          ? EmptyState(
              icon: Icons.search,
              title: tr('search_meals', ref),
              subtitle: tr('search_start', ref),
            )
          : results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off,
                  title: tr('no_results', ref),
                  subtitle: tr('try_different', ref),
                )
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final meal = results[index];
                    return MealItem(
                      meal: meal,
                      rating: ratings[meal.id],
                      locale: locale,
                      selectedit: (Meal meal) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (ctx) => MealDetail(meal: meal),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
