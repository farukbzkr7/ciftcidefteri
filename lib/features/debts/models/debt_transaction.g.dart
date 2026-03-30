// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtTransactionAdapter extends TypeAdapter<DebtTransaction> {
  @override
  final int typeId = 9;

  @override
  DebtTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtTransaction(
      id: fields[0] as String,
      personId: fields[1] as String,
      type: fields[2] as DebtType,
      amount: fields[3] as double,
      note: fields[4] as String?,
      date: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DebtTransaction obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.personId)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.note)
      ..writeByte(5)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
