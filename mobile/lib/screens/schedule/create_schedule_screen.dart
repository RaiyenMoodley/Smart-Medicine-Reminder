import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/medicine_provider.dart';
import '../../models/medicine.dart';

class CreateScheduleScreen extends StatefulWidget {
  final int? medicineId;

  const CreateScheduleScreen({super.key, this.medicineId});

  @override
  State<CreateScheduleScreen> createState() => _CreateScheduleScreenState();
}

class _CreateScheduleScreenState extends State<CreateScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dosageController = TextEditingController(text: '1 tablet');
  final _notesController = TextEditingController();
  int _frequencyPerDay = 1;
  List<TimeOfDay> _reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
  DateTime _startDate = DateTime.now();
  Medicine? _selectedMedicine;

  @override
  void initState() {
    super.initState();
    if (widget.medicineId != null) {
      _loadMedicine();
    }
  }

  Future<void> _loadMedicine() async {
    final medicineProvider =
        Provider.of<MedicineProvider>(context, listen: false);
    await medicineProvider.loadMedicines();
    
    if (mounted) {
      setState(() {
        _selectedMedicine = medicineProvider.medicines
            .firstWhere((m) => m.id == widget.medicineId);
      });
    }
  }

  @override
  void dispose() {
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateFrequency(int frequency) {
    setState(() {
      _frequencyPerDay = frequency;
      // Adjust reminder times list
      while (_reminderTimes.length < frequency) {
        _reminderTimes.add(TimeOfDay(
          hour: 8 + _reminderTimes.length * 4,
          minute: 0,
        ));
      }
      while (_reminderTimes.length > frequency) {
        _reminderTimes.removeLast();
      }
    });
  }

  Future<void> _selectTime(int index) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTimes[index],
    );
    if (time != null) {
      setState(() {
        _reminderTimes[index] = time;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
      });
    }
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMedicine == null && widget.medicineId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a medicine'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final scheduleProvider =
        Provider.of<ScheduleProvider>(context, listen: false);

    final reminderTimesStr = _reminderTimes
        .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
        .toList();

    final success = await scheduleProvider.createSchedule({
      'medicine_id': widget.medicineId ?? _selectedMedicine!.id,
      'dosage': _dosageController.text.trim(),
      'frequency_per_day': _frequencyPerDay,
      'reminder_times': reminderTimesStr,
      'start_date': DateFormat('yyyy-MM-dd').format(_startDate),
      'notes': _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    });

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Schedule created successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            scheduleProvider.error ?? 'Failed to create schedule',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Schedule'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.medicineId == null) ...[
                  Consumer<MedicineProvider>(
                    builder: (context, medicineProvider, _) {
                      return DropdownButtonFormField<Medicine>(
                        value: _selectedMedicine,
                        decoration: const InputDecoration(
                          labelText: 'Medicine *',
                          prefixIcon: Icon(Icons.medication),
                        ),
                        items: medicineProvider.medicines.map((medicine) {
                          return DropdownMenuItem(
                            value: medicine,
                            child: Text(medicine.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedMedicine = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a medicine';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
                TextFormField(
                  controller: _dosageController,
                  decoration: const InputDecoration(
                    labelText: 'Dosage *',
                    hintText: 'e.g., 1 tablet, 5ml',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter dosage';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Frequency per day *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: List.generate(4, (index) {
                    return ButtonSegment<int>(
                      value: index + 1,
                      label: Text('${index + 1}x'),
                    );
                  }),
                  selected: {_frequencyPerDay},
                  onSelectionChanged: (Set<int> newSelection) {
                    _updateFrequency(newSelection.first);
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Reminder Times *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(_reminderTimes.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _selectTime(index),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Time ${index + 1}',
                          prefixIcon: Icon(Icons.access_time),
                          suffixIcon: Icon(Icons.arrow_drop_down),
                        ),
                        child: Text(
                          _reminderTimes[index].format(context),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                InkWell(
                  onTap: _selectStartDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Start Date *',
                      prefixIcon: Icon(Icons.calendar_today),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      DateFormat('yyyy-MM-dd').format(_startDate),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    prefixIcon: Icon(Icons.note),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveSchedule,
                  child: const Text('Create Schedule'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

