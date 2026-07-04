import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/animated_progress_bar.dart';
import '../../widgets/food_log_item.dart';
import '../../widgets/glass_card.dart';

class CalorieScreen extends StatelessWidget {
  const CalorieScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final calorieProvider = context.watch<CalorieProvider>();
    final user = context.watch<UserProvider>().user;

    final macros = calorieProvider.todayMacros;
    final calorieTarget = (user?.dailyCalorieTarget ?? 2000).toDouble();
    final proteinTarget = (calorieTarget * 0.3) / 4;
    final carbsTarget = (calorieTarget * 0.4) / 4;
    final fatTarget = (calorieTarget * 0.3) / 9;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calorie Tracker'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Breakfast'),
              Tab(text: 'Lunch'),
              Tab(text: 'Dinner'),
              Tab(text: 'Snacks'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddSheet(context),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: GlassCard(
                child: Column(
                  children: [
                    _macroRow(
                      context,
                      title: 'Calories',
                      value: macros['calories'] ?? 0,
                      target: calorieTarget,
                      color: AppColors.neonBlue,
                    ),
                    const SizedBox(height: 8),
                    _macroRow(
                      context,
                      title: 'Protein',
                      value: macros['protein'] ?? 0,
                      target: proteinTarget,
                      color: AppColors.neonGreen,
                    ),
                    const SizedBox(height: 8),
                    _macroRow(
                      context,
                      title: 'Carbs',
                      value: macros['carbs'] ?? 0,
                      target: carbsTarget,
                      color: AppColors.neonBlue,
                    ),
                    const SizedBox(height: 8),
                    _macroRow(
                      context,
                      title: 'Fat',
                      value: macros['fat'] ?? 0,
                      target: fatTarget,
                      color: AppColors.neonOrange,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _mealList(context, 'breakfast', calorieProvider),
                  _mealList(context, 'lunch', calorieProvider),
                  _mealList(context, 'dinner', calorieProvider),
                  _mealList(context, 'snack', calorieProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mealList(BuildContext context, String mealType, CalorieProvider provider) {
    final logs = provider.todayLogs.where((log) => log.mealType == mealType).toList();
    final total = logs.fold<double>(0, (sum, log) => sum + log.calories);

    if (logs.isEmpty) {
      return _emptyState(context, mealType);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Chip(label: Text('${mealType.toUpperCase()} ${total.round()} kcal')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
              return FoodLogItem(
                log: log,
                onDelete: () => provider.deleteLog(log.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context, String mealType) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ramen_dining_outlined, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 10),
            Text('No ${mealType.toUpperCase()} logs yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text(
              'Start logging meals to see your nutrition split here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.go('/food-search?meal=$mealType'),
              icon: const Icon(Icons.search),
              label: const Text('Search Food'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macroRow(
    BuildContext context, {
    required String title,
    required double value,
    required double target,
    required Color color,
  }) {
    final pct = target == 0 ? 0.0 : (value / target).clamp(0, 1).toDouble();

    return Column(
      children: [
        Row(
          children: [
            Text(title),
            const Spacer(),
            Text('${value.round()} / ${target.round()}'),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedProgressBar(value: pct, color: color),
      ],
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Scan Food Image'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/food-image');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.search),
                  title: const Text('Search Food'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/food-search');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.eco_outlined),
                  title: const Text('Browse Veg Foods'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/food-search?diet=veg');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.set_meal_outlined),
                  title: const Text('Browse Non-Veg Foods'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/food-search?diet=nonveg');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_note),
                  title: const Text('Manual Entry'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/add-food');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
