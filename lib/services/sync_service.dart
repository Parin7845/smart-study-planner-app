import 'package:hive_flutter/hive_flutter.dart';
import '../models/sync_queue_item.dart';

class SyncService {
  static const String boxName = 'sync_queue_box';

  Future<Box<SyncQueueItem>> get _box async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox<SyncQueueItem>(boxName);
    }
    return Hive.box<SyncQueueItem>(boxName);
  }

  Future<void> enqueueChange(String collection, String operation, String payloadJson) async {
    final box = await _box;
    final item = SyncQueueItem(
      collection: collection,
      operation: operation,
      payloadJson: payloadJson,
    );
    await box.put(item.id, item);
  }

  Future<int> getPendingSyncCount() async {
    final box = await _box;
    return box.length;
  }

  // Ready for Firebase Synchronization
  Future<void> synchronizeWithCloud() async {
    final box = await _box;
    if (box.isEmpty) return;

    final items = box.values.toList();
    items.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (var item in items) {
      // Simulate network request to Firestore
      await Future.delayed(const Duration(milliseconds: 300));
      
      // On success, remove from offline queue
      await box.delete(item.id);
    }
  }
}
