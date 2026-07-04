// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MealLogModelAdapter extends TypeAdapter<MealLogModel> {
  @override
  final int typeId = 1;

  @override
  MealLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MealLogModel()
      ..id = fields[0] as String
      ..foodId = fields[1] as String
      ..foodName = fields[2] as String
      ..mealType = fields[3] as String
      ..servingGrams = fields[4] as double
      ..calories = fields[5] as double
      ..protein = fields[6] as double
      ..carbs = fields[7] as double
      ..fat = fields[8] as double
      ..loggedAt = fields[9] as DateTime;
  }

  @override
  void write(BinaryWriter writer, MealLogModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.foodId)
      ..writeByte(2)
      ..write(obj.foodName)
      ..writeByte(3)
      ..write(obj.mealType)
      ..writeByte(4)
      ..write(obj.servingGrams)
      ..writeByte(5)
      ..write(obj.calories)
      ..writeByte(6)
      ..write(obj.protein)
      ..writeByte(7)
      ..write(obj.carbs)
      ..writeByte(8)
      ..write(obj.fat)
      ..writeByte(9)
      ..write(obj.loggedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
