import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';

class AttendanceService {
  final Dio _dio = ApiClient.instance;
  final ImagePicker _picker = ImagePicker();

  Future<Map<String, dynamic>> getTodayAttendance() async {
    final response = await _dio.get(ApiConstants.todayAttendance);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> checkIn({required String status}) async {
    final photo = await _picker.pickImage(
      source:       ImageSource.camera,
      imageQuality: 70,
      maxWidth:     1280,
    );
    if (photo == null) throw Exception('Foto dibatalkan');

    final formData = FormData.fromMap({
      'status': status,
      'photo': await MultipartFile.fromFile(photo.path, filename: 'checkin.jpg'),
    });

    final response = await _dio.post(ApiConstants.checkIn, data: formData);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> checkOut() async {
    final photo = await _picker.pickImage(
      source:       ImageSource.camera,
      imageQuality: 70,
      maxWidth:     1280,
    );
    if (photo == null) throw Exception('Foto dibatalkan');

    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(photo.path, filename: 'checkout.jpg'),
    });

    final response = await _dio.post(ApiConstants.checkOut, data: formData);
    return response.data as Map<String, dynamic>;
  }

  Future<dynamic> getHistory({int page = 1}) async {
    final response = await _dio.get(
      ApiConstants.attendanceHistory,
      queryParameters: {'page': page},
    );
    return response.data;
  }
}
