import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/calorie_provider.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Map<String, dynamic> recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late final List<bool> _ingredientChecks;
  late final List<bool> _stepChecks;

  @override
  void initState() {
    super.initState();
    _ingredientChecks = List<bool>.filled(
      (widget.recipe['ingredients'] as List<dynamic>? ?? const []).length,
      false,
    );
    _stepChecks = List<bool>.filled(
      (widget.recipe['steps'] as List<dynamic>? ?? const []).length,
      false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final ingredients = (recipe['ingredients'] as List<dynamic>? ?? const []);
    final steps = (recipe['steps'] as List<dynamic>? ?? const []);

    return Scaffold(
      appBar: AppBar(title: Text(recipe['name']?.toString() ?? 'Recipe')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Hero(
                  tag: 'recipe_${recipe['id']}',
                  child: Container(
                    height: 170,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00D4FF), Color(0xFF7B5EA7)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  recipe['name']?.toString() ?? '',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Orbitron'),
                ),
                const SizedBox(height: 6),
                Text(
                  '⏱ ${recipe['prep_time']} min prep + ${recipe['cook_time']} min cook  | '
                  '🔥 ${recipe['calories_per_serving']} kcal/serving  | '
                  '👥 ${recipe['servings']} servings',
                ),
                const SizedBox(height: 16),
                const Text('Ingredients', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...ingredients.asMap().entries.map((entry) {
                  return CheckboxListTile(
                    value: _ingredientChecks[entry.key],
                    title: Text(entry.value.toString()),
                    onChanged: (value) => setState(() => _ingredientChecks[entry.key] = value ?? false),
                  );
                }),
                const SizedBox(height: 12),
                const Text('Steps', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...steps.asMap().entries.map((entry) {
                  return CheckboxListTile(
                    value: _stepChecks[entry.key],
                    title: Text('${entry.key + 1}. ${entry.value}'),
                    onChanged: (value) => setState(() => _stepChecks[entry.key] = value ?? false),
                  );
                }),
              ],
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final calories = (recipe['calories_per_serving'] as num?)?.toDouble() ?? 0;
                  await context.read<CalorieProvider>().addCustomLog(
                        name: recipe['name']?.toString() ?? 'Recipe',
                        mealType: 'dinner',
                        calories: calories,
                        protein: 0,
                        carbs: 0,
                        fat: 0,
                      );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Recipe added to today\'s log.')),
                  );
                },
                child: const Text('Add to Today\'s Log'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
