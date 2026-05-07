import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'topic.dart';

class Subject {
  final String id;
  String name;
  String? description;
  List<Topic> topics;

  Subject({
    String? id,
    required this.name,
    this.description,
    List<Topic>? topics,
  }) : id = id ?? const Uuid().v4(),
       topics = topics ?? [];
}

class SubjectAdapter extends TypeAdapter<Subject> {
  @override
  final int typeId = 0;

  @override
  Subject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Subject(
      id: fields[0] as String?,
      name: fields[1] as String,
      description: fields[2] as String?,
      topics: (fields[3] as List?)?.cast<Topic>(),
    );
  }

  @override
  void write(BinaryWriter writer, Subject obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.topics);
  }
}
