import 'package:hive/hive.dart';

part 'workout_model.g.dart';

class ExerciseModel {
  ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.videoPlaceholder,
    required this.sets,
    required this.restSeconds,
    required this.caloriesPerSet,
    required this.reps,
    required this.instructions,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String videoPlaceholder;
  final int sets;
  final int restSeconds;
  final int caloriesPerSet;
  final String reps;
  final List<String> instructions;

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      muscleGroup: (json['muscle_group'] ?? '').toString(),
      equipment: (json['equipment'] ?? '').toString(),
      videoPlaceholder: (json['video_placeholder'] ?? '').toString(),
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      restSeconds: (json['rest_seconds'] as num?)?.toInt() ?? 60,
      caloriesPerSet: (json['calories_per_set'] as num?)?.toInt() ?? 8,
      reps: (json['reps'] ?? '').toString(),
      instructions: (json['instructions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscle_group': muscleGroup,
      'equipment': equipment,
      'video_placeholder': videoPlaceholder,
      'sets': sets,
      'rest_seconds': restSeconds,
      'calories_per_set': caloriesPerSet,
      'reps': reps,
      'instructions': instructions,
    };
  }
}

@HiveType(typeId: 2)
class WorkoutLogModel extends HiveObject {
  @HiveField(0)
  String id = '';

  @HiveField(1)
  String planName = '';

  @HiveField(2)
  List<String> exerciseIds = [];

  @HiveField(3)
  int totalCaloriesBurned = 0;

  @HiveField(4)
  int durationMinutes = 0;

  @HiveField(5)
  DateTime completedAt = DateTime.now();

  @HiveField(6)
  bool isCompleted = false;
}
