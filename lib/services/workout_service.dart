import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/lenient_json.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';

class WorkoutService {
  Map<String, List<ExerciseModel>> _allWorkouts = {};

  Future<void> loadWorkouts(BuildContext context) async {
    if (_allWorkouts.isNotEmpty) return;

    try {
      final jsonString = await rootBundle.loadString(AppConstants.workoutsPath);
      final decoded = decodeLenientJson(jsonString) as Map<String, dynamic>;
      _allWorkouts = {
        'beginner': (decoded['beginner'] as List<dynamic>? ?? const [])
            .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        'intermediate':
            (decoded['intermediate'] as List<dynamic>? ?? const [])
                .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
                .toList(),
        'advanced': (decoded['advanced'] as List<dynamic>? ?? const [])
            .map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      };
    } catch (_) {
      _allWorkouts = {
        'beginner': [],
        'intermediate': [],
        'advanced': [],
      };
    }
  }

  List<ExerciseModel> getExercisesForLevel(String level) {
    return List<ExerciseModel>.from(_allWorkouts[level] ?? const []);
  }

  List<Map<String, dynamic>> generateWeeklyPlan(
    UserModel user, {
    int? variationSeed,
  }) {
    final level = _levelFromUser(user);
    final exercises = getExercisesForLevel(level);
    final baseSeed = variationSeed ?? DateTime.now().millisecondsSinceEpoch;

    final split = switch (user.goal) {
      'weight_loss' => [
          'Full Body Blast',
          'Cardio + Core',
          'Full Body Strength',
          'Conditioning Circuit',
        ],
      'muscle_gain' => [
          'Push Day',
          'Pull Day',
          'Leg Day',
          'Upper Hypertrophy',
          'Lower Power',
        ],
      _ => [
          'Full Body A',
          'Full Body B',
          'Mobility + Strength',
        ],
    };

    final workoutDays = split.length;
    final dayNames = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final plans = <Map<String, dynamic>>[];
    int splitIndex = 0;

    for (var i = 0; i < dayNames.length; i++) {
      final isWorkoutDay = switch (user.goal) {
        'muscle_gain' => i != 2 && i != 6,
        'weight_loss' => i == 0 || i == 1 || i == 3 || i == 5,
        _ => i == 0 || i == 2 || i == 5,
      };

      if (!isWorkoutDay) {
        plans.add({
          'day': dayNames[i],
          'isRestDay': true,
          'tip': 'Active recovery: 20 min walk and mobility work.',
        });
        continue;
      }

      final planName = split[splitIndex % workoutDays];
      splitIndex++;

      final selected = _selectExercisesForPlan(
        exercises: exercises,
        goal: user.goal,
        planName: planName,
        variationSeed: baseSeed + (i * 31),
      );

      final estCalories = selected.fold<int>(
        0,
        (sum, e) => sum + (e.caloriesPerSet * e.sets),
      );
      final estMinutes = selected.fold<int>(
        0,
        (sum, e) => sum + (e.sets * 2) + ((e.sets - 1) * (e.restSeconds ~/ 60)),
      );

      plans.add({
        'day': dayNames[i],
        'name': planName,
        'exercises': selected,
        'exerciseCount': selected.length,
        'estimatedCalories': estCalories,
        'estimatedDuration': estMinutes,
        'muscleGroups': selected.map((e) => e.muscleGroup).toSet().toList(),
        'isRestDay': false,
      });
    }

    return plans;
  }

  int calculateCaloriesBurned(
    List<ExerciseModel> exercises,
    int durationMinutes,
    UserModel user,
  ) {
    final base = exercises.fold<int>(
      0,
      (sum, e) => sum + (e.caloriesPerSet * e.sets),
    );
    final adjusted = base * (user.weightKg / 70);
    final hasCardio = exercises.any((e) => e.muscleGroup.toLowerCase() == 'cardio');
    final cardioBonus = hasCardio ? durationMinutes * 4 : 0;
    return (adjusted + cardioBonus).round();
  }

  String getRecoveryAdvice(List<WorkoutLogModel> recentLogs) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final weekLogs = recentLogs
        .where((l) => l.completedAt.isAfter(weekAgo))
        .toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    if (weekLogs.isEmpty) {
      return 'Start with a light 20-minute session to rebuild momentum.';
    }

    final daysSet = weekLogs
        .map((l) => DateTime(l.completedAt.year, l.completedAt.month, l.completedAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int consecutive = 1;
    for (var i = 0; i < daysSet.length - 1; i++) {
      final diff = daysSet[i].difference(daysSet[i + 1]).inDays;
      if (diff == 1) {
        consecutive++;
      } else {
        break;
      }
    }

    if (consecutive >= 4) {
      return 'You have trained 4 days in a row. Take an active recovery day.';
    }

    final lastWorkout = weekLogs.first.completedAt;
    if (now.difference(lastWorkout).inDays >= 3) {
      return 'No workouts for 3 days. Start again with your easiest session.';
    }

    return 'Recovery looks balanced. Keep your next scheduled session moderate.';
  }

  String _levelFromUser(UserModel user) {
    switch (user.activityLevel) {
      case 'sedentary':
      case 'light':
        return 'beginner';
      case 'very_active':
        return 'advanced';
      default:
        return 'intermediate';
    }
  }

  List<ExerciseModel> _selectExercisesForPlan({
    required List<ExerciseModel> exercises,
    required String goal,
    required String planName,
    required int variationSeed,
  }) {
    if (exercises.isEmpty) return [];

    final preferredGroups = _groupsForPlan(planName, goal);
    final filtered = exercises.where((e) => preferredGroups.contains(e.muscleGroup)).toList();
    final source = filtered.isNotEmpty ? filtered : exercises;

    final count = goal == 'maintenance' ? 5 : 6;
    if (source.length <= count) return List<ExerciseModel>.from(source);

    final random = Random(variationSeed ^ planName.hashCode ^ goal.hashCode);
    final shuffled = List<ExerciseModel>.from(source)..shuffle(random);
    return shuffled.take(count).toList();
  }

  Set<String> _groupsForPlan(String planName, String goal) {
    final name = planName.toLowerCase();
    if (name.contains('push')) {
      return {'Chest', 'Shoulders', 'Arms'};
    }
    if (name.contains('pull')) {
      return {'Back', 'Arms', 'Core'};
    }
    if (name.contains('leg')) {
      return {'Legs', 'Core', 'Cardio'};
    }
    if (name.contains('cardio') || name.contains('conditioning')) {
      return {'Cardio', 'Core', 'Legs'};
    }
    if (goal == 'muscle_gain') {
      return {'Chest', 'Back', 'Legs', 'Shoulders', 'Arms'};
    }
    return {'Chest', 'Back', 'Legs', 'Core', 'Cardio'};
  }
}
