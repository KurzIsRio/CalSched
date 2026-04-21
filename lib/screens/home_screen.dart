
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:myapp/models/routine_task.dart';
import 'package:myapp/services/notification_service.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:myapp/ui/add_edit_subject_page.dart';

class HomeScreen extends StatefulWidget {
  final Isar isar;

  const HomeScreen({super.key, required this.isar});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RoutineTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    NotificationService().requestNotificationsPermission();
    _loadTasks();
  }

  void _loadTasks() async {
    final tasks = await widget.isar.routineTasks.where().sortByTitle().findAll();
    if (mounted) {
      setState(() {
        _tasks = tasks;
      });
    }
  }

  void _deleteTask(int id) async {
    await widget.isar.writeTxn(() async {
      await widget.isar.routineTasks.delete(id);
    });
    _loadTasks();
    await NotificationService().cancelNotification(id: id);
  }

  void _toggleTask(RoutineTask task) async {
    task.isEnabled = !task.isEnabled;
    await widget.isar.writeTxn(() async {
      await widget.isar.routineTasks.put(task);
    });
    _loadTasks();

    if (task.isEnabled) {
      for (var day in task.activeDays) {
        final dayIndex = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].indexOf(day) + 1;
        await NotificationService().scheduleWeeklyNotification(
          id: task.id,
          title: task.title,
          body: 'Time for your scheduled routine!',
          day: dayIndex,
          hour: task.hour,
          minute: task.minute,
          priority: task.priority,
          customRingtonePath: task.customRingtonePath,
        );
      }
    } else {
      await NotificationService().cancelNotification(id: task.id);
    }
  }

  Future<void> _showAddTaskDialog({RoutineTask? task}) async {
    final titleController = TextEditingController(text: task?.title);
    final categories = ['Class', 'Work'];
    String selectedCategory = task?.category ?? categories.first;
    TimeOfDay? selectedTime = task != null ? TimeOfDay(hour: task.hour, minute: task.minute) : null;
    final selectedDays = Set<String>.from(task?.activeDays ?? []);
    String? customRingtonePath = task?.customRingtonePath;
    String? ringtoneName = customRingtonePath != null ? path.basename(customRingtonePath) : null;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task == null ? 'Add New Schedule' : 'Edit Schedule',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      items: categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          setModalState(() {
                            selectedCategory = newValue;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Time'),
                      subtitle: Text(selectedTime?.format(context) ?? 'Select time'),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime ?? TimeOfDay.now(),
                        );
                        if (time != null) {
                          setModalState(() {
                            selectedTime = time;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day) {
                        return FilterChip(
                          label: Text(day),
                          selected: selectedDays.contains(day),
                          onSelected: (selected) {
                            setModalState(() {
                              if (selected) {
                                selectedDays.add(day);
                              } else {
                                selectedDays.remove(day);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Ringtone'),
                      subtitle: Text(ringtoneName ?? 'Default'),
                      trailing: const Icon(Icons.music_note),
                      onTap: () async {
                        FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.audio);
                        if (result != null) {
                          final sourceFile = File(result.files.single.path!);
                          final appDir = await getApplicationDocumentsDirectory();
                          final newPath = path.join(appDir.path, path.basename(sourceFile.path));
                          final newFile = await sourceFile.copy(newPath);
                          setModalState(() {
                            customRingtonePath = newFile.path;
                            ringtoneName = path.basename(newFile.path);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            if (titleController.text.isNotEmpty && selectedTime != null && selectedDays.isNotEmpty) {
                              Navigator.pop(context, true);
                            }
                          },
                          child: Text(task == null ? 'Add' : 'Save'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == true) {
      final days = selectedDays.toList();
      const dayOrder = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      days.sort((a, b) => dayOrder.indexOf(a).compareTo(dayOrder.indexOf(b)));

      final routine = task ?? RoutineTask();
      routine
        ..title = titleController.text
        ..category = selectedCategory
        ..activeDays = days
        ..hour = selectedTime!.hour
        ..minute = selectedTime!.minute
        ..customRingtonePath = customRingtonePath
        ..priority = task?.priority ?? 'Low';

      await widget.isar.writeTxn(() async {
        await widget.isar.routineTasks.put(routine);
      });

      if (routine.isEnabled) {
        for (var day in routine.activeDays) {
          final dayIndex = dayOrder.indexOf(day) + 1;
          await NotificationService().scheduleWeeklyNotification(
            id: routine.id,
            title: routine.title,
            body: 'Time for your scheduled routine!',
            day: dayIndex,
            hour: routine.hour,
            minute: routine.minute,
            priority: routine.priority,
            customRingtonePath: routine.customRingtonePath,
          );
        }
      }
      _loadTasks();
    }
  }

  Widget _buildTaskList(String category) {
    final categoryTasks = _tasks.where((task) => task.category == category).toList();

    if (categoryTasks.isEmpty) {
      return Center(child: Text('No schedules for $category yet.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: categoryTasks.length,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        indent: 16,
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        final task = categoryTasks[index];
        return _TaskTile(
          task: task,
          onToggle: () => _toggleTask(task),
          onTap: () => _showAddTaskDialog(task: task),
          onLongPress: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Schedule?'),
                content: const Text('Are you sure you want to delete this schedule?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              _deleteTask(task.id);
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Schedules', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditSubjectPage()),
                );
              },
              icon: const Icon(Icons.add_box_outlined),
              tooltip: 'Add Subject',
            ),
            IconButton(
              onPressed: () {
                NotificationService().show(
                  id: 999,
                  title: 'Test Notification',
                  body: 'This is a test notification from the app.',
                );
              },
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Test Notification',
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.black,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Class'),
              Tab(text: 'Work'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTaskList('Class'),
            _buildTaskList('Work'),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final RoutineTask task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay(hour: task.hour, minute: task.minute);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDays(task.activeDays)} at ${time.format(context)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Switch(
              value: task.isEnabled,
              onChanged: (isEnabled) => onToggle(),
              activeTrackColor: Theme.of(context).colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDays(List<String> days) {
    if (days.length == 7) return 'Everyday';
    final daySet = days.toSet();
    if (daySet.containsAll(['Mon', 'Tue', 'Wed', 'Thu', 'Fri']) && days.length == 5) return 'Weekdays';
    if (daySet.containsAll(['Sat', 'Sun']) && days.length == 2) return 'Weekends';
    return days.join(', ');
  }
}
