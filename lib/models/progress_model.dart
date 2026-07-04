import 'package:hive/hive.dart';

part 'progress_model.g.dart';

@HiveType(typeId: 4)
class ProgressModel extends HiveObject {
  @HiveField(0)
  String id = '';

  @HiveField(1)
  int currentStreak = 0;

  @HiveField(2)
  int longestStreak = 0;

  @HiveField(3)
  DateTime lastActiveDate = DateTime.now();

  @HiveField(4)
  List<String> badgeIds = [];

  @HiveField(5)
  int totalWorkoutsCompleted = 0;

  @HiveField(6)
  int totalCaloriesLogged = 0;

  @HiveField(7)
  List<String> progressPhotosPaths = [];
}
