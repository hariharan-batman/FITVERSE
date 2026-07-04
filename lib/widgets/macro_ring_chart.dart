import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class MacroRingChart extends StatelessWidget {
  const MacroRingChart({
    super.key,
    required this.calories,
    required this.calorieTarget,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final double calories;
  final double calorieTarget;
  final double protein;
  final double carbs;
  final double fat;

  @override
  Widget build(BuildContext context) {
    final total = (protein + carbs + fat).clamp(1, double.infinity).toDouble();

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 55,
                  sectionsSpace: 2,
                  startDegreeOffset: -90,
                  sections: [
                    PieChartSectionData(
                      color: AppColors.neonGreen,
                      value: protein / total * 100,
                      radius: 22,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: AppColors.neonBlue,
                      value: carbs / total * 100,
                      radius: 22,
                      showTitle: false,
                    ),
                    PieChartSectionData(
                      color: AppColors.neonOrange,
                      value: fat / total * 100,
                      radius: 22,
                      showTitle: false,
                    ),
                  ],
                ),
              ),
              Text(
                '${calories.round()}\nof ${calorieTarget.round()}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _legend('Protein', '${protein.round()}g', AppColors.neonGreen),
            _legend('Carbs', '${carbs.round()}g', AppColors.neonBlue),
            _legend('Fat', '${fat.round()}g', AppColors.neonOrange),
          ],
        ),
      ],
    );
  }

  Widget _legend(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text('$label $value'),
      ],
    );
  }
}
