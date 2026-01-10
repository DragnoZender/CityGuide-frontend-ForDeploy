import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _token != null;
  String? get token => _token;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      print('🔐 Attempting registration for: $email');
      final response = await _apiService.register(name, email, password);
      
      print('📥 Registration response: ${response['success']}');
      
      if (response['success']) {
        _token = response['token'];
        await _apiService.saveToken(_token!);
        _user = User.fromJson(response['user']);
        
        print('✅ Registration successful! Token saved.');
        print('👤 User: ${_user!.name} (${_user!.email})');
        
        notifyListeners();
        return true;
      }
      
      _setError(response['message'] ?? 'Registration failed');
      print('❌ Registration failed: ${_error}');
      return false;
    } catch (e) {
      _setError(e.toString());
      print('❌ Registration error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      print('🔐 Attempting login for: $email');
      final response = await _apiService.login(email, password);
      
      print('📥 Login response: ${response['success']}');
      
      if (response['success']) {
        _token = response['token'];
        await _apiService.saveToken(_token!);
        _user = User.fromJson(response['user']);
        
        print('✅ Login successful! Token saved.');
        print('👤 User: ${_user!.name} (${_user!.email})');
        print('🔑 Token: ${_token!.substring(0, 20)}...');
        
        notifyListeners();
        return true;
      }
      
      _setError(response['message'] ?? 'Login failed');
      print('❌ Login failed: ${_error}');
      return false;
    } catch (e) {
      _setError(e.toString());
      print('❌ Login error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    print('🚪 Logging out user: ${_user?.email}');
    await _apiService.removeToken();
    _user = null;
    _token = null;
    _error = null;
    notifyListeners();
    print('✅ Logout complete');
  }

  Future<bool> checkAuthStatus() async {
    try {
      print('🔍 Checking authentication status...');
      final token = await _apiService.getToken();
      
      if (token != null && token.isNotEmpty) {
        _token = token;
        print('✅ Token found: ${token.substring(0, 20)}...');
        
        // Try to restore user session
        // In a real app, you'd validate the token with the backend
        // For now, we'll just check if token exists
        
        // You could add a /api/auth/me endpoint to validate and get user info
        // For testing, we'll assume token is valid if it exists
        
        return true;
      }
      
      print('❌ No token found');
      return false;
    } catch (e) {
      print('❌ Auth check error: $e');
      return false;
    }
  }

  Future<bool> restoreSession() async {
    try {
      print('🔄 Attempting to restore session...');
      final token = await _apiService.getToken();
      
      if (token != null && token.isNotEmpty) {
        _token = token;
        print('🔑 Token found, validating with server...');
        
        try {
          // Validate token with backend
          final response = await _apiService.validateToken();
          
          if (response['success']) {
            _user = User.fromJson(response['user']);
            print('✅ Session restored successfully');
            print('👤 User: ${_user!.name} (${_user!.email})');
            notifyListeners();
            return true;
          } else {
            print('❌ Token validation failed: ${response['message']}');
            await logout();
            return false;
          }
        } catch (e) {
          print('❌ Token validation error: $e');
          // Token is invalid or expired, clear it
          await logout();
          return false;
        }
      }
      
      print('❌ No session to restore');
      return false;
    } catch (e) {
      print('❌ Session restore error: $e');
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}