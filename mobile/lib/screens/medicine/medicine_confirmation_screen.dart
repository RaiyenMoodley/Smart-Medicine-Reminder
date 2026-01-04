import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medicine_provider.dart';
import '../schedule/create_schedule_screen.dart';

class MedicineConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> identificationData;
  final String imagePath;

  const MedicineConfirmationScreen({
    super.key,
    required this.identificationData,
    required this.imagePath,
  });

  @override
  State<MedicineConfirmationScreen> createState() =>
      _MedicineConfirmationScreenState();
}

class _MedicineConfirmationScreenState
    extends State<MedicineConfirmationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _strengthController = TextEditingController();
  String _selectedForm = 'tablet';
  int? _confidenceScore;

  final List<String> _forms = [
    'tablet',
    'capsule',
    'syrup',
    'injection',
    'cream',
    'drops',
    'spray',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    final detected = widget.identificationData['detected'] as Map<String, dynamic>?;
    _confidenceScore = widget.identificationData['confidence_score'] as int?;
    
    if (detected != null) {
      _nameController.text = detected['name'] ?? '';
      _strengthController.text = detected['strength'] ?? '';
      _selectedForm = detected['form'] ?? 'tablet';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _strengthController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSave() async {
    if (!_formKey.currentState!.validate()) return;

    final medicineProvider =
        Provider.of<MedicineProvider>(context, listen: false);

    final identificationId = widget.identificationData['identification_id'] as int;
    
    // Check if user made corrections
    final detected = widget.identificationData['detected'] as Map<String, dynamic>?;
    Map<String, dynamic>? corrections;
    
    if (detected != null) {
      final hasChanges = 
          _nameController.text.trim() != (detected['name'] ?? '') ||
          _strengthController.text.trim() != (detected['strength'] ?? '') ||
          _selectedForm != (detected['form'] ?? 'tablet');
      
      if (hasChanges) {
        corrections = {
          'name': _nameController.text.trim(),
          'strength': _strengthController.text.trim().isEmpty
              ? null
              : _strengthController.text.trim(),
          'form': _selectedForm,
        };
      }
    }

    final medicine = await medicineProvider.confirmMedicine(
      identificationId: identificationId,
      confirmed: true,
      corrections: corrections,
    );

    if (!mounted) return;

    if (medicine != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CreateScheduleScreen(medicineId: medicine.id),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medicineProvider.error ?? 'Failed to confirm medicine',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getConfidenceColor() {
    if (_confidenceScore == null) return Colors.grey;
    if (_confidenceScore! >= 70) return Colors.green;
    if (_confidenceScore! >= 40) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Medicine Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_confidenceScore != null) ...[
                  Card(
                    color: _getConfidenceColor().withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            _confidenceScore! >= 70
                                ? Icons.check_circle
                                : Icons.warning,
                            color: _getConfidenceColor(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Confidence: $_confidenceScore%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _getConfidenceColor(),
                                  ),
                                ),
                                if (_confidenceScore! < 70)
                                  const Text(
                                    'Please review and correct the information below',
                                    style: TextStyle(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                const Text(
                  'Please review and confirm the detected information:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Medicine Name *',
                    prefixIcon: Icon(Icons.medication),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter medicine name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _strengthController,
                  decoration: const InputDecoration(
                    labelText: 'Strength (e.g., 500mg)',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedForm,
                  decoration: const InputDecoration(
                    labelText: 'Form',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _forms.map((form) {
                    return DropdownMenuItem(
                      value: form,
                      child: Text(form.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedForm = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _confirmAndSave,
                  child: const Text('Confirm and Continue'),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

