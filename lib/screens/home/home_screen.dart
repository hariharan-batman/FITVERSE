import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/calorie_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/step_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/weight_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/tip_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/animated_progress_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/tilt_card_3d.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutService _workoutService = WorkoutService();
  final TipService _tipService = TipService();
  final SpeechToText _speech = SpeechToText();

  bool _isListening = false;
  String _heardText = '';
  List<String> _tips = const [];
  int _tipRefreshCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final user = context.read<UserProvider>().user;
    if (user == null) return;

    await _tipService.loadTips(context);
    await _workoutService.loadWorkouts(context);

    final workoutProvider = context.read<WorkoutProvider>();
    if (workoutProvider.weeklyPlan.isEmpty) {
      await workoutProvider.generatePlan(user, _workoutService);
    }

    await context.read<StepProvider>().startTracking();
    await _refreshTips();
  }

  Future<void> _refreshTips() async {
    final user = context.read<UserProvider>().user;
    if (user == null) return;

    final caloriesProvider = context.read<CalorieProvider>();
    final weightProvider = context.read<WeightProvider>();
    final workoutProvider = context.read<WorkoutProvider>();
    final progress = context.read<ProgressProvider>();
    final stepProvider = context.read<StepProvider>();

    _tipRefreshCount++;
    setState(() {
      _tips = _tipService.generatePersonalizedTips(
        user: user,
        todayCalories: caloriesProvider.todayCalories.round(),
        todaySteps: stepProvider.steps,
        weightLogs: weightProvider.logs,
        recentWorkouts: workoutProvider.logs,
        currentStreak: progress.streak,
        todayMacros: caloriesProvider.todayMacros,
        variationSeed: DateTime.now().millisecondsSinceEpoch + _tipRefreshCount,
      );
    });
  }

  Future<void> _startVoice() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required for voice commands.')),
      );
      return;
    }

    final available = await _speech.initialize();
    if (!available || !mounted) return;

    setState(() {
      _isListening = true;
      _heardText = '';
    });

    await _speech.listen(
      onResult: (result) {
        setState(() => _heardText = result.recognizedWords);
        if (result.finalResult) {
          _speech.stop();
          setState(() => _isListening = false);
          _handleVoiceCommand(result.recognizedWords);
        }
      },
      listenFor: const Duration(seconds: 6),
    );
  }

  void _handleVoiceCommand(String command) {
    final lower = command.toLowerCase();
    if (lower.contains('log') && lower.contains('food')) {
      context.go('/food-search');
    } else if (lower.contains('start workout')) {
      context.go('/home/workout');
    } else if (lower.contains('calorie') || lower.contains('calories')) {
      context.go('/home/calories');
    } else if (lower.contains('weight')) {
      _showWeightLogDialog(context);
    } else if (lower.contains('water')) {
      final amount = _extractWaterMl(lower) ?? 250;
      context.read<ProgressProvider>().addWaterMl(amount);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logged ${amount}ml water.')),
      );
    } else if (lower.contains('refresh') && (lower.contains('tip') || lower.contains('tips'))) {
      _refreshTips();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tips refreshed.')),
      );
    } else if (lower.contains('tips') || lower.contains('tip')) {
      context.go('/tips');
    } else if (lower.contains('non veg') || lower.contains('non-veg')) {
      context.go('/food-search?diet=nonveg');
    } else if (lower.contains('veg')) {
      context.go('/food-search?diet=veg');
    } else if (lower.contains('open') && lower.contains('alarm')) {
      context.push('/voice-alarm');
    } else if (lower.contains('alarm')) {
      final encoded = Uri.encodeQueryComponent(command);
      context.push('/voice-alarm?command=$encoded');
    } else if (lower.contains('news')) {
      context.go('/news');
    } else if (lower.contains('progress')) {
      context.go('/home/progress');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Say: 'log food', 'log water 500', or 'set alarm 6 am'")),
      );
    }
  }

  int? _extractWaterMl(String command) {
    final match = RegExp(r'(\d{2,4})').firstMatch(command);
    if (match == null) return null;
    final value = int.tryParse(match.group(1) ?? '');
    if (value == null || value < 50 || value > 2500) return null;
    return value;
  }

  Future<void> _showWeightLogDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Weight'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Weight in kg'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(controller.text);
                if (value == null) return;
                await context.read<WeightProvider>().addWeightLog(value);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showWaterLogDialog(BuildContext context) async {
    final customController = TextEditingController();
    int quickMl = 250;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Log Water Intake'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quick add'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [250, 500, 750, 1000].map((ml) {
                      return ml;
                    }).map((ml) {
                      return ChoiceChip(
                        label: Text('${ml}ml'),
                        selected: quickMl == ml,
                        onSelected: (_) => setDialogState(() => quickMl = ml),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: customController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Custom ml (optional)',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final custom = int.tryParse(customController.text.trim());
                    final amount = (custom != null && custom > 0) ? custom : quickMl;
                    await context.read<ProgressProvider>().addWaterMl(amount);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    customController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final calories = context.watch<CalorieProvider>();
    final steps = context.watch<StepProvider>();
    final weight = context.watch<WeightProvider>();
    final workout = context.watch<WorkoutProvider>();
    final progress = context.watch<ProgressProvider>();

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Create your profile to continue.')));
    }

    final macros = calories.todayMacros;
    final dayPlan = _todayPlan(workout.weeklyPlan);
    final percent =
      (calories.todayCalories / user.dailyCalorieTarget).clamp(0.0, 1.0).toDouble();
    final waterMl = progress.todayWaterMl;
    final waterProgress =
      (waterMl / AppConstants.dailyWaterGoalMl).clamp(0.0, 1.0).toDouble();
    final waterText = waterMl <= 0 ? '--' : '${(waterMl / 1000).toStringAsFixed(1)} L';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'FitVerse',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'Orbitron',
                fontWeight: FontWeight.w700,
              ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.go('/home/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _startVoice,
        backgroundColor: AppColors.neonBlue,
        child: Icon(
          _isListening ? Icons.mic : Icons.mic_none,
          color: Colors.black,
        ),
      ).animate(target: _isListening ? 1 : 0).scale(duration: 500.ms, begin: const Offset(1, 1.15)),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<CalorieProvider>().loadTodayLogs();
          await context.read<WorkoutProvider>().loadLogs();
          await context.read<WeightProvider>().loadLogs();
          await _refreshTips();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good ${FitDateUtils.partOfDay(DateTime.now())}, ${user.name}! ðŸ‘‹',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Orbitron'),
              ),
              const SizedBox(height: 4),
              Text(
                'Today is ${FitDateUtils.formatDate(DateTime.now())}  â€¢  Day ${progress.streak} streak ðŸ”¥',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircularPercentIndicator(
                          radius: 68,
                          lineWidth: 10,
                          percent: percent,
                          progressColor: AppColors.neonBlue,
                          backgroundColor: AppColors.surfaceVariant,
                          circularStrokeCap: CircularStrokeCap.round,
                          center: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${calories.todayCalories.round()}'),
                              Text(
                                '/ ${user.dailyCalorieTarget}',
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => context.go('/food-search'),
                                  child: const Text('Add Food'),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _macroPill('P', macros['protein'] ?? 0, AppColors.neonGreen),
                              const SizedBox(height: 6),
                              _macroPill('C', macros['carbs'] ?? 0, AppColors.neonBlue),
                              const SizedBox(height: 6),
                              _macroPill('F', macros['fat'] ?? 0, AppColors.neonOrange),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 180,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SizedBox(
                      width: 180,
                      child: StatCard(
                        icon: Icons.directions_walk,
                        title: 'Steps',
                        value: '${steps.steps}',
                        subtitle: '/ ${user.dailyStepGoal}',
                        color: AppColors.neonBlue,
                        progress: (steps.steps / user.dailyStepGoal).clamp(0, 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 180,
                      child: StatCard(
                        icon: Icons.local_drink_outlined,
                        title: 'Water',
                        value: waterText,
                        subtitle: '/ ${(AppConstants.dailyWaterGoalMl / 1000).toStringAsFixed(1)} L',
                        color: AppColors.neonPurple,
                        progress: waterProgress,
                        onTap: () => _showWaterLogDialog(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 180,
                      child: StatCard(
                        icon: Icons.fitness_center,
                        title: 'Workout',
                        value: dayPlan?['isRestDay'] == true
                            ? 'Rest Day'
                            : (dayPlan?['name']?.toString() ?? 'Plan Pending'),
                        subtitle: 'Today',
                        color: AppColors.neonGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 180,
                      child: StatCard(
                        icon: Icons.monitor_weight_outlined,
                        title: 'Weight',
                        value: weight.latestLog != null
                            ? '${weight.latestLog!.weightKg.toStringAsFixed(1)} kg'
                            : '--',
                        subtitle: 'Trend: ${weight.weightTrend}',
                        color: AppColors.neonOrange,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TiltCard3D(
                child: GlassCard(
                  child: dayPlan == null
                      ? const Text('No workout generated yet.')
                      : dayPlan['isRestDay'] == true
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rest Day',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                                ),
                                const SizedBox(height: 8),
                                Text(dayPlan['tip']?.toString() ?? 'Active recovery walk.'),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dayPlan['name']?.toString() ?? 'Today\'s Workout',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                                ),
                                const SizedBox(height: 8),
                                Text('${dayPlan['exerciseCount'] ?? 0} exercises â€¢ ~${dayPlan['estimatedCalories'] ?? 0} cal'),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () => context.push('/workout-detail', extra: dayPlan),
                                  child: const Text('Start Workout'),
                                ),
                              ],
                            ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Today\'s Tips ðŸ’¡',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Orbitron'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _refreshTips(),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...(_tips.take(3).map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline, color: AppColors.neonGreen),
                        const SizedBox(width: 10),
                        Expanded(child: Text(tip)),
                      ],
                    ),
                  ),
                ),
              )),
              const SizedBox(height: 8),
              Text(
                'Quick Log',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  ('Breakfast', 'breakfast'),
                  ('Lunch', 'lunch'),
                  ('Dinner', 'dinner'),
                  ('Snack', 'snack'),
                ].map((entry) {
                  return _QuickLogButton(label: entry.$1, mealType: entry.$2);
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Voice Commands',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...AppConstants.voiceCommandExamples.take(8).map(
                          (command) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('- $command'),
                          ),
                        ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => context.push('/voice-alarm'),
                        child: const Text('Open Voice Alarm Page'),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isListening) ...[
                const SizedBox(height: 14),
                GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.mic, color: AppColors.neonBlue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _heardText.isEmpty ? 'Listening...' : _heardText,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic>? _todayPlan(List<Map<String, dynamic>> weeklyPlan) {
    final today = DateTime.now();
    final day = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][today.weekday - 1];

    for (final item in weeklyPlan) {
      if ((item['day'] ?? '') == day) {
        return item;
      }
    }
    return null;
  }

  Widget _macroPill(String label, double value, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label ${value.round()}g',
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _QuickLogButton extends StatelessWidget {
  const _QuickLogButton({required this.label, required this.mealType});

  final String label;
  final String mealType;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => context.go('/food-search?meal=$mealType'),
      icon: const Icon(Icons.add),
      label: Text('Log $label'),
    );
  }
}

