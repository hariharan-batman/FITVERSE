import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/hive_keys.dart';
import '../models/meal_log_model.dart';
import '../models/progress_model.dart';
import '../models/user_model.dart';
import '../models/weight_log_model.dart';
import '../models/workout_model.dart';

class HiveService {
  HiveService._();

  static final HiveService instance = HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(MealLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(WorkoutLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(WeightLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(ProgressModelAdapter());
    }

    if (!Hive.isBoxOpen(HiveKeys.usersBox)) {
      await Hive.openBox<UserModel>(HiveKeys.usersBox);
    }
    if (!Hive.isBoxOpen(HiveKeys.mealLogsBox)) {
      await Hive.openBox<MealLogModel>(HiveKeys.mealLogsBox);
    }
    if (!Hive.isBoxOpen(HiveKeys.workoutLogsBox)) {
      await Hive.openBox<WorkoutLogModel>(HiveKeys.workoutLogsBox);
    }
    if (!Hive.isBoxOpen(HiveKeys.weightLogsBox)) {
      await Hive.openBox<WeightLogModel>(HiveKeys.weightLogsBox);
    }
    if (!Hive.isBoxOpen(HiveKeys.progressBox)) {
      await Hive.openBox<ProgressModel>(HiveKeys.progressBox);
    }
    if (!Hive.isBoxOpen(HiveKeys.settingsBox)) {
      await Hive.openBox(HiveKeys.settingsBox);
    }
  }

  Box<T> getBox<T>(String name) => Hive.box<T>(name);

  Future<void> clearAll() async {
    await Future.wait([
      Hive.box<UserModel>(HiveKeys.usersBox).clear(),
      Hive.box<MealLogModel>(HiveKeys.mealLogsBox).clear(),
      Hive.box<WorkoutLogModel>(HiveKeys.workoutLogsBox).clear(),
      Hive.box<WeightLogModel>(HiveKeys.weightLogsBox).clear(),
      Hive.box<ProgressModel>(HiveKeys.progressBox).clear(),
      Hive.box(HiveKeys.settingsBox).clear(),
    ]);
  }
}
