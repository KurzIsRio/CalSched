import 'package:isar/isar.dart';

part 'routine_task.g.dart';

@collection
class RoutineTask {
  Id id = Isar.autoIncrement;

  late String title;
  late String category;
  late List<String> activeDays;
  late int hour;
  late int minute;
  bool isEnabled = true;
  String? customRingtonePath;
  late String priority;
}