// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'irrigation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IrrigationAdapter extends TypeAdapter<Irrigation> {
  @override
  final int typeId = 6;

  @override
  Irrigation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Irrigation(
      id: fields[0] as String,
      fieldId: fields[1] as String,
      date: fields[2] as DateTime,
      note: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Irrigation obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fieldId)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IrrigationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
