class HiveKeys {
  HiveKeys._();

  static const String usersBox = 'users';
  static const String mealLogsBox = 'meal_logs';
  static const String workoutLogsBox = 'workout_logs';
  static const String weightLogsBox = 'weight_logs';
  static const String progressBox = 'progress';
  static const String settingsBox = 'settings';

  static const String onboardingDone = 'onboarding_done';

  static String stepKeyForDate(String dateKey) => 'steps_$dateKey';
}
