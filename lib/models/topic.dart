import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

enum TopicStatus {
  @HiveField(0)
  notStarted,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
}

class TopicStatusAdapter extends TypeAdapter<TopicStatus> {
  @override
  final int typeId = 3;

  @override
  TopicStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TopicStatus.notStarted;
      case 1:
        return TopicStatus.inProgress;
      case 2:
        return TopicStatus.completed;
      default:
        return TopicStatus.notStarted;
    }
  }

  @override
  void write(BinaryWriter writer, TopicStatus obj) {
    switch (obj) {
      case TopicStatus.notStarted:
        writer.writeByte(0);
        break;
      case TopicStatus.inProgress:
        writer.writeByte(1);
        break;
      case TopicStatus.completed:
        writer.writeByte(2);
        break;
    }
  }
}

class Topic {
  final String id;
  String name;
  int estimatedTimeMinutes;
  TopicStatus status;

  Topic({
    String? id,
    required this.name,
    required this.estimatedTimeMinutes,
    this.status = TopicStatus.notStarted,
  }) : id = id ?? const Uuid().v4();
}

class TopicAdapter extends TypeAdapter<Topic> {
  @override
  final int typeId = 1;

  @override
  Topic read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    
    TopicStatus parsedStatus = TopicStatus.notStarted;
    if (fields[3] is bool) {
      parsedStatus = (fields[3] as bool) ? TopicStatus.completed : TopicStatus.notStarted;
    } else if (fields[3] is TopicStatus) {
      parsedStatus = fields[3] as TopicStatus;
    }

    return Topic(
      id: fields[0] as String?,
      name: fields[1] as String,
      estimatedTimeMinutes: fields[2] as int,
      status: parsedStatus,
    );
  }

  @override
  void write(BinaryWriter writer, Topic obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.estimatedTimeMinutes)
      ..writeByte(3)
      ..write(obj.status);
  }
}
