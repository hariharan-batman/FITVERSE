import 'package:hive/hive.dart';

part 'meal_log_model.g.dart';

@HiveType(typeId: 1)
class MealLogModel extends HiveObject {
  @HiveField(0)
  String id = '';

  @HiveField(1)
  String foodId = '';

  @HiveField(2)
  String foodName = '';

  @HiveField(3)
  String mealType = 'snack';

  @HiveField(4)
  double servingGrams = 0;

  @HiveField(5)
  double calories = 0;

  @HiveField(6)
  double protein = 0;

  @HiveField(7)
  double carbs = 0;

  @HiveField(8)
  double fat = 0;

  @HiveField(9)
  DateTime loggedAt = DateTime.now();

  bool get isToday {
    final now = DateTime.now();
    return now.year == loggedAt.year &&
        now.month == loggedAt.month &&
        now.day == loggedAt.day;
  }
}
