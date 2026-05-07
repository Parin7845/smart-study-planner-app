import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/search_provider.dart';
import '../providers/subject_provider.dart';
import '../models/topic.dart';
import '../widgets/empty_state.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(searchFilterProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final subjectsAsync = ref.watch(subjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear Filters',
            onPressed: () {
              ref.read(searchFilterProvider.notifier).clearFilters();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search topics...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              ),
              onChanged: (val) {
                ref.read(searchFilterProvider.notifier).updateQuery(val);
              },
            ),
          ),

          // Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Subject Dropdown
                    Expanded(
                      flex: 2,
                      child: subjectsAsync.when(
                        data: (subjects) {
                          return DropdownButtonFormField<String?>(
                            decoration: const InputDecoration(
                              labelText: 'Subject',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            value: filterState.selectedSubjectId,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem(value: null, child: Text('All Subjects')),
                              ...subjects.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))),
                            ],
                            onChanged: (val) {
                              ref.read(searchFilterProvider.notifier).updateSubject(val);
                            },
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const Text('Error loading subjects'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Date Filter
                    Expanded(
                      flex: 1,
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: filterState.selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            ref.read(searchFilterProvider.notifier).updateDate(date);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          child: Text(
                            filterState.selectedDate != null 
                                ? DateFormat('MM/dd').format(filterState.selectedDate!) 
                                : 'Any',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      _buildStatusChip(context, ref, filterState, null, 'All'),
                      const SizedBox(width: 8),
                      _buildStatusChip(context, ref, filterState, TopicStatus.notStarted, 'Not Started'),
                      const SizedBox(width: 8),
                      _buildStatusChip(context, ref, filterState, TopicStatus.inProgress, 'In Progress'),
                      const SizedBox(width: 8),
                      _buildStatusChip(context, ref, filterState, TopicStatus.completed, 'Completed'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 32),

          // Results List
          Expanded(
            child: resultsAsync.when(
              data: (results) {
                if (results.isEmpty) {
                  return const EmptyState(
                    title: 'No Results Found',
                    message: 'Try adjusting your search query or filters.',
                    icon: Icons.search_off_rounded,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final res = results[index];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: ListTile(
                        title: Text(res.topic.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Subject: ${res.subject.name}'),
                            if (res.scheduledDate != null)
                              Text('Scheduled: ${DateFormat('MMM dd, yyyy').format(res.scheduledDate!)}'),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: res.topic.status == TopicStatus.completed 
                                ? Colors.green.withOpacity(0.2)
                                : res.topic.status == TopicStatus.inProgress
                                    ? Colors.orange.withOpacity(0.2)
                                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            res.topic.status.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: res.topic.status == TopicStatus.completed 
                                  ? Colors.green.shade800
                                  : res.topic.status == TopicStatus.inProgress
                                      ? Colors.orange.shade800
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, WidgetRef ref, SearchFilterState state, TopicStatus? status, String label) {
    final isSelected = state.selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        ref.read(searchFilterProvider.notifier).updateStatus(status);
      },
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}
