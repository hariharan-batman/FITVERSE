class AppConstants {
  AppConstants._();

  static const String appName = 'FitVerse';
  static const String appTagline = 'Your Fitness Universe';

  static const String newsApiKey = '';

  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration defaultAnimation = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 200);

  static const List<String> mealTypes = [
    'breakfast',
    'lunch',
    'dinner',
    'snack',
  ];

  static const int dailyWaterGoalMl = 3000;

  static const List<String> voiceCommandExamples = [
    'log food',
    'start workout',
    'show progress',
    'refresh tips',
    'log weight',
    'log water 500',
    'open non veg foods',
    'open veg foods',
    'set alarm 6 am',
    'open alarm page',
  ];

  static const List<String> fitnessFacts = [
    'Progress beats perfection. Daily consistency compounds quickly.',
    'Sleep quality has a direct impact on fat loss and muscle recovery.',
    'Hydration improves workout output and concentration.',
    'Protein spacing across meals improves muscle protein synthesis.',
    'A 10-minute walk after meals can improve glucose control.',
  ];

  static const List<String> goals = [
    'weight_loss',
    'muscle_gain',
    'maintenance',
  ];

  static const Map<String, String> goalDisplayNames = {
    'weight_loss': 'Lose Weight',
    'muscle_gain': 'Build Muscle',
    'maintenance': 'Maintain Weight',
  };

  static const Map<String, double> activityMultipliers = {
    'sedentary': 1.2,
    'light': 1.375,
    'moderate': 1.55,
    'active': 1.725,
    'very_active': 1.9,
  };

  static const List<String> activityLevels = [
    'sedentary',
    'light',
    'moderate',
    'active',
    'very_active',
  ];

  static const String foodsPath = 'assets/data/foods.json';
  static const String workoutsPath = 'assets/data/workouts.json';
  static const String dietsPath = 'assets/data/diets.json';
  static const String tipsPath = 'assets/data/tips.json';

  static const String lottieAnalyzing = 'assets/lottie/analyzing.json';
  static const String lottieWorkoutDone = 'assets/lottie/workout_done.json';
  static const String lottieFireStreak = 'assets/lottie/fire_streak.json';
}
