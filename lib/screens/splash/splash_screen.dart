import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../widgets/animated_progress_bar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppConstants.splashDuration, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final isOnboarded = context.read<UserProvider>().isOnboarded;
    context.go(isOnboarded ? '/home/dashboard' : '/onboarding');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'FitVerse',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.w700,
                    ),
              )
                  .animate()
                  .fadeIn(duration: 800.ms)
                  .shimmer(duration: 1500.ms, color: AppColors.neonBlue),
              const SizedBox(height: 24),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 2500),
                builder: (context, value, _) {
                  return AnimatedProgressBar(
                    value: value,
                    color: AppColors.neonBlue,
                    height: 10,
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Your Fitness Universe',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
