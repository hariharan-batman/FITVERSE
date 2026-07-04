import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'screens/calorie/add_food_screen.dart';
import 'screens/calorie/calorie_screen.dart';
import 'screens/calorie/food_search_screen.dart';
import 'screens/calorie/image_food_screen.dart';
import 'screens/diet/diet_screen.dart';
import 'screens/diet/recipe_detail_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/home/voice_alarm_screen.dart';
import 'screens/news/news_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/profile_setup_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/progress/photo_comparison_screen.dart';
import 'screens/progress/progress_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/tips/tips_screen.dart';
import 'screens/workout/active_workout_screen.dart';
import 'screens/workout/workout_detail_screen.dart';
import 'screens/workout/workout_screen.dart';
import 'models/workout_model.dart';
import 'widgets/bottom_nav_bar.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => _fadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/setup',
        pageBuilder: (context, state) => _fadePage(state, const ProfileSetupScreen()),
      ),
      GoRoute(
        path: '/home',
        redirect: (_, __) => '/home/dashboard',
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/dashboard',
                pageBuilder: (context, state) => _fadePage(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/calories',
                pageBuilder: (context, state) => _fadePage(state, const CalorieScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/workout',
                pageBuilder: (context, state) => _fadePage(state, const WorkoutScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/progress',
                pageBuilder: (context, state) => _fadePage(state, const ProgressScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/profile',
                pageBuilder: (context, state) => _fadePage(state, const ProfileScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/food-search',
        pageBuilder: (context, state) {
          final meal = state.uri.queryParameters['meal'];
          final diet = state.uri.queryParameters['diet'];
          return _fadePage(
            state,
            FoodSearchScreen(
              initialMealType: meal,
              initialDietFilter: diet,
            ),
          );
        },
      ),
      GoRoute(
        path: '/voice-alarm',
        pageBuilder: (context, state) {
          final command = state.uri.queryParameters['command'];
          return _fadePage(state, VoiceAlarmScreen(initialCommand: command));
        },
      ),
      GoRoute(
        path: '/food-image',
        pageBuilder: (context, state) => _fadePage(state, const ImageFoodScreen()),
      ),
      GoRoute(
        path: '/add-food',
        pageBuilder: (context, state) => _fadePage(state, const AddFoodScreen()),
      ),
      GoRoute(
        path: '/workout-detail',
        pageBuilder: (context, state) {
          final extra = state.extra;
          final plan = extra is Map<String, dynamic> ? extra : <String, dynamic>{};
          return _fadePage(state, WorkoutDetailScreen(dayPlan: plan));
        },
      ),
      GoRoute(
        path: '/active-workout',
        pageBuilder: (context, state) {
          final extra = state.extra;
          final data = extra is Map<String, dynamic> ? extra : <String, dynamic>{};
          return _fadePage(
            state,
            ActiveWorkoutScreen(
              planName: (data['planName'] ?? 'Workout').toString(),
              exercises: (data['exercises'] as List<dynamic>? ?? const [])
                  .cast<ExerciseModel>(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/diet',
        pageBuilder: (context, state) => _fadePage(state, const DietScreen()),
      ),
      GoRoute(
        path: '/recipe/:id',
        pageBuilder: (context, state) {
          final recipe = state.extra;
          final map = recipe is Map<String, dynamic>
              ? recipe
              : {
                  'id': state.pathParameters['id'] ?? '',
                  'name': 'Recipe',
                  'calories_per_serving': 0,
                  'servings': 1,
                  'prep_time': 0,
                  'cook_time': 0,
                  'ingredients': <String>[],
                  'steps': <String>[],
                };
          return _fadePage(state, RecipeDetailScreen(recipe: map));
        },
      ),
      GoRoute(
        path: '/news',
        pageBuilder: (context, state) => _fadePage(state, const NewsScreen()),
      ),
      GoRoute(
        path: '/tips',
        pageBuilder: (context, state) => _fadePage(state, const TipsScreen()),
      ),
      GoRoute(
        path: '/photo-comparison',
        pageBuilder: (context, state) {
          final extra = state.extra;
          final photos = extra is List<String> ? extra : <String>[];
          return _fadePage(state, PhotoComparisonScreen(photos: photos));
        },
      ),
    ],
  );

  static CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppConstants.pageTransitionDuration,
      reverseTransitionDuration: AppConstants.pageTransitionDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
