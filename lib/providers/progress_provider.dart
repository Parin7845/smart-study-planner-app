import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'subject_provider.dart';
import '../models/topic.dart';

class ProgressStats {
  final int totalTopics;
  final int completedTopics;
  final int inProgressTopics;
  final int notStartedTopics;
  final double overallPercentage;

  ProgressStats({
    required this.totalTopics,
    required this.completedTopics,
    required this.inProgressTopics,
    required this.notStartedTopics,
    required this.overallPercentage,
  });
}

final progressProvider = Provider<AsyncValue<ProgressStats>>((ref) {
  final subjectsAsync = ref.watch(subjectsProvider);

  return subjectsAsync.whenData((subjects) {
    int total = 0;
    int completed = 0;
    int inProgress = 0;
    int notStarted = 0;

    for (var subject in subjects) {
      for (var topic in subject.topics) {
        total++;
        if (topic.status == TopicStatus.completed) completed++;
        else if (topic.status == TopicStatus.inProgress) inProgress++;
        else notStarted++;
      }
    }

    final percentage = total == 0 ? 0.0 : (completed / total);

    return ProgressStats(
      totalTopics: total,
      completedTopics: completed,
      inProgressTopics: inProgress,
      notStartedTopics: notStarted,
      overallPercentage: percentage,
    );
  });
});
