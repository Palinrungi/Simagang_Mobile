import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import 'logbook_local_db.dart';

class LogbookService {
  final Dio _dio = ApiClient.instance;

  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // Save — auto-detect online/offline
  Future<String> saveLogbook(String date, String activity) async {
    if (await isOnline()) {
      await _postToApi(date, activity);
      return 'Logbook berhasil disimpan';
    } else {
      await LogbookLocalDb.insertDraft(date, activity);
      return 'Tersimpan sebagai draft (akan sync otomatis saat online)';
    }
  }

  Future<void> _postToApi(String date, String activity) async {
    await _dio.post(
      ApiConstants.logbooks,
      data: {'date': date, 'activity': activity},
    );
  }

  // Sync all pending drafts
  Future<void> syncPendingDrafts() async {
    if (!await isOnline()) return;

    final drafts = await LogbookLocalDb.getPendingDrafts();
    for (final draft in drafts) {
      try {
        await _postToApi(draft['date'], draft['activity']);
        await LogbookLocalDb.markSynced(draft['id'] as int);
      } catch (_) {
        // Skip failed — will retry next sync
      }
    }
  }

  // Listen connectivity changes — auto sync
  void listenAndSync() {
    Connectivity().onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) syncPendingDrafts();
    });
  }

  Future<dynamic> getLogbooks() async {
    final response = await _dio.get(ApiConstants.logbooks);
    return response.data;
  }
}
