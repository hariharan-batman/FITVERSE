import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_keys.dart';
import '../models/food_model.dart';
import '../models/meal_log_model.dart';
import '../services/calorie_service.dart';

class CalorieProvider extends ChangeNotifier {
  List<MealLogModel> _todayLogs = [];

  List<MealLogModel> get todayLogs => _todayLogs;

  Map<String, double> get todayMacros => CalorieService().calculateTodayMacros(_todayLogs);
  double get todayCalories => todayMacros['calories'] ?? 0;

  Future<void> loadTodayLogs() async {
    final box = Hive.box<MealLogModel>(HiveKeys.mealLogsBox);
    final today = DateTime.now();
    _todayLogs = box.values
        .where(
          (log) =>
              log.loggedAt.year == today.year &&
              log.loggedAt.month == today.month &&
              log.loggedAt.day == today.day,
        )
        .toList()
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    notifyListeners();
  }

  Future<void> addFoodLog({
    required FoodModel food,
    required String mealType,
    required double grams,
  }) async {
    final adjusted = food.adjustedForServing(grams);
    final log = MealLogModel()
      ..id = const Uuid().v4()
      ..foodId = food.id
      ..foodName = food.name
      ..mealType = mealType
      ..servingGrams = grams
      ..calories = adjusted.calories
      ..protein = adjusted.protein
      ..carbs = adjusted.carbs
      ..fat = adjusted.fat
      ..loggedAt = DateTime.now();

    final box = Hive.box<MealLogModel>(HiveKeys.mealLogsBox);
    await box.add(log);
    _todayLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> addCustomLog({
    required String name,
    required String mealType,
    required double calories,
    required double protein,
    required double carbs,
    required double fat,
    double servingGrams = 100,
  }) async {
    final log = MealLogModel()
      ..id = const Uuid().v4()
      ..foodId = 'custom'
      ..foodName = name
      ..mealType = mealType
      ..servingGrams = servingGrams
      ..calories = calories
      ..protein = protein
      ..carbs = carbs
      ..fat = fat
      ..loggedAt = DateTime.now();

    final box = Hive.box<MealLogModel>(HiveKeys.mealLogsBox);
    await box.add(log);
    _todayLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> deleteLog(String logId) async {
    final box = Hive.box<MealLogModel>(HiveKeys.mealLogsBox);
    dynamic targetKey;
    for (final key in box.keys) {
      if (box.get(key)?.id == logId) {
        targetKey = key;
        break;
      }
    }
    if (targetKey != null) {
      await box.delete(targetKey);
    }

    _todayLogs.removeWhere((l) => l.id == logId);
    notifyListeners();
  }

  List<MealLogModel> getLogsForDate(DateTime date) {
    final box = Hive.box<MealLogModel>(HiveKeys.mealLogsBox);
    return box.values
        .where(
          (log) =>
              log.loggedAt.year == date.year &&
              log.loggedAt.month == date.month &&
              log.loggedAt.day == date.day,
        )
        .toList();
  }
}
