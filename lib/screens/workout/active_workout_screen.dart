import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/workout_model.dart';
import '../../providers/progress_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/workout_service.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({
    super.key,
    required this.planName,
    required this.exercises,
  });

  final String planName;
  final List<ExerciseModel> exercises;

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late DateTime _startedAt;

  int _exerciseIndex = 0;
  int _setIndex = 1;
  int _restRemaining = 0;
  Timer? _restTimer;
  bool _sessionDone = false;
  bool _isSaving = false;

  ExerciseModel get _current => widget.exercises[_exerciseIndex];

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

  Future<bool> _confirmEnd() async {
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('End Workout?'),
          content: const Text('Your current progress will be lost if you leave now.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Continue')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('End')),
          ],
        );
      },
    );
    return shouldEnd ?? false;
  }

  void _doneSet() {
    if (_setIndex < _current.sets) {
      setState(() {
        _setIndex += 1;
        _restRemaining = _current.restSeconds;
      });
      _startRestTimer();
      return;
    }

    if (_exerciseIndex < widget.exercises.length - 1) {
      setState(() {
        _exerciseIndex += 1;
        _setIndex = 1;
        _restRemaining = 0;
      });
      return;
    }

    setState(() {
      _sessionDone = true;
      _restRemaining = 0;
    });
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restRemaining <= 1) {
        timer.cancel();
        setState(() => _restRemaining = 0);
      } else {
        setState(() => _restRemaining -= 1);
      }
    });
  }

  Future<void> _saveWorkout() async {
    if (_isSaving) return;
    final user = context.read<UserProvider>().user;
    if (user == null) return;

    setState(() => _isSaving = true);

    final duration = DateTime.now().difference(_startedAt).inMinutes.clamp(1, 300);
    final calories = WorkoutService().calculateCaloriesBurned(widget.exercises, duration, user);

    await context.read<WorkoutProvider>().completeWorkout(
          planName: widget.planName,
          exerciseIds: widget.exercises.map((e) => e.id).toList(),
          caloriesBurned: calories,
          durationMinutes: duration,
        );
    await context.read<ProgressProvider>().recordActivity();
    await context.read<ProgressProvider>().incrementWorkoutCompletion();

    if (!mounted) return;
    context.go('/home/workout');
  }

  @override
  Widget build(BuildContext context) {
    final duration = DateTime.now().difference(_startedAt).inMinutes.clamp(1, 300);

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _confirmEnd();
        return shouldPop;
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(widget.planName),
          actions: [
            TextButton(
              onPressed: () async {
                if (await _confirmEnd() && mounted) {
                  context.pop();
                }
              },
              child: const Text('End Workout'),
            ),
          ],
        ),
        body: _sessionDone
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 140,
                        child: Lottie.asset(AppConstants.lottieWorkoutDone),
                      ),
                      const SizedBox(height: 8),
                      const Text('Workout Complete!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Text('Total time: $duration min'),
                      Text('Exercises done: ${widget.exercises.length}'),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveWorkout,
                          child: Text(_isSaving ? 'Saving...' : 'Save & Finish'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Share feature coming soon.')),
                            );
                          },
                          child: const Text('Share'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _current.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Orbitron'),
                    ),
                    const SizedBox(height: 8),
                    Text('Set $_setIndex of ${_current.sets}'),
                    const SizedBox(height: 4),
                    Text('Target: ${_current.reps}'),
                    const SizedBox(height: 16),
                    const Text('Instructions', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _current.instructions.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('${index + 1}. ${_current.instructions[index]}'),
                          );
                        },
                      ),
                    ),
                    if (_restRemaining > 0)
                      Column(
                        children: [
                          SizedBox(
                            height: 90,
                            width: 90,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: _restRemaining / _current.restSeconds,
                                  strokeWidth: 8,
                                  color: AppColors.neonBlue,
                                  backgroundColor: AppColors.surfaceVariant,
                                ),
                                Center(child: Text('$_restRemaining s')),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _restTimer?.cancel();
                              setState(() => _restRemaining = 0);
                            },
                            child: const Text('Skip Rest'),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _doneSet,
                          child: const Text('Done Set'),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
