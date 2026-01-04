import 'package:flutter/foundation.dart';
import '../utils/api_client.dart';
import '../utils/notification_service.dart';
import '../models/schedule.dart';
import 'package:intl/intl.dart';

class ScheduleProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final NotificationService _notificationService = NotificationService();
  List<Schedule> _schedules = [];
  bool _isLoading = false;
  String? _error;
  
  List<Schedule> get schedules => _schedules;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<void> loadSchedules({bool? isActive}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.getSchedules(isActive: isActive);
      if (response.statusCode == 200) {
        final data = response.data;
        _schedules = (data['results'] as List)
            .map((json) => Schedule.fromJson(json))
            .toList();
        
        // Schedule notifications for active schedules
        await _scheduleNotifications();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> createSchedule(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.createSchedule(data);
      if (response.statusCode == 201) {
        final schedule = Schedule.fromJson(response.data);
        _schedules.add(schedule);
        
        // Schedule notifications
        await _scheduleNotificationsForSchedule(schedule);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<bool> updateSchedule(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.updateSchedule(id, data);
      if (response.statusCode == 200) {
        final index = _schedules.indexWhere((s) => s.id == id);
        if (index != -1) {
          _schedules[index] = Schedule.fromJson(response.data);
          await _scheduleNotificationsForSchedule(_schedules[index]);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<bool> deleteSchedule(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.deleteSchedule(id);
      if (response.statusCode == 204) {
        // Cancel notifications for this schedule
        final schedule = _schedules.firstWhere((s) => s.id == id);
        await _cancelNotificationsForSchedule(schedule);
        
        _schedules.removeWhere((s) => s.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<void> _scheduleNotifications() async {
    for (final schedule in _schedules.where((s) => s.isActive)) {
      await _scheduleNotificationsForSchedule(schedule);
    }
  }
  
  Future<void> _scheduleNotificationsForSchedule(Schedule schedule) async {
    if (!schedule.isActive) return;
    
    final startDate = DateTime.parse(schedule.startDate);
    final now = DateTime.now();
    
    // Cancel existing notifications for this schedule
    await _cancelNotificationsForSchedule(schedule);
    
    // Schedule notifications for each reminder time
    for (int i = 0; i < schedule.reminderTimes.length; i++) {
      final timeStr = schedule.reminderTimes[i];
      final timeParts = timeStr.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      
      // Calculate next occurrence
      var scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      
      // If time has passed today, schedule for tomorrow
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }
      
      // Ensure it's after start date
      if (scheduledTime.isBefore(startDate)) {
        scheduledTime = DateTime(
          startDate.year,
          startDate.month,
          startDate.day,
          hour,
          minute,
        );
      }
      
      // Create unique notification ID
      final notificationId = schedule.id * 1000 + i;
      
      await _notificationService.scheduleReminder(
        id: notificationId,
        title: 'Medicine Reminder',
        body: 'Time to take ${schedule.medicine.name} - ${schedule.dosage}',
        scheduledTime: scheduledTime,
      );
    }
  }
  
  Future<void> _cancelNotificationsForSchedule(Schedule schedule) async {
    for (int i = 0; i < schedule.reminderTimes.length; i++) {
      final notificationId = schedule.id * 1000 + i;
      await _notificationService.cancelReminder(notificationId);
    }
  }
}

