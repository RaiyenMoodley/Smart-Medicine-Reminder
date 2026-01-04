import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_client.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isAuthenticated = false;
  bool _isLoading = false;
  Map<String, dynamic>? _user;
  String? _error;
  
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;
  
  AuthProvider() {
    _checkAuthStatus();
  }
  
  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final userJson = prefs.getString('user_data');
    
    if (token != null && userJson != null) {
      _isAuthenticated = true;
      // Parse user data if needed
      notifyListeners();
    }
  }
  
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.register({
        'email': email,
        'password': password,
        'password_confirm': password,
        'first_name': firstName,
        'last_name': lastName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
      });
      
      if (response.statusCode == 201) {
        final data = response.data;
        await _saveAuthData(
          data['tokens']['access'],
          data['tokens']['refresh'],
          data['user'],
        );
        
        _isAuthenticated = true;
        _user = data['user'];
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
  
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.login(email, password);
      
      if (response.statusCode == 200) {
        final data = response.data;
        await _saveAuthData(
          data['tokens']['access'],
          data['tokens']['refresh'],
          data['user'],
        );
        
        _isAuthenticated = true;
        _user = data['user'];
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
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user_data');
    
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }
  
  Future<bool> acceptDisclaimer() async {
    try {
      final response = await _apiClient.acceptDisclaimer();
      if (response.statusCode == 200) {
        if (_user != null) {
          _user!['disclaimer_accepted_at'] = response.data['disclaimer_accepted_at'];
        }
        notifyListeners();
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }
  
  Future<void> _saveAuthData(String accessToken, String refreshToken, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
    await prefs.setString('user_data', user.toString()); // In production, use JSON encoding
  }
  
  bool get hasAcceptedDisclaimer {
    return _user?['disclaimer_accepted_at'] != null;
  }
}

