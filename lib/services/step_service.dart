import 'dart:async';
import 'dart:math';

import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/constants/hive_keys.dart';
import '../models/user_model.dart';
import 'hive_service.dart';

class StepService {
  int _stepCount = 0;
  double _lastMagnitude = 0;
  static const double _threshold = 12.0;
  static const int _minStepIntervalMs = 250;
  int _lastStepTimestamp = 0;

  final StreamController<int> _stepController = StreamController<int>.broadcast();
  StreamSubscription<AccelerometerEvent>? _subscription;

  Stream<int> get stepStream => _stepController.stream;
  int get currentSteps => _stepCount;

  void startTracking() {
    _subscription ??= accelerometerEventStream().listen((event) {
      final magnitude = sqrt((event.x * event.x) + (event.y * event.y) + (event.z * event.z));
      final delta = (magnitude - _lastMagnitude).abs();
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      if (delta > _threshold && (nowMs - _lastStepTimestamp) > _minStepIntervalMs) {
        _stepCount++;
        _lastStepTimestamp = nowMs;
        if (!_stepController.isClosed) {
          _stepController.add(_stepCount);
        }
      }

      _lastMagnitude = magnitude;
    });
  }

  void resetDailySteps() {
    _stepCount = 0;
    _stepController.add(_stepCount);
  }

  Future<void> loadSavedSteps() async {
    if (!Hive.isBoxOpen(HiveKeys.settingsBox)) {
      await HiveService.init();
    }

    final box = Hive.box(HiveKeys.settingsBox);
    final key = HiveKeys.stepKeyForDate(DateFormat('yyyyMMdd').format(DateTime.now()));
    final value = box.get(key, defaultValue: 0);
    _stepCount = (value as num?)?.toInt() ?? 0;
  }

  Future<void> saveSteps() async {
    if (!Hive.isBoxOpen(HiveKeys.settingsBox)) {
      await HiveService.init();
    }

    final box = Hive.box(HiveKeys.settingsBox);
    final key = HiveKeys.stepKeyForDate(DateFormat('yyyyMMdd').format(DateTime.now()));
    await box.put(key, _stepCount);
  }

  double calculateCaloriesBurnedFromSteps(int steps, UserModel user) {
    return steps * 0.04 * (user.weightKg / 70);
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _stepController.close();
  }
}
