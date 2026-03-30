import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
part 'debt_transaction.g.dart';

@HiveType(typeId: 9)
class DebtTransaction {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String personId; // Person ID

  @HiveField(2)
  final DebtType type; // Borç veya Alacak

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final DateTime date;

  DebtTransaction({
    required this.id,
    required this.personId,
    required this.type,
    required this.amount,
    this.note,
    required this.date,
  });
}


