import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../core/theme/app_colors.dart';
import '../models/meal_log_model.dart';

class FoodLogItem extends StatelessWidget {
  const FoodLogItem({
    super.key,
    required this.log,
    required this.onDelete,
  });

  final MealLogModel log;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final initials = log.foodName.isEmpty ? '?' : log.foodName.substring(0, 1);

    return Slidable(
      key: ValueKey(log.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.neonPink,
            icon: Icons.delete_outline,
            label: 'Delete',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.neonBlue.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Text(
                initials,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.foodName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${log.servingGrams.toStringAsFixed(0)}g â€¢ ${log.mealType}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${log.calories.round()} kcal',
                  style: const TextStyle(
                    color: AppColors.neonGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _pill('P', log.protein, AppColors.neonGreen),
                    const SizedBox(width: 4),
                    _pill('C', log.carbs, AppColors.neonBlue),
                    const SizedBox(width: 4),
                    _pill('F', log.fat, AppColors.neonOrange),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label ${value.round()}',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

