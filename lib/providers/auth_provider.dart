import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  bool _isLoading = false;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  // Check if user is already logged in on app start
  Future<void> checkLoginStatus() async {
    final token = await _authService.getToken();
    if (token != null) {
      _token = token;
      _user = await _authService.getProfile();
    }
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    _isLoading = false;
    
    if (result['success']) {
      _user = User.fromJson(result['data']);
      _token = _user?.token;
      notifyListeners();
      return null; // No error
    } else {
      notifyListeners();
      return result['message']; // Return error message
    }
  }

  Future<String?> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(name, email, password);
    _isLoading = false;
    notifyListeners();

    if (result['success']) {
      // Auto login after register? Or just return success
      return null;
    } else {
      return result['message'];
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _token = null;
    notifyListeners();
  }
}