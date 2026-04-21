import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../repositories/subject_repository.dart';

class AddEditSubjectPage extends StatefulWidget {
  final Subject? subject;

  const AddEditSubjectPage({super.key, this.subject});

  @override
  AddEditSubjectPageState createState() => AddEditSubjectPageState();
}

class AddEditSubjectPageState extends State<AddEditSubjectPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _teacherController;
  late TextEditingController _roomController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late List<String> _days;
  String? _ringtonePath;
  late Color _color;
  late String _priority;

  final SubjectRepository _subjectRepository = SubjectRepository();

  @override
  void initState() {
    super.initState();
    if (widget.subject != null) {
      _nameController = TextEditingController(text: widget.subject!.name);
      _teacherController = TextEditingController(text: widget.subject!.teacher);
      _roomController = TextEditingController(text: widget.subject!.room);
      _startTime = TimeOfDay.fromDateTime(widget.subject!.startTime);
      _endTime = TimeOfDay.fromDateTime(widget.subject!.endTime);
      _days = widget.subject!.days;
      _ringtonePath = widget.subject!.ringtonePath;
      _color = Color(widget.subject!.colorValue ?? Colors.blue.value);
      _priority = widget.subject!.priority;
    } else {
      _nameController = TextEditingController();
      _teacherController = TextEditingController();
      _roomController = TextEditingController();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay.now();
      _days = [];
      _ringtonePath = null;
      _color = Colors.blue;
      _priority = 'Low';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _teacherController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _saveSubject() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final now = DateTime.now();
      final startTime = DateTime(now.year, now.month, now.day, _startTime.hour, _startTime.minute);
      final endTime = DateTime(now.year, now.month, now.day, _endTime.hour, _endTime.minute);

      final subject = Subject(
        name: _nameController.text,
        teacher: _teacherController.text,
        room: _roomController.text,
        startTime: startTime,
        endTime: endTime,
        days: _days,
        ringtonePath: _ringtonePath,
        colorValue: _color.value,
        priority: _priority,
      );

      if (widget.subject != null) {
        subject.id = widget.subject!.id;
        await _subjectRepository.updateSubject(subject);
      } else {
        await _subjectRepository.addSubject(subject);
      }

      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject == null ? 'Add Subject' : 'Edit Subject'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Subject Name'),
                validator: (value) => value!.isEmpty ? 'Please enter a name' : null,
              ),
              TextFormField(
                controller: _teacherController,
                decoration: const InputDecoration(labelText: 'Teacher'),
              ),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: 'Room'),
              ),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['Low', 'High'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _priority = newValue!;
                  });
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Start Time'),
                      subtitle: Text(_startTime.format(context)),
                      onTap: () => _selectTime(context, true),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: const Text('End Time'),
                      subtitle: Text(_endTime.format(context)),
                      onTap: () => _selectTime(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Days'),
              Wrap(
                spacing: 8.0,
                children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day) {
                  return FilterChip(
                    label: Text(day),
                    selected: _days.contains(day),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _days.add(day);
                        } else {
                          _days.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              ListTile(
                title: const Text('Ringtone'),
                subtitle: Text(_ringtonePath ?? 'Default'),
                onTap: () {
                  // Ringtone selection logic would go here
                },
              ),
              ListTile(
                title: const Text('Color'),
                trailing: CircleAvatar(
                  backgroundColor: _color,
                ),
                onTap: () {
                  setState(() {
                    final colors = [Colors.blue, Colors.red, Colors.green, Colors.orange];
                    final currentIndex = colors.indexWhere((c) => c.value == _color.value);
                    _color = colors[(currentIndex + 1) % colors.length];
                  });
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveSubject,
                child: const Text('Save Subject'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
