import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/neon_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  final List<({IconData icon, String title, String description})> _pages = [
    (
      icon: Icons.restaurant_outlined,
      title: 'Track Calories',
      description: 'Log meals quickly and hit your macro targets with precision.',
    ),
    (
      icon: Icons.fitness_center,
      title: 'Crush Workouts',
      description: 'Follow structured plans and stay consistent every week.',
    ),
    (
      icon: Icons.show_chart,
      title: 'See Progress',
      description: 'Monitor streaks, weight trends, and weekly performance.',
    ),
    (
      icon: Icons.track_changes,
      title: 'Your Goals',
      description: 'Set meaningful targets and build routines that last.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 96, color: AppColors.neonBlue),
                        const SizedBox(height: 24),
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontFamily: 'Orbitron',
                              ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SmoothPageIndicator(
                controller: _controller,
                count: _pages.length,
                effect: const WormEffect(
                  activeDotColor: AppColors.neonBlue,
                  dotColor: AppColors.surfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (isLast)
                SizedBox(
                  width: double.infinity,
                  child: NeonButton(
                    label: 'Get Started',
                    onPressed: () => context.go('/setup'),
                  ),
                )
              else
                Row(
                  children: [
                    TextButton(
                      onPressed: () => context.go('/setup'),
                      child: const Text('Skip'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                      child: const Text('Next'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
