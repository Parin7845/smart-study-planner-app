import 'package:hive_flutter/hive_flutter.dart';
import '../models/study_schedule.dart';

class ScheduleService {
  static const String boxName = 'schedules_box';

  Future<Box<StudySchedule>> get _box async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox<StudySchedule>(boxName);
    }
    return Hive.box<StudySchedule>(boxName);
  }

  Future<void> init() async {
    await Hive.openBox<StudySchedule>(boxName);
  }

  Future<List<StudySchedule>> getSchedules() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> addSchedule(StudySchedule schedule) async {
    final box = await _box;
    await box.put(schedule.id, schedule);
  }

  Future<void> updateSchedule(StudySchedule schedule) async {
    final box = await _box;
    await box.put(schedule.id, schedule);
  }

  Future<void> deleteSchedule(String id) async {
    final box = await _box;
    await box.delete(id);
  }
}
