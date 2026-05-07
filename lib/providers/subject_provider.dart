import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../services/subject_service.dart';

final subjectServiceProvider = Provider((ref) => SubjectService());

final subjectsProvider = AsyncNotifierProvider<SubjectNotifier, List<Subject>>(
  SubjectNotifier.new,
);

class SubjectNotifier extends AsyncNotifier<List<Subject>> {
  late final SubjectService _service;

  @override
  FutureOr<List<Subject>> build() async {
    _service = ref.watch(subjectServiceProvider);
    return _service.getSubjects();
  }

  Future<void> _reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getSubjects());
  }

  Future<void> addSubject(String name, String? description) async {
    final newSubject = Subject(name: name, description: description);
    await _service.addSubject(newSubject);
    await _reload();
  }

  Future<void> updateSubject(Subject subject, String name, String? description) async {
    final updatedSubject = Subject(
      id: subject.id,
      name: name,
      description: description,
      topics: subject.topics,
    );
    await _service.updateSubject(updatedSubject);
    await _reload();
  }

  Future<void> deleteSubject(String id) async {
    await _service.deleteSubject(id);
    await _reload();
  }

  Future<void> addTopic(Subject subject, String topicName, int estimatedTime) async {
    final newTopic = Topic(name: topicName, estimatedTimeMinutes: estimatedTime);
    final updatedTopics = List<Topic>.from(subject.topics)..add(newTopic);
    final updatedSubject = Subject(
      id: subject.id,
      name: subject.name,
      description: subject.description,
      topics: updatedTopics,
    );
    await _service.updateSubject(updatedSubject);
    await _reload();
  }

  Future<void> updateTopic(Subject subject, Topic topic, String name, int estimatedTime) async {
    final updatedTopics = subject.topics.map((t) {
      if (t.id == topic.id) {
        return Topic(
          id: topic.id,
          name: name,
          estimatedTimeMinutes: estimatedTime,
          status: topic.status,
        );
      }
      return t;
    }).toList();

    final updatedSubject = Subject(
      id: subject.id,
      name: subject.name,
      description: subject.description,
      topics: updatedTopics,
    );
    await _service.updateSubject(updatedSubject);
    await _reload();
  }

  Future<void> updateTopicStatus(Subject subject, Topic topic, TopicStatus status) async {
    final updatedTopics = subject.topics.map((t) {
      if (t.id == topic.id) {
        return Topic(
          id: topic.id,
          name: t.name,
          estimatedTimeMinutes: t.estimatedTimeMinutes,
          status: status,
        );
      }
      return t;
    }).toList();

    final updatedSubject = Subject(
      id: subject.id,
      name: subject.name,
      description: subject.description,
      topics: updatedTopics,
    );
    await _service.updateSubject(updatedSubject);
    await _reload();
  }

  Future<void> deleteTopic(Subject subject, String topicId) async {
    final updatedTopics = subject.topics.where((t) => t.id != topicId).toList();
    final updatedSubject = Subject(
      id: subject.id,
      name: subject.name,
      description: subject.description,
      topics: updatedTopics,
    );
    await _service.updateSubject(updatedSubject);
    await _reload();
  }
}
