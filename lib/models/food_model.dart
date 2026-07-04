class FoodModel {
  const FoodModel({
    required this.id,
    required this.name,
    required this.category,
    required this.servingUnit,
    required this.imageEmoji,
    required this.servingSize,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.isVegetarian,
    required this.isVegan,
  });

  final String id;
  final String name;
  final String category;
  final String servingUnit;
  final String imageEmoji;
  final double servingSize;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final bool isVegetarian;
  final bool isVegan;

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      servingUnit: (json['serving_unit'] ?? 'g').toString(),
      imageEmoji: (json['image_emoji'] ?? '🍽').toString(),
      servingSize: (json['serving_size'] as num?)?.toDouble() ?? 100,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
      fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
      isVegetarian: (json['is_vegetarian'] as bool?) ?? false,
      isVegan: (json['is_vegan'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'serving_size': servingSize,
      'serving_unit': servingUnit,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'image_emoji': imageEmoji,
      'is_vegetarian': isVegetarian,
      'is_vegan': isVegan,
    };
  }

  FoodModel copyWith({
    String? id,
    String? name,
    String? category,
    String? servingUnit,
    String? imageEmoji,
    double? servingSize,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    bool? isVegetarian,
    bool? isVegan,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      servingUnit: servingUnit ?? this.servingUnit,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      servingSize: servingSize ?? this.servingSize,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      isVegan: isVegan ?? this.isVegan,
    );
  }

  FoodModel adjustedForServing(double grams) {
    if (servingSize <= 0) return this;
    final ratio = grams / servingSize;
    return copyWith(
      servingSize: grams,
      calories: calories * ratio,
      protein: protein * ratio,
      carbs: carbs * ratio,
      fat: fat * ratio,
      fiber: fiber * ratio,
    );
  }
}
