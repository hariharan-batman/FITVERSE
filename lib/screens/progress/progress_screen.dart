import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/weekly_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final workout = context.watch<WorkoutProvider>();
    final calorie = context.watch<CalorieProvider>();
    final weight = context.watch<WeightProvider>();

    final report = progress.getWeeklyReport(workout.logs, calorie.todayLogs);

    final earnedBadges = progress.badges.toSet();
    final allBadges = const [
      ('week_warrior', 'Week Warrior'),
      ('month_master', 'Month Master'),
      ('first_workout', 'First Workout'),
      ('ten_workouts', 'Ten Workouts'),
      ('fifty_workouts', 'Fifty Workouts'),
      ('first_log', 'First Log'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  SizedBox(
                    height: 120,
                    child: Lottie.asset(
                      AppConstants.lottieFireStreak,
                      errorBuilder: (context, _, __) {
                        return const Center(
                          child: Icon(Icons.local_fire_department, size: 48, color: AppColors.neonOrange),
                        );
                      },
                    ),
                  ),
                  Text(
                    '${progress.streak} Day Streak',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Orbitron'),
                  ),
                  Text('Longest streak: ${progress.progress?.longestStreak ?? 0}'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Report',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                  ),
                  const SizedBox(height: 8),
                  _stat('Workouts âœ“', '${report['workouts_completed']}'),
                  _stat('Active Days', '${report['active_days']}'),
                  _stat('Avg Calories', '${(report['avg_daily_calories'] as num).round()} kcal'),
                  _stat('Total Cal Burned', '${report['calories_burned']} kcal'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Weight Chart',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _showWeightDialog(context),
                        child: const Text('Log Weight'),
                      ),
                    ],
                  ),
                  SizedBox(height: 230, child: WeeklyChart(spots: weight.chartSpots)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Achievements ðŸ†',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final badge = allBadges[index];
                  final earned = earnedBadges.contains(badge.$1);
                  return Opacity(
                    opacity: earned ? 1 : 0.4,
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: earned ? AppColors.neonBlue : AppColors.glassBorder,
                        ),
                        boxShadow: earned
                            ? [
                                BoxShadow(
                                  color: AppColors.neonBlue.withOpacity(0.35),
                                  blurRadius: 16,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(earned ? Icons.emoji_events : Icons.lock_outline),
                          const SizedBox(height: 6),
                          Text(badge.$2, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: allBadges.length,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Progress Photos ðŸ“¸',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () => _addPhoto(context),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('Add Photo'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (progress.photoPaths.isEmpty)
              const GlassCard(
                child: Text('No progress photos yet. Add one to start your visual timeline.'),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: progress.photoPaths.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final path = progress.photoPaths[index];
                  return GestureDetector(
                    onTap: () {
                      if (progress.photoPaths.length >= 2) {
                        context.push('/photo-comparison', extra: progress.photoPaths);
                      }
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(path), fit: BoxFit.cover),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(value),
        ],
      ),
    );
  }

  Future<void> _showWeightDialog(BuildContext context) async {
    final weightController = TextEditingController();
    final noteController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Weight'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(weightController.text);
                if (value == null) return;
                await context.read<WeightProvider>().addWeightLog(value, note: noteController.text.trim());
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    weightController.dispose();
    noteController.dispose();
  }

  Future<void> _addPhoto(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    await context.read<ProgressProvider>().addProgressPhoto(picked.path);
  }
}

