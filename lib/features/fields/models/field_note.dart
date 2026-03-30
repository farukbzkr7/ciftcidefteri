import 'package:hive/hive.dart';
part 'field_note.g.dart';

@HiveType(typeId: 7)
class FieldNote {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fieldId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String note;

  FieldNote({
    required this.id,
    required this.fieldId,
    required this.date,
    required this.note,
  });
}

