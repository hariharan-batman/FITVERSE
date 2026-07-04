import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/step_service.dart';

class StepProvider extends ChangeNotifier {
  final StepService _service = StepService();
  StreamSubscription<int>? _subscription;

  int _steps = 0;
  bool _isTracking = false;

  int get steps => _steps;
  bool get isTracking => _isTracking;

  double caloriesFromSteps(UserModel user) => _service.calculateCaloriesBurnedFromSteps(_steps, user);

  Future<void> startTracking() async {
    await _service.loadSavedSteps();
    _steps = _service.currentSteps;

    _service.startTracking();
    _subscription?.cancel();
    _subscription = _service.stepStream.listen((count) {
      _steps = count;
      notifyListeners();
      _service.saveSteps();
    });

    _isTracking = true;
    notifyListeners();
  }

  Future<void> resetDaily() async {
    _service.resetDailySteps();
    _steps = 0;
    await _service.saveSteps();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _service.dispose();
    super.dispose();
  }
}
