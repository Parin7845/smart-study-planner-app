import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/schedule_provider.dart';
import '../providers/subject_provider.dart';
import '../models/study_schedule.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../widgets/empty_state.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  void _showAddScheduleDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const AddScheduleBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedulesAsync = ref.watch(scheduleProvider);
    final subjectsAsync = ref.watch(subjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Schedule'),
      ),
      body: Column(
        children: [
          // Calendar Strip
          _buildCalendarStrip(),
          const Divider(),
          // Schedules List
          Expanded(
            child: schedulesAsync.when(
              data: (schedules) {
                final dailySchedules = schedules.where((s) {
                  return s.date.year == _selectedDate.year &&
                      s.date.month == _selectedDate.month &&
                      s.date.day == _selectedDate.day;
                }).toList();

                if (dailySchedules.isEmpty) {
                  return const EmptyState(
                    title: 'Free Day',
                    message: 'No study sessions scheduled for this date.',
                    icon: Icons.event_available,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dailySchedules.length,
                  itemBuilder: (context, index) {
                    final schedule = dailySchedules[index];
                    return _buildScheduleCard(schedule, subjectsAsync);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddScheduleDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCalendarStrip() {
    final today = DateTime.now();
    final dates = List.generate(30, (index) => today.add(Duration(days: index - 5)));

    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        controller: ScrollController(initialScrollOffset: 5 * 64.0), // center today roughly
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;
          final isToday = date.year == today.year &&
              date.month == today.month &&
              date.day == today.day;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = DateTime(date.year, date.month, date.day);
              });
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: isToday && !isSelected
                    ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('MMM').format(date),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    DateFormat('E').format(date),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(StudySchedule schedule, AsyncValue<List<Subject>> subjectsAsync) {
    return subjectsAsync.when(
      data: (subjects) {
        final subject = subjects.firstWhere(
          (s) => s.id == schedule.subjectId,
          orElse: () => Subject(name: 'Unknown Subject'),
        );
        final topic = subject.topics.firstWhere(
          (t) => t.id == schedule.topicId,
          orElse: () => Topic(name: 'Unknown Topic', estimatedTimeMinutes: 0),
        );

        final endTime = schedule.startTime.add(Duration(minutes: schedule.durationMinutes));

        return Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeline indicator
                Column(
                  children: [
                    Text(
                      DateFormat('hh:mm a').format(schedule.startTime),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 2,
                      height: 40,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('hh:mm a').format(endTime),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Card Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: schedule.isCompleted ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subject.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.timer_outlined, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text('${schedule.durationMinutes} mins'),
                        ],
                      ),
                    ],
                  ),
                ),
                // Actions
                Checkbox(
                  value: schedule.isCompleted,
                  onChanged: (val) {
                    ref.read(scheduleProvider.notifier).toggleCompletion(schedule);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    ref.read(scheduleProvider.notifier).deleteSchedule(schedule.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Schedule deleted')),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (_, __) => const SizedBox(),
    );
  }
}

class AddScheduleBottomSheet extends ConsumerStatefulWidget {
  const AddScheduleBottomSheet({super.key});

  @override
  ConsumerState<AddScheduleBottomSheet> createState() => _AddScheduleBottomSheetState();
}

class _AddScheduleBottomSheetState extends ConsumerState<AddScheduleBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  Subject? _selectedSubject;
  Topic? _selectedTopic;
  DateTime _selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  TimeOfDay _selectedTime = TimeOfDay.now();
  final _durationController = TextEditingController();

  void _submit() {
    if (_formKey.currentState!.validate() && _selectedSubject != null && _selectedTopic != null) {
      final startTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final schedule = StudySchedule(
        subjectId: _selectedSubject!.id,
        topicId: _selectedTopic!.id,
        date: _selectedDate,
        startTime: startTime,
        durationMinutes: int.parse(_durationController.text.trim()),
      );

      ref.read(scheduleProvider.notifier).addSchedule(schedule);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Study session scheduled successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: subjectsAsync.when(
        data: (subjects) {
          if (subjects.isEmpty) {
            return const SizedBox(
              height: 200,
              child: Center(child: Text('Please add subjects and topics first.')),
            );
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Schedule Session',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Subject>(
                    decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()),
                    value: _selectedSubject,
                    items: subjects.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedSubject = val;
                        _selectedTopic = null; // reset topic
                      });
                    },
                    validator: (val) => val == null ? 'Select a subject' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Topic>(
                    decoration: const InputDecoration(labelText: 'Topic', border: OutlineInputBorder()),
                    value: _selectedTopic,
                    items: _selectedSubject?.topics.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList() ?? [],
                    onChanged: (val) {
                      setState(() {
                        _selectedTopic = val;
                        if (val != null) {
                          _durationController.text = val.estimatedTimeMinutes.toString();
                        }
                      });
                    },
                    validator: (val) => val == null ? 'Select a topic' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now(), // past-date restriction
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() => _selectedDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Date', border: OutlineInputBorder()),
                            child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                            );
                            if (time != null) {
                              setState(() => _selectedTime = time);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Start Time', border: OutlineInputBorder()),
                            child: Text(_selectedTime.format(context)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'Duration (Minutes)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Required';
                      if (int.tryParse(val) == null) return 'Invalid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Schedule'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Text('Error: $e'),
      ),
    );
  }
}
