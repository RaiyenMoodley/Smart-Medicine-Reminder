import 'medicine.dart';

class Schedule {
  final int id;
  final Medicine medicine;
  final String dosage;
  final int frequencyPerDay;
  final List<String> reminderTimes;
  final String startDate;
  final String? endDate;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  Schedule({
    required this.id,
    required this.medicine,
    required this.dosage,
    required this.frequencyPerDay,
    required this.reminderTimes,
    required this.startDate,
    this.endDate,
    required this.isActive,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'],
      medicine: Medicine.fromJson(json['medicine']),
      dosage: json['dosage'],
      frequencyPerDay: json['frequency_per_day'],
      reminderTimes: List<String>.from(json['reminder_times']),
      startDate: json['start_date'],
      endDate: json['end_date'],
      isActive: json['is_active'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicine': medicine.toJson(),
      'dosage': dosage,
      'frequency_per_day': frequencyPerDay,
      'reminder_times': reminderTimes,
      'start_date': startDate,
      'end_date': endDate,
      'is_active': isActive,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

