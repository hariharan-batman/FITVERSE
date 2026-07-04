import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_keys.dart';
import '../models/weight_log_model.dart';

class WeightProvider extends ChangeNotifier {
  List<WeightLogModel> _logs = [];

  List<WeightLogModel> get logs => _logs;

  WeightLogModel? get latestLog => _logs.isNotEmpty ? _logs.first : null;

  Future<void> loadLogs() async {
    _logs = Hive.box<WeightLogModel>(HiveKeys.weightLogsBox).values.toList()
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    notifyListeners();
  }

  Future<void> addWeightLog(double weightKg, {String? note}) async {
    final log = WeightLogModel()
      ..id = const Uuid().v4()
      ..weightKg = weightKg
      ..loggedAt = DateTime.now()
      ..note = note;

    await Hive.box<WeightLogModel>(HiveKeys.weightLogsBox).add(log);
    _logs.insert(0, log);
    notifyListeners();
  }

  String get weightTrend {
    if (_logs.length < 3) return 'stable';
    final recent = _logs.take(3).toList();
    final diff = recent[0].weightKg - recent[2].weightKg;
    if (diff < -0.5) return 'down';
    if (diff > 0.5) return 'up';
    return 'stable';
  }

  List<FlSpot> get chartSpots {
    final recent = _logs.take(10).toList().reversed.toList();
    return recent
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.weightKg))
        .toList();
  }
}
