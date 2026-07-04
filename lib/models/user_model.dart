import 'package:hive/hive.dart';

import '../core/utils/calorie_calculator.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id = '';

  @HiveField(1)
  String name = '';

  @HiveField(2)
  int age = 0;

  @HiveField(3)
  double weightKg = 0;

  @HiveField(4)
  double heightCm = 0;

  @HiveField(5)
  String gender = 'other';

  @HiveField(6)
  String goal = 'maintenance';

  @HiveField(7)
  int dailyCalorieTarget = 2000;

  @HiveField(8)
  int dailyStepGoal = 8000;

  @HiveField(9)
  String activityLevel = 'moderate';

  @HiveField(10)
  bool onboardingComplete = false;

  @HiveField(11)
  DateTime createdAt = DateTime.now();

  double get bmi {
    final meters = heightCm / 100;
    if (meters <= 0) return 0;
    return weightKg / (meters * meters);
  }

  int get tdee {
    return CalorieCalculator.calculateTdee(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
      activityLevel: activityLevel,
      goal: goal,
    );
  }
}
