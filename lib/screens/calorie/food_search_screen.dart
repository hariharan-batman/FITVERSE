import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/food_model.dart';
import '../../providers/calorie_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';
import '../../services/calorie_service.dart';

class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({
    super.key,
    this.initialMealType,
    this.initialDietFilter,
  });

  final String? initialMealType;
  final String? initialDietFilter;

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final CalorieService _service = CalorieService();

  Timer? _debounce;
  List<FoodModel> _results = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _selectedDiet = 'all';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _service.loadFoods(context);
    final categories = _service.allFoods.map((e) => e.category).toSet().toList()..sort();
    final diet = (widget.initialDietFilter ?? 'all').toLowerCase();
    final validDiet = {'all', 'veg', 'nonveg', 'vegan'}.contains(diet) ? diet : 'all';
    setState(() {
      _selectedDiet = validDiet;
      _categories = ['All', ...categories];
      _results = _service.searchFoods('', limit: 120, dietFilter: _selectedDiet);
      _loading = false;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _applyFilters();
    });
  }

  void _applyFilters() {
    final query = _searchController.text;
    var list = _service.searchFoods(query, limit: 120, dietFilter: _selectedDiet);
    if (_selectedCategory != 'All') {
      list = list.where((f) => f.category == _selectedCategory).toList();
    }
    setState(() => _results = list);
  }

  String _dietLabel(String diet) {
    switch (diet) {
      case 'veg':
        return 'Veg';
      case 'nonveg':
        return 'Non-Veg';
      case 'vegan':
        return 'Vegan';
      default:
        return 'All';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Search foods...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.go('/food-search?diet=veg'),
                          child: const Text('Veg Foods'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.go('/food-search?diet=nonveg'),
                          child: const Text('Non-Veg Foods'),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemBuilder: (context, index) {
                      final diet = const ['all', 'veg', 'nonveg', 'vegan'][index];
                      final selected = diet == _selectedDiet;
                      return ChoiceChip(
                        label: Text(_dietLabel(diet)),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedDiet = diet;
                            _selectedCategory = 'All';
                          });
                          _applyFilters();
                        },
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemCount: 4,
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final selected = category == _selectedCategory;
                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedCategory = category);
                          _applyFilters();
                        },
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemCount: _categories.length,
                  ),
                ),
                Expanded(
                  child: _results.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          itemCount: _results.length,
                          padding: const EdgeInsets.all(12),
                          itemBuilder: (context, index) {
                            final food = _results[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GlassCard(
                                onTap: () => _openAddSheet(food),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.neonBlue.withOpacity(0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        food.imageEmoji.isEmpty ? 'ðŸ½' : food.imageEmoji,
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            food.name,
                                            style: const TextStyle(fontWeight: FontWeight.w700),
                                          ),
                                          Text(
                                            food.category,
                                            style: const TextStyle(color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text('${food.calories.toStringAsFixed(0)} kcal'),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 8),
            const Text('No foods found'),
            const SizedBox(height: 4),
            const Text(
              'Try another keyword or remove category filter.',
              style: TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedCategory = 'All';
                  _selectedDiet = 'all';
                });
                _applyFilters();
              },
              child: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddSheet(FoodModel food) {
    double grams = 100;
    String mealType = widget.initialMealType ?? 'breakfast';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            final adjusted = food.adjustedForServing(grams);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('Serving: ${grams.toStringAsFixed(0)}g'),
                    Slider(
                      min: 50,
                      max: 500,
                      divisions: 45,
                      value: grams,
                      onChanged: (value) => setLocalState(() => grams = value),
                    ),
                    Text(
                      'Calories ${adjusted.calories.toStringAsFixed(0)} â€¢ '
                      'P ${adjusted.protein.toStringAsFixed(1)}g â€¢ '
                      'C ${adjusted.carbs.toStringAsFixed(1)}g â€¢ '
                      'F ${adjusted.fat.toStringAsFixed(1)}g',
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: mealType,
                      items: const [
                        DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
                        DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
                        DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
                        DropdownMenuItem(value: 'snack', child: Text('Snack')),
                      ],
                      onChanged: (value) => setLocalState(() => mealType = value ?? 'breakfast'),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: NeonButton(
                        label: 'Add to Log',
                        onPressed: () async {
                          await context.read<CalorieProvider>().addFoodLog(
                                food: food,
                                mealType: mealType,
                                grams: grams,
                              );
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

