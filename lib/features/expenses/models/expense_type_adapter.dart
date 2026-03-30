import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type.dart';

class ExpenseTypeAdapter extends TypeAdapter<ExpenseType> {
  @override
  final int typeId = 101;

  @override
  ExpenseType read(BinaryReader reader) {
    return ExpenseType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, ExpenseType obj) {
    writer.writeByte(obj.index);
  }
}

