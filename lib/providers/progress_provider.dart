import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_keys.dart';
import '../models/meal_log_model.dart';
import '../models/progress_model.dart';
import '../models/workout_model.dart';

class ProgressProvider extends ChangeNotifier {
  ProgressModel? _progress;

  ProgressModel? get progress => _progress;
  int get streak => _progress?.currentStreak ?? 0;
  int get totalWorkouts => _progress?.totalWorkoutsCompleted ?? 0;
  List<String> get badges => _progress?.badgeIds ?? [];
  List<String> get photoPaths => _progress?.progressPhotosPaths ?? [];
  int get todayWaterMl => getWaterForDate(DateTime.now());

  Future<void> loadProgress() async {
    final box = Hive.box<ProgressModel>(HiveKeys.progressBox);
    if (box.isEmpty) {
      _progress = ProgressModel()
        ..id = const Uuid().v4()
        ..currentStreak = 0
        ..longestStreak = 0
        ..lastActiveDate = DateTime.now().subtract(const Duration(days: 1))
        ..badgeIds = []
        ..totalWorkoutsCompleted = 0
        ..totalCaloriesLogged = 0
        ..progressPhotosPaths = [];
      await box.add(_progress!);
    } else {
      _progress = box.values.first;
    }
    notifyListeners();
  }

  Future<void> recordActivity() async {
    if (_progress == null) return;

    final today = DateTime.now();
    final last = _progress!.lastActiveDate;
    final todayDate = DateTime(today.year, today.month, today.day);
    final lastDate = DateTime(last.year, last.month, last.day);
    final daysDiff = todayDate.difference(lastDate).inDays;

    if (_progress!.currentStreak == 0) {
      _progress!.currentStreak = 1;
    } else if (daysDiff == 1) {
      _progress!.currentStreak++;
    } else if (daysDiff > 1) {
      _progress!.currentStreak = 1;
    }

    if (_progress!.currentStreak > _progress!.longestStreak) {
      _progress!.longestStreak = _progress!.currentStreak;
    }

    _progress!.lastActiveDate = today;
    _checkAndAwardBadges();
    await _progress!.save();
    notifyListeners();
  }

  Future<void> incrementWorkoutCompletion() async {
    if (_progress == null) return;
    _progress!.totalWorkoutsCompleted += 1;
    _checkAndAwardBadges();
    await _progress!.save();
    notifyListeners();
  }

  Future<void> addCaloriesLogged(int calories) async {
    if (_progress == null) return;
    _progress!.totalCaloriesLogged += calories;
    _checkAndAwardBadges();
    await _progress!.save();
    notifyListeners();
  }

  void _checkAndAwardBadges() {
    final b = _progress!.badgeIds;
    if (_progress!.currentStreak >= 7 && !b.contains('week_warrior')) {
      b.add('week_warrior');
    }
    if (_progress!.currentStreak >= 30 && !b.contains('month_master')) {
      b.add('month_master');
    }
    if (_progress!.totalWorkoutsCompleted >= 1 && !b.contains('first_workout')) {
      b.add('first_workout');
    }
    if (_progress!.totalWorkoutsCompleted >= 10 && !b.contains('ten_workouts')) {
      b.add('ten_workouts');
    }
    if (_progress!.totalWorkoutsCompleted >= 50 && !b.contains('fifty_workouts')) {
      b.add('fifty_workouts');
    }
    _progress!.badgeIds = b;
  }

  Future<void> addProgressPhoto(String localPath) async {
    _progress?.progressPhotosPaths.add(localPath);
    await _progress?.save();
    notifyListeners();
  }

  Future<void> removeProgressPhoto(String path) async {
    _progress?.progressPhotosPaths.remove(path);
    await _progress?.save();
    notifyListeners();
  }

  int getWaterForDate(DateTime date) {
    final box = Hive.box(HiveKeys.settingsBox);
    final key = _waterKeyForDate(date);
    return (box.get(key) as int?) ?? 0;
  }

  Future<void> addWaterMl(int amountMl) async {
    if (amountMl <= 0) return;
    final box = Hive.box(HiveKeys.settingsBox);
    final key = _waterKeyForDate(DateTime.now());
    final current = (box.get(key) as int?) ?? 0;
    await box.put(key, current + amountMl);
    notifyListeners();
  }

  Future<void> setTodayWaterMl(int amountMl) async {
    final box = Hive.box(HiveKeys.settingsBox);
    final key = _waterKeyForDate(DateTime.now());
    await box.put(key, amountMl < 0 ? 0 : amountMl);
    notifyListeners();
  }

  Map<String, dynamic> getWeeklyReport(
    List<WorkoutLogModel> workoutLogs,
    List<MealLogModel> mealLogs,
  ) {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekWorkouts = workoutLogs.where((l) => l.completedAt.isAfter(weekAgo)).toList();
    final weekMeals = mealLogs.where((l) => l.loggedAt.isAfter(weekAgo)).toList();

    return {
      'workouts_completed': weekWorkouts.length,
      'calories_burned': weekWorkouts.fold<int>(0, (s, l) => s + l.totalCaloriesBurned),
      'avg_daily_calories': weekMeals.isEmpty
          ? 0.0
          : weekMeals.fold<double>(0.0, (s, l) => s + l.calories) / 7,
      'active_days': weekWorkouts.map((l) => l.completedAt.day).toSet().length,
      'streak': _progress?.currentStreak ?? 0,
    };
  }

  String _waterKeyForDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return 'water_${y}${m}${d}';
  }
}
