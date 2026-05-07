import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class SyncQueueItem {
  final String id;
  final String collection;
  final String operation; // CREATE, UPDATE, DELETE
  final String payloadJson;
  final DateTime timestamp;

  SyncQueueItem({
    String? id,
    required this.collection,
    required this.operation,
    required this.payloadJson,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();
}

class SyncQueueItemAdapter extends TypeAdapter<SyncQueueItem> {
  @override
  final int typeId = 4;

  @override
  SyncQueueItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncQueueItem(
      id: fields[0] as String?,
      collection: fields[1] as String,
      operation: fields[2] as String,
      payloadJson: fields[3] as String,
      timestamp: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SyncQueueItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.collection)
      ..writeByte(2)
      ..write(obj.operation)
      ..writeByte(3)
      ..write(obj.payloadJson)
      ..writeByte(4)
      ..write(obj.timestamp);
  }
}
