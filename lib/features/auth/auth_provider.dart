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
    final isLoggedIn = await AppStorage.isLoggedIn();
    if (isLoggedIn) {
      // In a real scenario, fetch profile to verify token
      _user = {'id': 'stub', 'name': 'Stub User'};
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // DUMMY LOGIN: Agar UI bisa dites tanpa backend
      if (email == 'test@gmail.com' && password == '12345') {
        await Future.delayed(const Duration(seconds: 1)); // Simulasi loading
        _user = {
          'id': 'dummy_id',
          'name': 'Peserta Magang (Testing)',
          'email': email,
          'role': 'intern',
        };
        await AppStorage.saveToken('dummy-token-12345');
      } else {
        // Asli (Call API)
        _user = await _authService.login(email, password);
      }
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
}
