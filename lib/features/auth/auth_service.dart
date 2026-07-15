import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/storage.dart';
import '../../core/constants.dart';

class AuthService {
  final Dio _dio = ApiClient.instance;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(ApiConstants.login, data: {
      'email':    email,
      'password': password,
    });

    final token = response.data['token'] as String;
    await AppStorage.saveToken(token);

    final user = response.data['user'] as Map<String, dynamic>? ?? response.data['data'] as Map<String, dynamic>? ?? response.data;
    return user as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get(ApiConstants.profile);
    final user = response.data['user'] as Map<String, dynamic>? ?? response.data['data'] as Map<String, dynamic>? ?? response.data;
    return user as Map<String, dynamic>;
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } finally {
      await AppStorage.clearAll();
    }
  }
}
