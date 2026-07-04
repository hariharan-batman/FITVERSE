import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'providers/calorie_provider.dart';
import 'providers/news_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/step_provider.dart';
import 'providers/user_provider.dart';
import 'providers/weight_provider.dart';
import 'providers/workout_provider.dart';
import 'services/connectivity_service.dart';
import 'services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await ConnectivityService.instance.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()..loadUser()),
        ChangeNotifierProvider(create: (_) => CalorieProvider()..loadTodayLogs()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()..loadLogs()),
        ChangeNotifierProvider(create: (_) => StepProvider()),
        ChangeNotifierProvider(create: (_) => WeightProvider()..loadLogs()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()..loadProgress()),
        ChangeNotifierProvider(create: (_) => NewsProvider()),
      ],
      child: const FitVerseApp(),
    ),
  );
}

class FitVerseApp extends StatelessWidget {
  const FitVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      theme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      builder: (context, child) {
        return StreamBuilder<bool>(
          stream: ConnectivityService.instance.offlineStream,
          initialData: false,
          builder: (context, snapshot) {
            final isOffline = snapshot.data ?? false;

            return Column(
              children: [
                if (isOffline)
                  MaterialBanner(
                    content: const Text("You're offline. Core features still work locally."),
                    actions: const [SizedBox.shrink()],
                  ),
                Expanded(child: child ?? const SizedBox.shrink()),
              ],
            );
          },
        );
      },
    );
  }
}
