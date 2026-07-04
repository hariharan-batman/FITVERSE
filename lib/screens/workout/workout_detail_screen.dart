import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/workout_model.dart';
import '../../widgets/exercise_card.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({super.key, required this.dayPlan});

  final Map<String, dynamic> dayPlan;

  @override
  Widget build(BuildContext context) {
    final isRest = dayPlan['isRestDay'] == true;
    final exercises = (dayPlan['exercises'] as List<dynamic>? ?? const [])
        .whereType<ExerciseModel>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text((dayPlan['name'] ?? dayPlan['day'] ?? 'Workout').toString()),
        actions: [
          if (!isRest)
            TextButton(
              onPressed: () => context.push(
                '/active-workout',
                extra: {
                  'planName': dayPlan['name']?.toString() ?? 'Workout',
                  'exercises': exercises,
                },
              ),
              child: const Text('Start Workout'),
            ),
        ],
      ),
      body: isRest
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(dayPlan['tip']?.toString() ?? 'Rest and recover today.'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: exercises.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ExerciseCard(exercise: exercises[index]),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(child: Text('${exercises.length} exercises')),
                      Expanded(child: Text('~${dayPlan['estimatedDuration'] ?? 0} min')),
                      Expanded(child: Text('~${dayPlan['estimatedCalories'] ?? 0} kcal')),
                      ElevatedButton(
                        onPressed: () => context.push(
                          '/active-workout',
                          extra: {
                            'planName': dayPlan['name']?.toString() ?? 'Workout',
                            'exercises': exercises,
                          },
                        ),
                        child: const Text('Start Workout'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
