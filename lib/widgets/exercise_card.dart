import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/workout_model.dart';
import 'glass_card.dart';

class ExerciseCard extends StatefulWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
  });

  final ExerciseModel exercise;

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  e.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'Orbitron',
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Chip(
                label: Text(e.muscleGroup),
                backgroundColor: AppColors.neonBlue.withOpacity(0.15),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${e.sets} x ${e.reps}  |  Rest: ${e.restSeconds}s  |  ~${e.caloriesPerSet} cal/set'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(e.equipment)),
              Chip(label: Text('ID: ${e.id}')),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Hide Instructions' : 'Show Instructions'),
          ),
          if (_expanded) ...[
            const SizedBox(height: 8),
            ...e.instructions.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${entry.key + 1}. ${entry.value}'),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

