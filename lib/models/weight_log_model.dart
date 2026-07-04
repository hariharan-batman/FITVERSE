import 'package:hive/hive.dart';

part 'weight_log_model.g.dart';

@HiveType(typeId: 3)
class WeightLogModel extends HiveObject {
  @HiveField(0)
  String id = '';

  @HiveField(1)
  double weightKg = 0;

  @HiveField(2)
  DateTime loggedAt = DateTime.now();

  @HiveField(3)
  String? note;
}
