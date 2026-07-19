import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../../core/storage.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  Map<String, dynamic>? _user;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _user != null;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final isLoggedIn = await AppStorage.isLoggedIn();
    if (isLoggedIn) {
      // Load cached user instantly
      final userJson = await AppStorage.getUser();
      if (userJson != null) {
        try {
          _user = jsonDecode(userJson);
        } catch (e) {
          _user = null;
        }
      }

      // Try fetching fresh data
      try {
        _user = await _authService.getProfile();
      } catch (e) {
        // If it's explicitly 401 Unauthorized, log out.
        // Otherwise, keep the cached _user (ignore network error).
        if (e is DioException && e.response?.statusCode == 401) {
          await AppStorage.clearAll();
          _user = null;
        }
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Step 1: Login and get token
      final loginUser = await _authService.login(email, password);

      // Step 2: Try to get full profile, but don't fail if this step errors
      try {
        _user = await _authService.getProfile();
      } catch (_) {
        // If profile fetch fails, use the basic user data from login
        _user = loginUser;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception(e.response?.data['message'] ?? 'Email atau password salah');
      }
      throw Exception(e.response?.data['message'] ?? 'Terjadi kesalahan pada server');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateProfile(data);
      // Refresh profile
      _user = await _authService.getProfile();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePhoto(FormData formData) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updatePhoto(formData);
      // Refresh profile
      _user = await _authService.getProfile();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearLocalAuth() {
    _user = null;
    notifyListeners();
  }
}
