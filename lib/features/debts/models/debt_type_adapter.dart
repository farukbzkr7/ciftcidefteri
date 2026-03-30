import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';

class DebtTypeAdapter extends TypeAdapter<DebtType> {
  @override
  final int typeId = 102;

  @override
  DebtType read(BinaryReader reader) {
    return DebtType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, DebtType obj) {
    writer.writeByte(obj.index);
  }
}

