import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';

class AppStorage {
  static const _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) =>
      _storage.write(key: StorageKeys.token, value: token);

  static Future<String?> getToken() =>
      _storage.read(key: StorageKeys.token);

  static Future<void> clearAll() => _storage.deleteAll();

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
