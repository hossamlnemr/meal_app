import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/dummy_data.dart';
import 'package:meal_app/models/meal.dart';
import 'package:meal_app/providers/locale_provider.dart';
import 'package:meal_app/providers/meals_provider.dart';

class AddMealScreen extends ConsumerStatefulWidget {
  const AddMealScreen({super.key});

  @override
  ConsumerState<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends ConsumerState<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _durationController = TextEditingController();
  final List<String> _ingredients = [];
  final _ingredientController = TextEditingController();
  final List<String> _steps = [];
  final _stepController = TextEditingController();
  final List<String> _selectedCategories = [];
  Complexity _complexity = Complexity.simple;
  Affordability _affordability = Affordability.affordable;
  bool _isGlutenFree = false;
  bool _isLactoseFree = false;
  bool _isVegan = false;
  bool _isVegetarian = false;

  @override
  void dispose() {
    _titleController.dispose();
    _imageUrlController.dispose();
    _durationController.dispose();
    _ingredientController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    if (_ingredientController.text.trim().isNotEmpty) {
      setState(() {
        _ingredients.add(_ingredientController.text.trim());
        _ingredientController.clear();
      });
    }
  }

  void _addStep() {
    if (_stepController.text.trim().isNotEmpty) {
      setState(() {
        _steps.add(_stepController.text.trim());
        _stepController.clear();
      });
    }
  }

  void _submitMeal() {
    if (!_formKey.currentState!.validate()) return;
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('add_one_ingredient', ref))),
      );
      return;
    }
    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('add_one_step', ref))),
      );
      return;
    }
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('select_one_category', ref))),
      );
      return;
    }

    final meal = Meal(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      categories: _selectedCategories,
      title: _titleController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isNotEmpty
          ? _imageUrlController.text.trim()
          : 'https://cdn.pixabay.com/photo/2016/12/26/17/28/food-1932466_1280.jpg',
      ingredients: _ingredients,
      steps: _steps,
      duration: int.tryParse(_durationController.text) ?? 30,
      complexity: _complexity,
      affordability: _affordability,
      isGlutenFree: _isGlutenFree,
      isLactoseFree: _isLactoseFree,
      isVegan: _isVegan,
      isVegetarian: _isVegetarian,
    );

    ref.read(mealprovider.notifier).addMeal(meal);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('meal_added_success', ref))),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('add_new_meal', ref)),
        actions: [
          TextButton.icon(
            onPressed: _submitMeal,
            icon: const Icon(Icons.check),
            label: Text(tr('save', ref)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: tr('meal_name', ref),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.restaurant_menu),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return tr('enter_meal_name', ref);
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: InputDecoration(
                  labelText: tr('image_url', ref),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.image),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr('duration_min', ref),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.schedule),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return tr('enter_duration', ref);
                  if (int.tryParse(value) == null) return tr('enter_valid_number', ref);
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(tr('categories', ref), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: availableCategories.map((cat) {
                  final isSelected = _selectedCategories.contains(cat.id);
                  return FilterChip(
                    label: Text(categoryTitle(cat.id, ref.watch(localeProvider))),
                    selected: isSelected,
                    selectedColor: cat.color.withOpacity(0.5),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCategories.add(cat.id);
                        } else {
                          _selectedCategories.remove(cat.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Complexity>(
                value: _complexity,
                decoration: InputDecoration(
                  labelText: tr('complexity', ref),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.work),
                ),
                items: Complexity.values.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c.name[0].toUpperCase() + c.name.substring(1)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _complexity = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Affordability>(
                value: _affordability,
                decoration: InputDecoration(
                  labelText: tr('affordability', ref),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                items: Affordability.values.map((a) {
                  return DropdownMenuItem(
                    value: a,
                    child: Text(a.name[0].toUpperCase() + a.name.substring(1)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _affordability = value!),
              ),
              const SizedBox(height: 16),
              Text(tr('dietary_info', ref), style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                title: Text(tr('gluten_free', ref)),
                value: _isGlutenFree,
                onChanged: (v) => setState(() => _isGlutenFree = v),
              ),
              SwitchListTile(
                title: Text(tr('lactose_free', ref)),
                value: _isLactoseFree,
                onChanged: (v) => setState(() => _isLactoseFree = v),
              ),
              SwitchListTile(
                title: Text(tr('vegan', ref)),
                value: _isVegan,
                onChanged: (v) => setState(() => _isVegan = v),
              ),
              SwitchListTile(
                title: Text(tr('vegetarian', ref)),
                value: _isVegetarian,
                onChanged: (v) => setState(() => _isVegetarian = v),
              ),
              const SizedBox(height: 16),
              Text(tr('ingredients', ref), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ingredientController,
                      decoration: InputDecoration(
                        hintText: tr('add_ingredient', ref),
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addIngredient(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _addIngredient, icon: const Icon(Icons.add)),
                ],
              ),
              const SizedBox(height: 8),
              ..._ingredients.asMap().entries.map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: CircleAvatar(radius: 12, child: Text('${entry.key + 1}', style: const TextStyle(fontSize: 12))),
                      title: Text(entry.value),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _ingredients.removeAt(entry.key)),
                      ),
                    ),
                  ),
              const SizedBox(height: 16),
              Text(tr('steps', ref), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _stepController,
                      decoration: InputDecoration(
                        hintText: tr('add_step', ref),
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      onSubmitted: (_) => _addStep(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _addStep, icon: const Icon(Icons.add)),
                ],
              ),
              const SizedBox(height: 8),
              ..._steps.asMap().entries.map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: CircleAvatar(radius: 12, child: Text('${entry.key + 1}', style: const TextStyle(fontSize: 12))),
                      title: Text(entry.value),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _steps.removeAt(entry.key)),
                      ),
                    ),
                  ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submitMeal,
                  icon: const Icon(Icons.check),
                  label: Text(tr('add_meal', ref), style: const TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
