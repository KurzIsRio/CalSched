import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/subject.dart';

class SubjectRepository {
  static final SubjectRepository _instance = SubjectRepository._internal();
  factory SubjectRepository() => _instance;

  late Future<Isar> _isar;

  SubjectRepository._internal() {
    _isar = _initIsar();
  }

  Future<Isar> _initIsar() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [SubjectSchema],
        directory: dir.path,
        name: 'calsched_db',
      );
    }
    return Future.value(Isar.getInstance('calsched_db'));
  }

  Future<void> addSubject(Subject subject) async {
    final isar = await _isar;
    await isar.writeTxn(() async {
      await isar.subjects.put(subject);
    });
  }

  Future<void> updateSubject(Subject subject) async {
    final isar = await _isar;
    await isar.writeTxn(() async {
      await isar.subjects.put(subject);
    });
  }

  Future<void> deleteSubject(Id subjectId) async {
    final isar = await _isar;
    await isar.writeTxn(() async {
      await isar.subjects.delete(subjectId);
    });
  }

  Stream<List<Subject>> watchAllSubjects() async* {
    final isar = await _isar;
    yield* isar.subjects.where().watch(fireImmediately: true);
  }

  Future<List<Subject>> getAllSubjects() async {
    final isar = await _isar;
    return await isar.subjects.where().findAll();
  }
}
