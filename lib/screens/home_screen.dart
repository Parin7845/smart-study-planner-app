import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/subject_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/schedule_provider.dart';
import '../models/topic.dart';
import '../models/subject.dart';
import '../models/study_schedule.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final schedulesAsync = ref.watch(scheduleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: subjectsAsync.when(
        data: (subjects) {
          if (subjects.isEmpty) {
            return Center(
              child: Text(
                'Welcome! Go to Subjects to get started.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }

          return progressAsync.when(
            data: (progress) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overall Linear Progress Bar
                    Text(
                      'Overall Completion',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress.overallPercentage,
                        minHeight: 12,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            context,
                            'Subjects',
                            subjects.length.toString(),
                            Icons.menu_book,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            context,
                            'Pending',
                            (progress.totalTopics - progress.completedTopics).toString(),
                            Icons.pending_actions,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            context,
                            'Completed',
                            progress.completedTopics.toString(),
                            Icons.check_circle_outline,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Pie Chart & Daily Progress
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Card(
                            elevation: 0,
                            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  Text(
                                    'Topic Status',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 120,
                                    child: progress.totalTopics == 0
                                        ? const Center(child: Text('No Data'))
                                        : PieChart(
                                            PieChartData(
                                              sectionsSpace: 2,
                                              centerSpaceRadius: 25,
                                              sections: [
                                                PieChartSectionData(
                                                  color: Colors.green,
                                                  value: progress.completedTopics.toDouble(),
                                                  title: '',
                                                  radius: 20,
                                                ),
                                                PieChartSectionData(
                                                  color: Colors.orange,
                                                  value: progress.inProgressTopics.toDouble(),
                                                  title: '',
                                                  radius: 20,
                                                ),
                                                PieChartSectionData(
                                                  color: Colors.grey,
                                                  value: progress.notStartedTopics.toDouble(),
                                                  title: '',
                                                  radius: 20,
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildLegendItem('Completed', Colors.green),
                                  _buildLegendItem('In Progress', Colors.orange),
                                  _buildLegendItem('Not Started', Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: schedulesAsync.when(
                            data: (schedules) => _buildUpcomingSchedules(context, schedules, subjects),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const SizedBox(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Smart Insights
                    Text(
                      'Smart Insights',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildSmartInsights(context, subjects),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUpcomingSchedules(BuildContext context, List<StudySchedule> schedules, List<Subject> subjects) {
    final now = DateTime.now();
    final upcoming = schedules
        .where((s) => s.startTime.isAfter(now) && !s.isCompleted)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
                const SizedBox(width: 8),
                Text(
                  'Up Next',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (upcoming.isEmpty)
              Text(
                'No upcoming sessions today.',
                style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
              )
            else
              ...upcoming.take(2).map((schedule) {
                final subject = subjects.firstWhere(
                  (s) => s.id == schedule.subjectId,
                  orElse: () => Subject(name: 'Unknown'),
                );
                final topic = subject.topics.firstWhere(
                  (t) => t.id == schedule.topicId,
                  orElse: () => Topic(name: 'Unknown', estimatedTimeMinutes: 0),
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          DateFormat('HH:mm').format(schedule.startTime),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topic.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              subject.name,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartInsights(BuildContext context, List<Subject> subjects) {
    List<Map<String, dynamic>> subjectStats = [];

    for (var sub in subjects) {
      if (sub.topics.isEmpty) continue;
      int comp = sub.topics.where((t) => t.status == TopicStatus.completed).length;
      double pct = comp / sub.topics.length;
      subjectStats.add({'subject': sub, 'percent': pct});
    }

    if (subjectStats.isEmpty) {
      return const Text('Add topics to your subjects to see personalized study insights.');
    }

    // Sort to find the lowest completion percentage
    subjectStats.sort((a, b) => (a['percent'] as double).compareTo(b['percent'] as double));
    final lowest = subjectStats.first['subject'] as Subject;
    final lowestPct = subjectStats.first['percent'] as double;

    // Find the next logical topic to study in that subject
    Topic? nextTopic;
    try {
      nextTopic = lowest.topics.firstWhere((t) => t.status == TopicStatus.inProgress);
    } catch (_) {
      try {
        nextTopic = lowest.topics.firstWhere((t) => t.status == TopicStatus.notStarted);
      } catch (_) {}
    }

    return Column(
      children: [
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.errorContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.error.withOpacity(0.2),
              child: Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
            ),
            title: Text(
              'Needs Attention: ${lowest.name}',
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onErrorContainer),
            ),
            subtitle: Text(
              'Only ${(lowestPct * 100).toStringAsFixed(0)}% completed. Consider focusing your next session here.',
              style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer.withOpacity(0.9)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (nextTopic != null)
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.secondaryContainer,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                child: Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.onSecondaryContainer),
              ),
              title: Text(
                'Suggested Next Topic',
                style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSecondaryContainer),
              ),
              subtitle: Text(
                '${nextTopic.name} (${nextTopic.estimatedTimeMinutes} mins)',
                style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer.withOpacity(0.9)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          ),
      ],
    );
  }
}
