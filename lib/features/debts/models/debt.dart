import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/debts/models/debt_type.dart';
part 'debt.g.dart';

@HiveType(typeId: 2)
class Debt {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String personName;

  @HiveField(2)
  final DebtType type; // Borç veya Alacak

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final DateTime date;

  Debt({
    required this.id,
    required this.personName,
    required this.type,
    required this.amount,
    this.note,
    required this.date,
  });
}

