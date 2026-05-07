import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject.dart';

class SubjectService {
  static const String boxName = 'subjects_box';

  Future<Box<Subject>> get _box async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox<Subject>(boxName);
    }
    return Hive.box<Subject>(boxName);
  }

  Future<void> init() async {
    await Hive.openBox<Subject>(boxName);
  }

  Future<List<Subject>> getSubjects() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> addSubject(Subject subject) async {
    final box = await _box;
    await box.put(subject.id, subject);
  }

  Future<void> updateSubject(Subject subject) async {
    final box = await _box;
    await box.put(subject.id, subject);
  }

  Future<void> deleteSubject(String id) async {
    final box = await _box;
    await box.delete(id);
  }
}
