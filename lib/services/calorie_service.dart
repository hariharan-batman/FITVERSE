import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/lenient_json.dart';
import '../data/foods_extra.dart';
import '../core/utils/calorie_calculator.dart';
import '../models/food_model.dart';
import '../models/meal_log_model.dart';
import '../models/user_model.dart';

class CalorieService {
  List<FoodModel> _allFoods = [];

  List<FoodModel> get allFoods => _allFoods;

  Future<void> loadFoods(BuildContext context) async {
    if (_allFoods.isNotEmpty) return;

    try {
      final jsonString = await rootBundle.loadString(AppConstants.foodsPath);
      final decoded = decodeLenientJson(jsonString) as List<dynamic>;
      final baseFoods = decoded
          .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final extras = extraFoodsJson
          .map((e) => FoodModel.fromJson(e))
          .toList();

      final merged = <String, FoodModel>{
        for (final food in baseFoods) food.id: food,
      };
      for (final food in extras) {
        merged[food.id] = food;
      }

      _allFoods = merged.values.toList();
    } catch (_) {
      _allFoods = [];
    }
  }

  List<FoodModel> searchFoods(
    String query, {
    int limit = 80,
    String dietFilter = 'all',
  }) {
    if (_allFoods.isEmpty) return [];
    final q = query.trim().toLowerCase();
    final filteredFoods = _applyDietFilter(_allFoods, dietFilter);

    if (q.isEmpty) {
      final sorted = [...filteredFoods]..sort((a, b) => a.name.compareTo(b.name));
      return sorted.take(limit).toList();
    }

    final startsWithName = <FoodModel>[];
    final containsName = <FoodModel>[];
    final containsCategory = <FoodModel>[];

    for (final food in filteredFoods) {
      final name = food.name.toLowerCase();
      final category = food.category.toLowerCase();
      if (name.startsWith(q)) {
        startsWithName.add(food);
      } else if (name.contains(q)) {
        containsName.add(food);
      } else if (category.contains(q)) {
        containsCategory.add(food);
      }
    }

    final merged = [...startsWithName, ...containsName, ...containsCategory]
      ..sort((a, b) => a.name.compareTo(b.name));
    return merged.take(limit).toList();
  }

  List<FoodModel> getFoodsByCategory(
    String category, {
    String dietFilter = 'all',
  }) {
    final filteredFoods = _applyDietFilter(_allFoods, dietFilter);
    if (category.toLowerCase() == 'all') return List<FoodModel>.from(filteredFoods);
    return filteredFoods
        .where((f) => f.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  List<FoodModel> _applyDietFilter(List<FoodModel> source, String dietFilter) {
    switch (dietFilter.toLowerCase()) {
      case 'veg':
      case 'vegetarian':
        return source.where((f) => f.isVegetarian).toList();
      case 'nonveg':
      case 'non_veg':
      case 'non-veg':
        return source.where((f) => !f.isVegetarian).toList();
      case 'vegan':
        return source.where((f) => f.isVegan).toList();
      default:
        return List<FoodModel>.from(source);
    }
  }

  Map<String, double> calculateTodayMacros(List<MealLogModel> logs) {
    final now = DateTime.now();
    final todayLogs = logs.where((log) {
      return log.loggedAt.year == now.year &&
          log.loggedAt.month == now.month &&
          log.loggedAt.day == now.day;
    });

    return {
      'calories': todayLogs.fold<double>(0, (sum, l) => sum + l.calories),
      'protein': todayLogs.fold<double>(0, (sum, l) => sum + l.protein),
      'carbs': todayLogs.fold<double>(0, (sum, l) => sum + l.carbs),
      'fat': todayLogs.fold<double>(0, (sum, l) => sum + l.fat),
    };
  }

  Map<String, double> getMacroTargets(UserModel user) {
    final target = CalorieCalculator.macroTargets(
      calorieTarget: user.dailyCalorieTarget,
      goal: user.goal,
    );
    return {
      'protein': target['protein']!.toDouble(),
      'carbs': target['carbs']!.toDouble(),
      'fat': target['fat']!.toDouble(),
    };
  }

  double calculateBMR(UserModel user) {
    return CalorieCalculator.calculateBmr(
      weightKg: user.weightKg,
      heightCm: user.heightCm,
      age: user.age,
      gender: user.gender,
    );
  }

  int calculateTDEE(UserModel user) {
    return CalorieCalculator.calculateTdee(
      weightKg: user.weightKg,
      heightCm: user.heightCm,
      age: user.age,
      gender: user.gender,
      activityLevel: user.activityLevel,
      goal: user.goal,
    );
  }
}
