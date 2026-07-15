import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../models/sharing_session.dart';

class SharingSessionService {
  final Dio _dio = ApiClient.instance;

  Future<List<SharingSession>> getSharingSessions() async {
    try {
      final response = await _dio.get(ApiConstants.sharingSessions);
      final data = response.data['data'] as List;
      return data.map((json) => SharingSession.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Gagal memuat Sharing Session: $e');
    }
  }

  Future<SharingSession> getSharingSessionDetail(int id) async {
    try {
      final response = await _dio.get('${ApiConstants.sharingSessions}/$id');
      return SharingSession.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Gagal memuat detail Sharing Session: $e');
    }
  }
}
