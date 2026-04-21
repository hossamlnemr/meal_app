import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/providers/filter_provider.dart';
import 'package:meal_app/providers/locale_provider.dart';

class FilterScreens extends ConsumerWidget {
  const FilterScreens({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<Filter, bool> activfilters = ref.watch(filterprovider);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('your_filters', ref)),
      ),
      body: Column(
        children: [
          _buildFilterTile(
            context, ref,
            tr('gluten_free', ref),
            tr('only_gluten', ref),
            (bool value) {
              ref.read(filterprovider.notifier).setFilter(Filter.gulten, value);
            },
            activfilters[Filter.gulten]!,
          ),
          _buildFilterTile(
            context, ref,
            tr('lactose_free', ref),
            tr('only_lactose', ref),
            (bool value) {
              ref.read(filterprovider.notifier).setFilter(Filter.lactoes, value);
            },
            activfilters[Filter.lactoes]!,
          ),
          _buildFilterTile(
            context, ref,
            tr('vegan', ref),
            tr('only_vegan', ref),
            (bool value) {
              ref.read(filterprovider.notifier).setFilter(Filter.vegan, value);
            },
            activfilters[Filter.vegan]!,
          ),
          _buildFilterTile(
            context, ref,
            tr('vegetarian', ref),
            tr('only_vegetarian', ref),
            (bool value) {
              ref.read(filterprovider.notifier).setFilter(Filter.vegetarian, value);
            },
            activfilters[Filter.vegetarian]!,
          ),
        ],
      ),
    );
  }

  SwitchListTile _buildFilterTile(
    BuildContext context,
    WidgetRef ref,
    String title,
    String subtitle,
    Function(bool newval) onChange,
    bool filter,
  ) {
    return SwitchListTile(
      activeColor: Theme.of(context).colorScheme.tertiary,
      contentPadding: const EdgeInsets.only(right: 34, left: 22),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
      ),
      value: filter,
      onChanged: onChange,
    );
  }
}