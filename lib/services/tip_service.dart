import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/lenient_json.dart';
import '../models/meal_log_model.dart';
import '../models/user_model.dart';
import '../models/weight_log_model.dart';
import '../models/workout_model.dart';
import 'calorie_service.dart';

class TipService {
  List<Map<String, dynamic>> _allTips = [];

  Future<void> loadTips(BuildContext context) async {
    if (_allTips.isNotEmpty) return;

    try {
      final jsonString = await rootBundle.loadString(AppConstants.tipsPath);
      final decoded = decodeLenientJson(jsonString) as List<dynamic>;
      _allTips = decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      _allTips = [];
    }
  }

  List<String> generatePersonalizedTips({
    required UserModel user,
    required int todayCalories,
    required int todaySteps,
    required List<WeightLogModel> weightLogs,
    required List<WorkoutLogModel> recentWorkouts,
    required int currentStreak,
    required Map<String, double> todayMacros,
    int? variationSeed,
    int maxTips = 5,
  }) {
    final targets = CalorieService().getMacroTargets(user);
    final matched = <Map<String, dynamic>>[];

    final sortedWeightLogs = [...weightLogs]..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    final sortedWorkoutLogs = [...recentWorkouts]..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    for (final tip in _allTips) {
      final type = (tip['condition_type'] ?? '').toString();
      final value = (tip['condition_value'] as num?)?.toDouble() ?? 0;
      bool isMatch = false;

      switch (type) {
        case 'calories_deficit':
          isMatch = (user.dailyCalorieTarget - todayCalories) > value;
          break;
        case 'calories_surplus':
          isMatch = todayCalories > (user.dailyCalorieTarget + value);
          break;
        case 'calories_goal_met':
          isMatch = (todayCalories - user.dailyCalorieTarget).abs() <= 100;
          break;
        case 'steps_low':
          isMatch = todaySteps < 5000;
          break;
        case 'steps_moderate':
          isMatch = todaySteps >= 5000 && todaySteps <= 8000;
          break;
        case 'steps_high':
          isMatch = todaySteps > 10000;
          break;
        case 'weight_trending_down':
          isMatch = _weightTrend(sortedWeightLogs) == 'down';
          break;
        case 'weight_trending_up':
          isMatch = _weightTrend(sortedWeightLogs) == 'up';
          break;
        case 'weight_stable':
          isMatch = _weightTrend(sortedWeightLogs) == 'stable';
          break;
        case 'streak_high':
          isMatch = currentStreak > 7;
          break;
        case 'streak_broken':
          isMatch = currentStreak == 0;
          break;
        case 'workout_missed_2_days':
          final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
          isMatch = !sortedWorkoutLogs.any((w) => w.completedAt.isAfter(twoDaysAgo));
          break;
        case 'protein_low':
          isMatch = (todayMacros['protein'] ?? 0) < ((targets['protein'] ?? 0) * 0.7);
          break;
        case 'carbs_high':
          isMatch = (todayMacros['carbs'] ?? 0) > ((targets['carbs'] ?? 0) * 1.3);
          break;
        case 'fat_high':
          isMatch = (todayMacros['fat'] ?? 0) > ((targets['fat'] ?? 0) * 1.3);
          break;
        case 'rest_day_needed':
          final fourDaysAgo = DateTime.now().subtract(const Duration(days: 4));
          final recent = sortedWorkoutLogs.where((w) => w.completedAt.isAfter(fourDaysAgo)).toList();
          isMatch = recent.length >= 4;
          break;
      }

      if (isMatch) {
        matched.add(tip);
      }
    }

    matched.sort((a, b) {
      final pa = (a['priority'] as num?)?.toInt() ?? 3;
      final pb = (b['priority'] as num?)?.toInt() ?? 3;
      return pa.compareTo(pb);
    });

    final orderedTips = matched
        .map((e) => (e['tip_text'] ?? '').toString())
        .where((e) => e.isNotEmpty)
        .toList();

    if (orderedTips.isEmpty) {
      return const [];
    }

    final candidates = orderedTips.take(12).toList();
    if (candidates.length > 1) {
      final seed = variationSeed ?? DateTime.now().millisecondsSinceEpoch;
      candidates.shuffle(Random(seed));
    }

    return candidates.take(maxTips).toList();
  }

  String _weightTrend(List<WeightLogModel> logs) {
    if (logs.length < 3) return 'stable';
    final last3 = logs.take(3).toList();
    final diff = last3[0].weightKg - last3[2].weightKg;
    if (diff <= -0.5) return 'down';
    if (diff >= 0.5) return 'up';
    return 'stable';
  }
}
