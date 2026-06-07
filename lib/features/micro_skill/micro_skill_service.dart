import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';

class MicroSkillService {
  final Dio _dio = ApiClient.instance;

  Future<dynamic> getSubmissions() async {
    final response = await _dio.get(ApiConstants.microSkills);
    return response.data;
  }

  Future<Map<String, dynamic>> submitSkill({
    required String title,
    required String description,
    required PlatformFile evidence,
  }) async {
    final formData = FormData.fromMap({
      'title': title,
      'description': description,
      'evidence': await MultipartFile.fromFile(
        evidence.path!,
        filename: evidence.name,
      ),
    });

    final response = await _dio.post(ApiConstants.microSkills, data: formData);
    return response.data as Map<String, dynamic>;
  }

  // Pick file from device
  static Future<PlatformFile?> pickEvidenceFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: false,
      withReadStream: false,
    );
    return result?.files.first;
  }
}
