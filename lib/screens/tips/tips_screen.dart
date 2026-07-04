import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/step_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/tip_service.dart';
import '../../widgets/glass_card.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  final TipService _tipService = TipService();
  final PageController _factsController = PageController(viewportFraction: 0.88);

  List<String> _tips = [];
  int _refreshCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshTips());
  }

  Future<void> _refreshTips() async {
    final user = context.read<UserProvider>().user;
    if (user == null) return;

    await _tipService.loadTips(context);

    final calorie = context.read<CalorieProvider>();
    final step = context.read<StepProvider>();
    final weight = context.read<WeightProvider>();
    final workout = context.read<WorkoutProvider>();
    final progress = context.read<ProgressProvider>();
    _refreshCount++;

    setState(() {
      _tips = _tipService.generatePersonalizedTips(
        user: user,
        todayCalories: calorie.todayCalories.round(),
        todaySteps: step.steps,
        weightLogs: weight.logs,
        recentWorkouts: workout.logs,
        currentStreak: progress.streak,
        todayMacros: calorie.todayMacros,
        variationSeed: DateTime.now().millisecondsSinceEpoch + _refreshCount,
      );
    });
  }

  @override
  void dispose() {
    _factsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.psychology_alt_outlined),
            SizedBox(width: 8),
            Text('Personalized Tips'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_tips.isEmpty)
              const GlassCard(
                child: Text('No specific tips yet. Log meals, workouts, and steps to personalize.'),
              )
            else
              ..._tips.take(5).toList().asMap().entries.map((entry) {
                final color = _colorForIndex(entry.key);
                final category = _categoryForIndex(entry.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    borderColor: color,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(_iconForCategory(category), color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Chip(label: Text(category)),
                              const SizedBox(height: 6),
                              Text(entry.value),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _refreshTips,
                child: const Text('Refresh Tips'),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Wellness Facts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 130,
              child: PageView.builder(
                controller: _factsController,
                itemCount: AppConstants.fitnessFacts.length,
                itemBuilder: (context, index) {
                  final fact = AppConstants.fitnessFacts[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GlassCard(
                      child: Center(
                        child: Text(
                          fact,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorForIndex(int index) {
    switch (index % 4) {
      case 0:
        return AppColors.neonGreen;
      case 1:
        return AppColors.neonBlue;
      case 2:
        return AppColors.neonOrange;
      default:
        return AppColors.neonPurple;
    }
  }

  String _categoryForIndex(int index) {
    switch (index % 4) {
      case 0:
        return 'nutrition';
      case 1:
        return 'fitness';
      case 2:
        return 'recovery';
      default:
        return 'hydration';
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'nutrition':
        return Icons.restaurant_menu;
      case 'fitness':
        return Icons.fitness_center;
      case 'recovery':
        return Icons.hotel_outlined;
      case 'hydration':
        return Icons.water_drop_outlined;
      default:
        return Icons.lightbulb_outline;
    }
  }
}
