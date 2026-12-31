import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/providers/locale_provider.dart';

class MainDrawer extends ConsumerWidget {
  const MainDrawer({super.key, required this.onSelectscreen});

  final void Function(String identifier) onSelectscreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.primaryContainer.withOpacity(0.8),
              ]),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.fastfood,
                  color: Theme.of(context).colorScheme.primary,
                  size: 48,
                ),
                const SizedBox(width: 18),
                Text(
                  tr('cooking_up', ref),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.restaurant,
            titleKey: 'meals',
            onTap: () => onSelectscreen('meals'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.settings,
            titleKey: 'filters',
            onTap: () => onSelectscreen('filters'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.shopping_cart,
            titleKey: 'shopping_list',
            onTap: () => onSelectscreen('shopping'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.calendar_month,
            titleKey: 'meal_planner',
            onTap: () => onSelectscreen('planner'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.bar_chart,
            titleKey: 'statistics',
            onTap: () => onSelectscreen('statistics'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.description_outlined,
            titleKey: 'licenses',
            onTap: () => onSelectscreen('licenses'),
          ),
          const Spacer(),
          const Divider(),
          _buildDrawerItem(
            context, ref,
            icon: Icons.brightness_6,
            titleKey: 'toggle_theme',
            onTap: () => onSelectscreen('theme'),
          ),
          _buildDrawerItem(
            context, ref,
            icon: Icons.language,
            titleKey: 'language',
            onTap: () => onSelectscreen('language'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String titleKey,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      title: Text(
        tr(titleKey, ref),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}