import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/expenses/models/expense_type.dart';
part 'expense.g.dart';

@HiveType(typeId: 1)
class Expense {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ExpenseType type; // Mazot, Gübre, İlaç, Tohum, Diğer

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String? fieldId; // Opsiyonel

  @HiveField(6)
  final String? customType; // "Diğer" seçildiğinde kullanıcının yazdığı özel tip

  Expense({
    required this.id,
    required this.type,
    required this.date,
    required this.amount,
    required this.description,
    this.fieldId,
    this.customType,
  });
}

