import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  late Dio _dio;
  
  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));
    
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token to requests
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        // Handle token refresh if needed
        if (error.response?.statusCode == 401) {
          // Token expired - handle refresh
          // This would typically trigger a token refresh flow
        }
        return handler.next(error);
      },
    ));
  }
  
  // Auth endpoints
  Future<Response> register(Map<String, dynamic> data) async {
    return await _dio.post('/auth/register/', data: data);
  }
  
  Future<Response> login(String email, String password) async {
    return await _dio.post('/auth/login/', data: {
      'email': email,
      'password': password,
    });
  }
  
  Future<Response> acceptDisclaimer() async {
    return await _dio.post('/auth/accept-disclaimer/');
  }
  
  // Medicine endpoints
  Future<Response> identifyMedicine(String imagePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(imagePath),
    });
    return await _dio.post('/medicine/identify/', data: formData);
  }
  
  Future<Response> confirmMedicine(Map<String, dynamic> data) async {
    return await _dio.post('/medicine/confirm/', data: data);
  }
  
  Future<Response> getMedicines() async {
    return await _dio.get('/medicine/');
  }
  
  Future<Response> getMedicine(int id) async {
    return await _dio.get('/medicine/$id/');
  }
  
  Future<Response> createMedicine(Map<String, dynamic> data) async {
    return await _dio.post('/medicine/', data: data);
  }
  
  Future<Response> updateMedicine(int id, Map<String, dynamic> data) async {
    return await _dio.patch('/medicine/$id/', data: data);
  }
  
  Future<Response> deleteMedicine(int id) async {
    return await _dio.delete('/medicine/$id/');
  }
  
  // Schedule endpoints
  Future<Response> getSchedules({bool? isActive, int? medicineId}) async {
    final queryParams = <String, dynamic>{};
    if (isActive != null) queryParams['is_active'] = isActive.toString();
    if (medicineId != null) queryParams['medicine_id'] = medicineId;
    
    return await _dio.get('/schedules/', queryParameters: queryParams);
  }
  
  Future<Response> createSchedule(Map<String, dynamic> data) async {
    return await _dio.post('/schedules/', data: data);
  }
  
  Future<Response> updateSchedule(int id, Map<String, dynamic> data) async {
    return await _dio.patch('/schedules/$id/', data: data);
  }
  
  Future<Response> deleteSchedule(int id) async {
    return await _dio.delete('/schedules/$id/');
  }
  
  // Reminder endpoints
  Future<Response> logReminder(Map<String, dynamic> data) async {
    return await _dio.post('/reminders/log/', data: data);
  }
  
  Future<Response> getReminderHistory({
    int? scheduleId,
    String? dateFrom,
    String? dateTo,
  }) async {
    final queryParams = <String, dynamic>{};
    if (scheduleId != null) queryParams['schedule_id'] = scheduleId;
    if (dateFrom != null) queryParams['date_from'] = dateFrom;
    if (dateTo != null) queryParams['date_to'] = dateTo;
    
    return await _dio.get('/reminders/history/', queryParameters: queryParams);
  }
}

