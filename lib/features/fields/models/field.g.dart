// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'field.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FieldAdapter extends TypeAdapter<Field> {
  @override
  final int typeId = 0;

  @override
  Field read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Field(
      id: fields[0] as String,
      name: fields[1] as String,
      ada: fields[2] as String?,
      parsel: fields[3] as String?,
      cropType: fields[4] as String?,
      plantingDate: fields[5] as DateTime?,
      polygonCoordinates: (fields[6] as List)
          .map((dynamic e) => (e as Map).cast<String, double>())
          .toList(),
      notes: (fields[7] as List).cast<FieldNote>(),
      irrigations: (fields[8] as List).cast<Irrigation>(),
    );
  }

  @override
  void write(BinaryWriter writer, Field obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.ada)
      ..writeByte(3)
      ..write(obj.parsel)
      ..writeByte(4)
      ..write(obj.cropType)
      ..writeByte(5)
      ..write(obj.plantingDate)
      ..writeByte(6)
      ..write(obj.polygonCoordinates)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.irrigations);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
