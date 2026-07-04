// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProgressModelAdapter extends TypeAdapter<ProgressModel> {
  @override
  final int typeId = 4;

  @override
  ProgressModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProgressModel()
      ..id = fields[0] as String
      ..currentStreak = fields[1] as int
      ..longestStreak = fields[2] as int
      ..lastActiveDate = fields[3] as DateTime
      ..badgeIds = (fields[4] as List).cast<String>()
      ..totalWorkoutsCompleted = fields[5] as int
      ..totalCaloriesLogged = fields[6] as int
      ..progressPhotosPaths = (fields[7] as List).cast<String>();
  }

  @override
  void write(BinaryWriter writer, ProgressModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.currentStreak)
      ..writeByte(2)
      ..write(obj.longestStreak)
      ..writeByte(3)
      ..write(obj.lastActiveDate)
      ..writeByte(4)
      ..write(obj.badgeIds)
      ..writeByte(5)
      ..write(obj.totalWorkoutsCompleted)
      ..writeByte(6)
      ..write(obj.totalCaloriesLogged)
      ..writeByte(7)
      ..write(obj.progressPhotosPaths);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
