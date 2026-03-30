import 'package:hive/hive.dart';
part 'irrigation.g.dart';

@HiveType(typeId: 6)
class Irrigation {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fieldId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String note;

  Irrigation({
    required this.id,
    required this.fieldId,
    required this.date,
    required this.note,
  });
}

