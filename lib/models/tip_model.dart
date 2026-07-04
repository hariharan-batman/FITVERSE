class TipModel {
  const TipModel({
    required this.id,
    required this.conditionType,
    required this.conditionValue,
    required this.conditionOperator,
    required this.tipText,
    required this.category,
    required this.priority,
  });

  final String id;
  final String conditionType;
  final num conditionValue;
  final String conditionOperator;
  final String tipText;
  final String category;
  final int priority;

  factory TipModel.fromJson(Map<String, dynamic> json) {
    return TipModel(
      id: (json['id'] ?? '').toString(),
      conditionType: (json['condition_type'] ?? '').toString(),
      conditionValue: (json['condition_value'] as num?) ?? 0,
      conditionOperator: (json['condition_operator'] ?? 'eq').toString(),
      tipText: (json['tip_text'] ?? '').toString(),
      category: (json['category'] ?? 'fitness').toString(),
      priority: (json['priority'] as num?)?.toInt() ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'condition_type': conditionType,
      'condition_value': conditionValue,
      'condition_operator': conditionOperator,
      'tip_text': tipText,
      'category': category,
      'priority': priority,
    };
  }
}
