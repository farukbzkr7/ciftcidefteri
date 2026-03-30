import 'package:hive/hive.dart';
part 'payment.g.dart';

@HiveType(typeId: 10)
class Payment {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String transactionId; // Hangi işleme ödeme yapıldığı

  @HiveField(2)
  final double amount; // Ödenen tutar

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String? note;

  Payment({
    required this.id,
    required this.transactionId,
    required this.amount,
    required this.date,
    this.note,
  });
}


