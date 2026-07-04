import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../core/constants/hive_keys.dart';
import '../models/user_model.dart';
import '../services/calorie_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;

  UserModel? get user => _user;
  bool get isOnboarded => _user?.onboardingComplete ?? false;

  Future<void> loadUser() async {
    final box = Hive.box<UserModel>(HiveKeys.usersBox);
    _user = box.values.isNotEmpty ? box.values.first : null;
    notifyListeners();
  }

  Future<void> saveUser(UserModel user) async {
    final box = Hive.box<UserModel>(HiveKeys.usersBox);
    await box.clear();
    await box.add(user);
    _user = user;
    notifyListeners();
  }

  Future<void> updateGoal(String goal) async {
    if (_user == null) return;
    _user!
      ..goal = goal
      ..dailyCalorieTarget = CalorieService().calculateTDEE(_user!);
    await _user!.save();
    notifyListeners();
  }

  Future<void> updateWeight(double weightKg) async {
    if (_user == null) return;
    _user!.weightKg = weightKg;
    await _user!.save();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required int age,
    required String gender,
    required double weight,
    required double height,
    required String activityLevel,
  }) async {
    if (_user == null) return;
    _user!
      ..name = name
      ..age = age
      ..gender = gender
      ..weightKg = weight
      ..heightCm = height
      ..activityLevel = activityLevel
      ..dailyCalorieTarget = CalorieService().calculateTDEE(_user!);
    await _user!.save();
    notifyListeners();
  }

  Future<void> updateStepGoal(int goal) async {
    if (_user == null) return;
    _user!.dailyStepGoal = goal;
    await _user!.save();
    notifyListeners();
  }
}
