import 'dart:io';
import 'dart:math';

import '../models/food_model.dart';

class ImageAnalyzerService {
  Future<FoodModel?> analyzeImage(File imageFile, List<FoodModel> allFoods) async {
    await Future.delayed(const Duration(milliseconds: 2500));

    final random = Random();
    final filteredFoods = allFoods
        .where(
          (f) => ['Snacks', 'Fruits', 'Grains', 'Indian', 'Protein'].contains(f.category),
        )
        .toList();

    if (filteredFoods.isEmpty) return null;
    return filteredFoods[random.nextInt(filteredFoods.length)];
  }
}
