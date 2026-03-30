import 'package:hive/hive.dart';
import 'package:cifci_rehberi/features/fields/models/irrigation.dart';
import 'package:cifci_rehberi/features/fields/models/field_note.dart';
part 'field.g.dart';

@HiveType(typeId: 0)
class Field {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? ada; // Ada numarası

  @HiveField(3)
  final String? parsel; // Parsel numarası

  @HiveField(4)
  final String? cropType;

  @HiveField(5)
  final DateTime? plantingDate;

  @HiveField(6)
  final List<Map<String, double>> polygonCoordinates; // 4-6 nokta {lat: double, lng: double}

  @HiveField(7)
  final List<FieldNote> notes; // Yapılandırılmış notlar (tarih + not)

  @HiveField(8)
  final List<Irrigation> irrigations; // Tarih ve not

  Field({
    required this.id,
    required this.name,
    this.ada,
    this.parsel,
    this.cropType,
    this.plantingDate,
    this.polygonCoordinates = const [],
    this.notes = const [],
    this.irrigations = const [],
  });
}

