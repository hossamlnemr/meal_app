import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/shopping_list_provider.dart';
import 'package:meal_app/widgets/empty_state.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingList = ref.watch(shoppingListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('shopping_list', ref)),
        actions: [
          if (shoppingList.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'clear_checked') {
                  ref.read(shoppingListProvider.notifier).clearChecked();
                } else if (value == 'clear_all') {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(tr('clear_all_q', ref)),
                      content: Text(tr('clear_shopping_msg', ref)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(tr('cancel', ref)),
                        ),
                        TextButton(
                          onPressed: () {
                            ref.read(shoppingListProvider.notifier).clearAll();
                            Navigator.pop(ctx);
                          },
                          child: Text(tr('clear_all', ref)),
                        ),
                      ],
                    ),
                  );
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'clear_checked',
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline),
                      const SizedBox(width: 8),
                      Text(tr('clear_checked', ref)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_sweep),
                      const SizedBox(width: 8),
                      Text(tr('clear_all', ref)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: shoppingList.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: tr('empty_shopping', ref),
              subtitle: tr('empty_shopping_sub', ref),
            )
          : ListView.builder(
              itemCount: shoppingList.length,
              itemBuilder: (context, index) {
                final item = shoppingList.keys.toList()[index];
                final isChecked = shoppingList[item]!;

                return Dismissible(
                  key: ValueKey(item),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    ref.read(shoppingListProvider.notifier).removeItem(item);
                  },
                  child: ListTile(
                    leading: Checkbox(
                      value: isChecked,
                      onChanged: (_) {
                        ref.read(shoppingListProvider.notifier).toggleItem(item);
                      },
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(
                      item,
                      style: TextStyle(
                        decoration: isChecked ? TextDecoration.lineThrough : null,
                        color: isChecked
                            ? Theme.of(context).colorScheme.onSurface.withOpacity(0.4)
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.close,
                          size: 18,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
                      onPressed: () {
                        ref.read(shoppingListProvider.notifier).removeItem(item);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
