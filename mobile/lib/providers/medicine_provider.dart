import 'package:flutter/foundation.dart';
import 'dart:io';
import '../utils/api_client.dart';
import '../models/medicine.dart';

class MedicineProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  List<Medicine> _medicines = [];
  bool _isLoading = false;
  String? _error;
  
  List<Medicine> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<void> loadMedicines() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.getMedicines();
      if (response.statusCode == 200) {
        final data = response.data;
        _medicines = (data['results'] as List)
            .map((json) => Medicine.fromJson(json))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<Map<String, dynamic>?> identifyMedicine(File imageFile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.identifyMedicine(imageFile.path);
      if (response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return response.data;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
    
    _isLoading = false;
    notifyListeners();
    return null;
  }
  
  Future<Medicine?> confirmMedicine({
    required int identificationId,
    required bool confirmed,
    Map<String, dynamic>? corrections,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.confirmMedicine({
        'identification_id': identificationId,
        'confirmed': confirmed,
        if (corrections != null) 'corrections': corrections,
      });
      
      if (response.statusCode == 201) {
        final medicine = Medicine.fromJson(response.data['medicine']);
        _medicines.add(medicine);
        _isLoading = false;
        notifyListeners();
        return medicine;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
    
    _isLoading = false;
    notifyListeners();
    return null;
  }
  
  Future<bool> createMedicine(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.createMedicine(data);
      if (response.statusCode == 201) {
        final medicine = Medicine.fromJson(response.data);
        _medicines.add(medicine);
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
  
  Future<bool> deleteMedicine(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.deleteMedicine(id);
      if (response.statusCode == 204) {
        _medicines.removeWhere((m) => m.id == id);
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
}

