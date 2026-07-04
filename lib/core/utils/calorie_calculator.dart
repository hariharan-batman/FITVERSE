import '../constants/app_constants.dart';

class CalorieCalculator {
  CalorieCalculator._();

  static double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
  }) {
    final male = (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    final female = (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;

    switch (gender.toLowerCase()) {
      case 'male':
        return male;
      case 'female':
        return female;
      default:
        return (male + female) / 2;
    }
  }

  static int calculateTdee({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String activityLevel,
    required String goal,
  }) {
    final bmr = calculateBmr(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
    );

    final multiplier = AppConstants.activityMultipliers[activityLevel] ?? 1.2;
    final maintenance = bmr * multiplier;

    final adjusted = switch (goal) {
      'weight_loss' => maintenance - 500,
      'muscle_gain' => maintenance + 300,
      _ => maintenance,
    };

    return adjusted.round().clamp(1200, 4500);
  }

  static Map<String, int> macroTargets({
    required int calorieTarget,
    required String goal,
  }) {
    final ratio = switch (goal) {
      'weight_loss' => {'protein': 0.30, 'carbs': 0.40, 'fat': 0.30},
      'muscle_gain' => {'protein': 0.35, 'carbs': 0.45, 'fat': 0.20},
      _ => {'protein': 0.25, 'carbs': 0.50, 'fat': 0.25},
    };

    final protein = ((calorieTarget * ratio['protein']!) / 4).round();
    final carbs = ((calorieTarget * ratio['carbs']!) / 4).round();
    final fat = ((calorieTarget * ratio['fat']!) / 9).round();

    return {
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }
}
