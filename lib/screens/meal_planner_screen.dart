import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/meal_planner_provider.dart';

class MealPlannerScreen extends ConsumerWidget {
  const MealPlannerScreen({super.key});

  static const _dayKeys = [
    'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
  ];

  static const _days = [
    'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday',
  ];

  static const _slotKeys = ['breakfast', 'lunch', 'dinner'];
  static const _slots = ['Breakfast', 'Lunch', 'Dinner'];

  static const _slotIcons = {
    'Breakfast': Icons.free_breakfast,
    'Lunch': Icons.lunch_dining,
    'Dinner': Icons.dinner_dining,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(mealPlannerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('meal_planner', ref)),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(tr('clear_all_q', ref)),
                  content: Text(tr('clear_plan_msg', ref)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(tr('cancel', ref)),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(mealPlannerProvider.notifier).clearAll();
                        Navigator.pop(ctx);
                      },
                      child: Text(tr('clear', ref)),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.delete_sweep),
            tooltip: tr('clear_all', ref),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _days.length,
        itemBuilder: (context, index) {
          final day = _days[index];
          final dayKey = _dayKeys[index];
          final dayPlan = plan[day]!;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(dayKey, ref),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      IconButton(
                        icon: Icon(Icons.clear,
                            size: 18, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                        onPressed: () {
                          ref.read(mealPlannerProvider.notifier).clearDay(day);
                        },
                        tooltip: tr('clear_day', ref),
                      ),
                    ],
                  ),
                  const Divider(),
                  for (int i = 0; i < _slots.length; i++)
                    _buildSlotTile(context, ref, day, _slots[i], _slotKeys[i], dayPlan[_slots[i]]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSlotTile(BuildContext context, WidgetRef ref, String day,
      String slot, String slotKey, String? mealId) {
    final mealTitle = mealId != null
        ? dummyMeals.where((m) => m.id == mealId).map((m) => m.title).firstOrNull
        : null;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        _slotIcons[slot],
        color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
      ),
      title: Text(tr(slotKey, ref)),
      subtitle: Text(
        mealTitle ?? tr('tap_to_select', ref),
        style: TextStyle(
          color: mealTitle != null
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
          fontStyle: mealTitle != null ? FontStyle.normal : FontStyle.italic,
        ),
      ),
      trailing: mealId != null
          ? IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: () {
                ref.read(mealPlannerProvider.notifier).setMeal(day, slot, null);
              },
            )
          : null,
      onTap: () => _showMealPicker(context, ref, day, slot, slotKey),
    );
  }

  void _showMealPicker(BuildContext context, WidgetRef ref, String day, String slot, String slotKey) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '${tr('select_meal_for', ref)} ${tr(slotKey, ref)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: dummyMeals.length,
                itemBuilder: (ctx, index) {
                  final meal = dummyMeals[index];
                  return ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(meal.imageUrl)),
                    title: Text(meal.title),
                    subtitle: Text('${meal.duration} ${tr('min', ref)}'),
                    onTap: () {
                      ref.read(mealPlannerProvider.notifier).setMeal(day, slot, meal.id);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
