import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_keys.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../services/workout_service.dart';

class WorkoutProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _weeklyPlan = [];
  List<WorkoutLogModel> _logs = [];
  bool _isLoading = false;
  int _generationCount = 0;

  List<Map<String, dynamic>> get weeklyPlan => _weeklyPlan;
  List<WorkoutLogModel> get logs => _logs;
  bool get isLoading => _isLoading;

  Future<void> generatePlan(UserModel user, WorkoutService service) async {
    _isLoading = true;
    notifyListeners();
    _generationCount++;
    _weeklyPlan = service.generateWeeklyPlan(
      user,
      variationSeed: DateTime.now().microsecondsSinceEpoch + _generationCount,
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> completeWorkout({
    required String planName,
    required List<String> exerciseIds,
    required int caloriesBurned,
    required int durationMinutes,
  }) async {
    final log = WorkoutLogModel()
      ..id = const Uuid().v4()
      ..planName = planName
      ..exerciseIds = exerciseIds
      ..totalCaloriesBurned = caloriesBurned
      ..durationMinutes = durationMinutes
      ..completedAt = DateTime.now()
      ..isCompleted = true;

    await Hive.box<WorkoutLogModel>(HiveKeys.workoutLogsBox).add(log);
    _logs.insert(0, log);
    notifyListeners();
  }

  Future<void> loadLogs() async {
    _logs = Hive.box<WorkoutLogModel>(HiveKeys.workoutLogsBox).values.toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    notifyListeners();
  }

  bool wasCompletedToday(String dayName) {
    final today = DateTime.now();
    return _logs.any(
      (log) =>
          log.completedAt.year == today.year &&
          log.completedAt.month == today.month &&
          log.completedAt.day == today.day &&
          log.planName.toLowerCase().contains(dayName.toLowerCase()),
    );
  }
}
