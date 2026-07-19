import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import 'logbook_local_db.dart';

class LogbookService {
  final Dio _dio = ApiClient.instance;

  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  // Save — auto-detect online/offline
  Future<String> saveLogbook(String date, String activity, {String? photoPath}) async {
    if (await isOnline()) {
      await _postToApi(date, activity, photoPath);
      return 'Logbook berhasil disimpan';
    } else {
      await LogbookLocalDb.insertDraft(date, activity, photoPath);
      return 'Tersimpan sebagai draft (akan sync otomatis saat online)';
    }
  }

  Future<void> _postToApi(String date, String activity, [String? photoPath]) async {
    final Map<String, dynamic> requestData = {
      'date': date, 
      'activity': activity
    };
    if (photoPath != null && photoPath.isNotEmpty) {
      requestData['photo'] = await MultipartFile.fromFile(photoPath, filename: 'logbook.jpg');
    }

    final formData = FormData.fromMap(requestData);

    await _dio.post(
      ApiConstants.logbooks,
      data: formData,
    );
  }

  // Sync all pending drafts
  Future<void> syncPendingDrafts() async {
    if (!await isOnline()) return;

    final drafts = await LogbookLocalDb.getPendingDrafts();
    for (final draft in drafts) {
      try {
        await _postToApi(draft['date'], draft['activity'], draft['photo_path']);
        await LogbookLocalDb.markSynced(draft['id'] as int);
      } catch (_) {
        // Skip failed — will retry next sync
      }
    }
  }

  // Listen connectivity changes — auto sync
  void listenAndSync() {
    Connectivity().onConnectivityChanged.listen((result) {
      if (!result.contains(ConnectivityResult.none)) syncPendingDrafts();
    });
  }

  Future<dynamic> getLogbooks() async {
    final response = await _dio.get(ApiConstants.logbooks);
    return response.data;
  }

  Future<void> updateLogbook(int id, String date, String activity, {String? photoPath}) async {
    final Map<String, dynamic> requestData = {
      '_method': 'PUT',
      'date': date,
      'activity': activity,
    };
    
    if (photoPath != null && photoPath.isNotEmpty) {
      requestData['photo'] = await MultipartFile.fromFile(photoPath, filename: 'logbook_updated.jpg');
    }

    final formData = FormData.fromMap(requestData);

    await _dio.post(
      '${ApiConstants.logbooks}/$id',
      data: formData,
    );
  }

  Future<void> deleteLogbook(int id) async {
    await _dio.delete('${ApiConstants.logbooks}/$id');
  }
}
