import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/lenient_json.dart';
import '../../widgets/glass_card.dart';

class DietScreen extends StatefulWidget {
  const DietScreen({super.key});

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<Map<String, dynamic>> _plans = [];
  String _selectedGoal = 'weight_loss';
  String _recipeQuery = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final jsonString = await rootBundle.loadString(AppConstants.dietsPath);
      final decoded = decodeLenientJson(jsonString) as List<dynamic>;
      setState(() {
        _plans = decoded.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPlan = _plans.firstWhere(
      (p) => p['goal'] == _selectedGoal,
      orElse: () => _plans.isNotEmpty ? _plans.first : {},
    );

    final recipes = (currentPlan['recipes'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final filteredRecipes = recipes.where((recipe) {
      final q = _recipeQuery.toLowerCase();
      if (q.isEmpty) return true;
      return (recipe['name'] ?? '').toString().toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Plans'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Meal Plan'),
            Tab(text: 'Recipes'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                if (currentPlan.isEmpty)
                  const Center(child: Text('No diet plan found.'))
                else
                  _mealPlanTab(currentPlan),
                _recipesTab(filteredRecipes),
              ],
            ),
    );
  }

  Widget _mealPlanTab(Map<String, dynamic> currentPlan) {
    final mealPlan = (currentPlan['meal_plan'] as Map<String, dynamic>? ?? {});

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.goals.map((goal) {
              final selected = goal == _selectedGoal;
              return ChoiceChip(
                selected: selected,
                label: Text(AppConstants.goalDisplayNames[goal] ?? goal),
                onSelected: (_) => setState(() => _selectedGoal = goal),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Chip(
            label: Text('Daily target: ${currentPlan['daily_calories_target']} kcal'),
          ),
          const SizedBox(height: 12),
          ...['breakfast', 'lunch', 'dinner', 'snacks'].map((section) {
            final meals = (mealPlan[section] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...meals.map(
                    (meal) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        onTap: () => _showMealSheet(meal),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(meal['name']?.toString() ?? ''),
                            const SizedBox(height: 4),
                            Text(
                              '${meal['calories']} kcal • ${meal['prep_time_minutes']} min',
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            _macroMiniBar(meal),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _recipesTab(List<Map<String, dynamic>> recipes) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (value) => setState(() => _recipeQuery = value),
            decoration: const InputDecoration(
              hintText: 'Search recipes',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: recipes.isEmpty
              ? const Center(child: Text('No recipes match your search.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        onTap: () => context.push('/recipe/${recipe['id']}', extra: recipe),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe['name']?.toString() ?? '',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${recipe['calories_per_serving']} kcal/serving • '
                              '${recipe['cook_time']} min cook',
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: (recipe['tags'] as List<dynamic>? ?? const [])
                                  .map((tag) => Chip(label: Text(tag.toString())))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _macroMiniBar(Map<String, dynamic> meal) {
    final macro = (meal['macro_split'] as Map<String, dynamic>? ?? {});
    final p = (macro['protein'] as num?)?.toDouble() ?? 0;
    final c = (macro['carbs'] as num?)?.toDouble() ?? 0;
    final f = (macro['fat'] as num?)?.toDouble() ?? 0;
    final total = (p + c + f).clamp(1, double.infinity).toDouble();
    final pFlex = ((p / total) * 100).round().clamp(1, 100);
    final cFlex = ((c / total) * 100).round().clamp(1, 100);
    final fFlex = ((f / total) * 100).round().clamp(1, 100);

    return Row(
      children: [
        Expanded(
          flex: pFlex,
          child: Container(height: 6, color: AppColors.neonGreen),
        ),
        Expanded(
          flex: cFlex,
          child: Container(height: 6, color: AppColors.neonBlue),
        ),
        Expanded(
          flex: fFlex,
          child: Container(height: 6, color: AppColors.neonOrange),
        ),
      ],
    );
  }

  void _showMealSheet(Map<String, dynamic> meal) {
    final macro = (meal['macro_split'] as Map<String, dynamic>? ?? {});

    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal['name']?.toString() ?? '', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Calories: ${meal['calories']} kcal'),
              Text('Protein: ${macro['protein']}g'),
              Text('Carbs: ${macro['carbs']}g'),
              Text('Fat: ${macro['fat']}g'),
            ],
          ),
        ),
      ),
    );
  }
}
