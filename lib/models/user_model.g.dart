// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..age = fields[2] as int
      ..weightKg = fields[3] as double
      ..heightCm = fields[4] as double
      ..gender = fields[5] as String
      ..goal = fields[6] as String
      ..dailyCalorieTarget = fields[7] as int
      ..dailyStepGoal = fields[8] as int
      ..activityLevel = fields[9] as String
      ..onboardingComplete = fields[10] as bool
      ..createdAt = fields[11] as DateTime;
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.age)
      ..writeByte(3)
      ..write(obj.weightKg)
      ..writeByte(4)
      ..write(obj.heightCm)
      ..writeByte(5)
      ..write(obj.gender)
      ..writeByte(6)
      ..write(obj.goal)
      ..writeByte(7)
      ..write(obj.dailyCalorieTarget)
      ..writeByte(8)
      ..write(obj.dailyStepGoal)
      ..writeByte(9)
      ..write(obj.activityLevel)
      ..writeByte(10)
      ..write(obj.onboardingComplete)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
