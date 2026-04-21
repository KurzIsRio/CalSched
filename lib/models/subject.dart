import 'package:isar/isar.dart';

part 'subject.g.dart';

@collection
class Subject {
  Id id = Isar.autoIncrement;
  String name;
  String teacher;
  String room;
  DateTime startTime;
  DateTime endTime;
  List<String> days;
  String? ringtonePath;
  int? colorValue;
  String priority;

  Subject({
    required this.name,
    required this.teacher,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.days,
    this.ringtonePath,
    this.colorValue,
    required this.priority,
  });
}
