import 'package:hive/hive.dart';
part 'person.g.dart';

@HiveType(typeId: 8)
class Person {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? phone;

  @HiveField(3)
  final String? note;

  Person({
    required this.id,
    required this.name,
    this.phone,
    this.note,
  });
}


