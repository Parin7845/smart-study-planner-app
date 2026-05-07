import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/subject_provider.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../widgets/empty_state.dart';

class TopicManagementScreen extends ConsumerWidget {
  final String subjectId;

  const TopicManagementScreen({super.key, required this.subjectId});

  void _showTopicDialog(BuildContext context, WidgetRef ref, Subject subject, [Topic? topic]) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: topic?.name ?? '');
    final timeController = TextEditingController(text: topic?.estimatedTimeMinutes.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(topic == null ? 'Add Topic' : 'Edit Topic'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Topic Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a topic name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: timeController,
                  decoration: const InputDecoration(
                    labelText: 'Estimated Time (Minutes)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter estimated time';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final time = int.parse(timeController.text.trim());
                  if (topic == null) {
                    ref.read(subjectsProvider.notifier).addTopic(
                          subject,
                          nameController.text.trim(),
                          time,
                        );
                  } else {
                    ref.read(subjectsProvider.notifier).updateTopic(
                          subject,
                          topic,
                          nameController.text.trim(),
                          time,
                        );
                  }
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return subjectsAsync.when(
      data: (subjects) {
        final subject = subjects.firstWhere(
          (s) => s.id == subjectId,
          orElse: () => Subject(id: '', name: 'Unknown'),
        );

        if (subject.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Subject not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('${subject.name} Topics'),
          ),
          body: subject.topics.isEmpty
              ? const EmptyState(
                  title: 'No Topics',
                  message: 'Add topics to study under this subject.',
                  icon: Icons.list_alt_rounded,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: subject.topics.length,
                  itemBuilder: (context, index) {
                    final topic = subject.topics[index];
                    return Card(
                      elevation: 0,
                      color: Theme.of(context).colorScheme.surface,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                          child: Icon(
                            Icons.timer_outlined,
                            color: Theme.of(context).colorScheme.onSecondaryContainer,
                          ),
                        ),
                        title: Text(
                          topic.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              Icon(Icons.timer_outlined, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text('${topic.estimatedTimeMinutes} mins'),
                              const SizedBox(width: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: topic.status == TopicStatus.completed 
                                      ? Colors.green.withOpacity(0.2)
                                      : topic.status == TopicStatus.inProgress
                                          ? Colors.orange.withOpacity(0.2)
                                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<TopicStatus>(
                                    value: topic.status,
                                    isDense: true,
                                    iconSize: 16,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: topic.status == TopicStatus.completed 
                                          ? Colors.green.shade800
                                          : topic.status == TopicStatus.inProgress
                                              ? Colors.orange.shade800
                                              : Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: TopicStatus.notStarted, child: Text('Not Started')),
                                      DropdownMenuItem(value: TopicStatus.inProgress, child: Text('In Progress')),
                                      DropdownMenuItem(value: TopicStatus.completed, child: Text('Completed')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        ref.read(subjectsProvider.notifier).updateTopicStatus(subject, topic, val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _showTopicDialog(context, ref, subject, topic),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                ref.read(subjectsProvider.notifier).deleteTopic(subject, topic.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showTopicDialog(context, ref, subject),
            icon: const Icon(Icons.add),
            label: const Text('Add Topic'),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
