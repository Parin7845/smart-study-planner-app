import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import 'subject_provider.dart';
import 'schedule_provider.dart';

class SearchFilterState {
  final String searchQuery;
  final String? selectedSubjectId;
  final TopicStatus? selectedStatus;
  final DateTime? selectedDate;

  SearchFilterState({
    this.searchQuery = '',
    this.selectedSubjectId,
    this.selectedStatus,
    this.selectedDate,
  });

  SearchFilterState copyWith({
    String? searchQuery,
    String? selectedSubjectId,
    TopicStatus? selectedStatus,
    DateTime? selectedDate,
    bool clearSubject = false,
    bool clearStatus = false,
    bool clearDate = false,
  }) {
    return SearchFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSubjectId: clearSubject ? null : (selectedSubjectId ?? this.selectedSubjectId),
      selectedStatus: clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
    );
  }
}

class SearchFilterNotifier extends Notifier<SearchFilterState> {
  @override
  SearchFilterState build() {
    return SearchFilterState();
  }

  void updateQuery(String query) => state = state.copyWith(searchQuery: query);
  void updateSubject(String? subjectId) => state = state.copyWith(selectedSubjectId: subjectId, clearSubject: subjectId == null);
  void updateStatus(TopicStatus? status) => state = state.copyWith(selectedStatus: status, clearStatus: status == null);
  void updateDate(DateTime? date) => state = state.copyWith(selectedDate: date, clearDate: date == null);
  void clearFilters() => state = SearchFilterState();
}

final searchFilterProvider = NotifierProvider<SearchFilterNotifier, SearchFilterState>(() {
  return SearchFilterNotifier();
});

class TopicSearchResult {
  final Subject subject;
  final Topic topic;
  final DateTime? scheduledDate;

  TopicSearchResult({required this.subject, required this.topic, this.scheduledDate});
}

final searchResultsProvider = Provider<AsyncValue<List<TopicSearchResult>>>((ref) {
  final filter = ref.watch(searchFilterProvider);
  final subjectsAsync = ref.watch(subjectsProvider);
  final schedulesAsync = ref.watch(scheduleProvider);

  if (subjectsAsync is AsyncLoading || schedulesAsync is AsyncLoading) {
    return const AsyncValue.loading();
  }

  try {
    final subjects = subjectsAsync.value ?? [];
    final schedules = schedulesAsync.value ?? [];

    List<TopicSearchResult> results = [];

    for (var subject in subjects) {
      if (filter.selectedSubjectId != null && filter.selectedSubjectId != subject.id) {
        continue;
      }

      for (var topic in subject.topics) {
        if (filter.selectedStatus != null && filter.selectedStatus != topic.status) {
          continue;
        }

        if (filter.searchQuery.isNotEmpty && !topic.name.toLowerCase().contains(filter.searchQuery.toLowerCase())) {
          continue;
        }

        // Find if this topic is scheduled
        final topicSchedules = schedules.where((s) => s.topicId == topic.id).toList();
        DateTime? scheduledDate;
        if (topicSchedules.isNotEmpty) {
          topicSchedules.sort((a, b) => a.date.compareTo(b.date));
          scheduledDate = topicSchedules.first.date;
        }

        if (filter.selectedDate != null) {
          if (scheduledDate == null) continue;
          if (scheduledDate.year != filter.selectedDate!.year ||
              scheduledDate.month != filter.selectedDate!.month ||
              scheduledDate.day != filter.selectedDate!.day) {
            continue;
          }
        }

        results.add(TopicSearchResult(subject: subject, topic: topic, scheduledDate: scheduledDate));
      }
    }

    return AsyncValue.data(results);
  } catch (e, st) {
    return AsyncValue.error(e, st);
  }
});
