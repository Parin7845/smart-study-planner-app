import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/study_schedule.dart';
import '../services/schedule_service.dart';

final scheduleServiceProvider = Provider((ref) => ScheduleService());

final scheduleProvider = AsyncNotifierProvider<ScheduleNotifier, List<StudySchedule>>(
  ScheduleNotifier.new,
);

class ScheduleNotifier extends AsyncNotifier<List<StudySchedule>> {
  late final ScheduleService _service;

  @override
  FutureOr<List<StudySchedule>> build() async {
    _service = ref.watch(scheduleServiceProvider);
    final schedules = await _service.getSchedules();
    schedules.sort((a, b) => a.startTime.compareTo(b.startTime));
    return schedules;
  }

  Future<void> _reload() async {
    state = const AsyncValue.loading();
    final schedules = await _service.getSchedules();
    schedules.sort((a, b) => a.startTime.compareTo(b.startTime));
    state = AsyncValue.data(schedules);
  }

  Future<void> addSchedule(StudySchedule schedule) async {
    await _service.addSchedule(schedule);
    await _reload();
  }

  Future<void> updateSchedule(StudySchedule schedule) async {
    await _service.updateSchedule(schedule);
    await _reload();
  }

  Future<void> deleteSchedule(String id) async {
    await _service.deleteSchedule(id);
    await _reload();
  }
  
  Future<void> toggleCompletion(StudySchedule schedule) async {
    schedule.isCompleted = !schedule.isCompleted;
    await _service.updateSchedule(schedule);
    await _reload();
  }
}
