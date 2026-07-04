import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/user_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/workout_service.dart';
import '../../widgets/glass_card.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final WorkoutService _service = WorkoutService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<UserProvider>().user;
    if (user == null) return;
    await _service.loadWorkouts(context);
    final provider = context.read<WorkoutProvider>();
    if (provider.weeklyPlan.isEmpty) {
      await provider.generatePlan(user, _service);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Plan'),
      ),
      body: user == null
          ? const Center(child: Text('Set up profile first.'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    children: [
                      Text(
                        'This Week',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                      ),
                      const Spacer(),
                      Text(
                        FitDateUtils.formatWeekRange(DateTime.now()),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: provider.weeklyPlan.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: provider.weeklyPlan.length,
                          itemBuilder: (context, index) {
                            final dayPlan = provider.weeklyPlan[index];
                            final dayName = (dayPlan['day'] ?? '').toString();
                            final isToday = dayName == [
                              'Monday',
                              'Tuesday',
                              'Wednesday',
                              'Thursday',
                              'Friday',
                              'Saturday',
                              'Sunday',
                            ][DateTime.now().weekday - 1];
                            final isRest = dayPlan['isRestDay'] == true;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                borderColor: isToday ? AppColors.neonBlue : null,
                                onTap: () => context.push('/workout-detail', extra: dayPlan),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 92,
                                      color: isRest ? AppColors.textSecondary : AppColors.neonBlue,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dayName.substring(0, 3).toUpperCase(),
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontFamily: 'Orbitron',
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isRest ? 'Rest Day' : (dayPlan['name']?.toString() ?? 'Workout'),
                                            style: const TextStyle(fontWeight: FontWeight.w700),
                                          ),
                                          const SizedBox(height: 4),
                                          if (!isRest)
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 6,
                                              children: ((dayPlan['muscleGroups'] as List<dynamic>? ?? const [])
                                                      .take(4)
                                                      .map((e) => e.toString()))
                                                  .map(
                                                    (g) => Chip(
                                                      label: Text(g),
                                                      visualDensity: VisualDensity.compact,
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isRest
                                                ? (dayPlan['tip']?.toString() ?? '')
                                                : '${dayPlan['exerciseCount']} exercises • ~${dayPlan['estimatedDuration']} min',
                                            style: const TextStyle(color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (provider.wasCompletedToday(dayName))
                                      const Icon(Icons.check_circle, color: AppColors.neonGreen),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () async {
                              await provider.generatePlan(user, _service);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('New workout plan generated.')),
                              );
                            },
                      child: const Text('Generate New Plan'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
