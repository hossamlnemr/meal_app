import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/favorite_provider.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/theme_provider.dart';
import 'package:meal_app/screens/add_meal_screen.dart';
import 'package:meal_app/screens/fridge_screen.dart';
import 'package:meal_app/screens/cates_screen.dart';
import 'package:meal_app/screens/meal_planner_screen.dart';
import 'package:meal_app/screens/meals_screen.dart';
import 'package:meal_app/screens/search_screen.dart';
import 'package:meal_app/screens/shopping_list_screen.dart';
import 'package:meal_app/screens/statistics_screen.dart';
import 'package:meal_app/screens/licenses_screen.dart';
import 'package:meal_app/widgets/main_drawr.dart';

import '../providers/filter_provider.dart';
import 'filter_screen.dart';

class TapsScreen extends ConsumerStatefulWidget {
  const TapsScreen({super.key});

  @override
  ConsumerState<TapsScreen> createState() => _TapsScreenState();
}

class _TapsScreenState extends ConsumerState<TapsScreen> {
  int _selectedPageIndex = 0;

  void _setScreen(String identifier) {
    Navigator.of(context).pop(); // close drawer

    switch (identifier) {
      case 'filters':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const FilterScreens()),
        );
        break;
      case 'shopping':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const ShoppingListScreen()),
        );
        break;
      case 'planner':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const MealPlannerScreen()),
        );
        break;
      case 'statistics':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const StatisticsScreen()),
        );
        break;
      case 'licenses':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (ctx) => const LicensesScreen()),
        );
        break;
      case 'theme':
        ref.read(themeProvider.notifier).toggleTheme();
        break;
      case 'language':
        ref.read(localeProvider.notifier).toggleLocale();
        break;
      case 'meals':
      default:
        break;
    }
  }

  void _selecPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableMeals = ref.watch(filtermealprovider);

    Widget activePage = CategoriesScreen(availableMeals: availableMeals);
    var activePageTitle = tr('pick_category', ref);

    if (_selectedPageIndex == 2) {
      activePage = const FridgeScreen(embedded: true);
      activePageTitle = tr('fridge', ref);
    } else if (_selectedPageIndex == 1) {
      final List<Meal> favoriteMeal = ref.watch(favoritemealprovider);
      activePage = MealsScreen(meals: favoriteMeal);
      activePageTitle = tr('favorites', ref);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activePageTitle),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (ctx) => const SearchScreen()),
              );
            },
            icon: const Icon(Icons.search),
            tooltip: tr('search', ref),
          ),
        ],
      ),
      body: activePage,
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selecPage,
        currentIndex: _selectedPageIndex,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.set_meal), label: tr('categories', ref)),
          BottomNavigationBarItem(
              icon: const Icon(Icons.star), label: tr('favorites', ref)),
          BottomNavigationBarItem(
              icon: const Icon(Icons.kitchen), label: tr('fridge', ref)),
        ],
      ),
      drawer: MainDrawer(onSelectscreen: _setScreen),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (ctx) => const AddMealScreen()),
          );
        },
        tooltip: tr('add_meal', ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}