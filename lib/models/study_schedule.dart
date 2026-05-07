import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class StudySchedule {
  final String id;
  String subjectId;
  String topicId;
  DateTime date;
  DateTime startTime;
  int durationMinutes;
  bool isCompleted;

  StudySchedule({
    String? id,
    required this.subjectId,
    required this.topicId,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();
}

class StudyScheduleAdapter extends TypeAdapter<StudySchedule> {
  @override
  final int typeId = 2;

  @override
  StudySchedule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StudySchedule(
      id: fields[0] as String?,
      subjectId: fields[1] as String,
      topicId: fields[2] as String,
      date: fields[3] as DateTime,
      startTime: fields[4] as DateTime,
      durationMinutes: fields[5] as int,
      isCompleted: fields[6] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, StudySchedule obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subjectId)
      ..writeByte(2)
      ..write(obj.topicId)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.startTime)
      ..writeByte(5)
      ..write(obj.durationMinutes)
      ..writeByte(6)
      ..write(obj.isCompleted);
  }
}
