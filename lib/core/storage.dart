import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class AppStorage {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<void> saveToken(String token) async {
    final prefs = await _getPrefs();
    await prefs.setString(StorageKeys.token, token);
  }

  static Future<String?> getToken() async {
    final prefs = await _getPrefs();
    final token = prefs.getString(StorageKeys.token);
    if (token == null || token.isEmpty) return null;
    return token;
  }

  static Future<void> saveUser(String userJson) async {
    final prefs = await _getPrefs();
    await prefs.setString('user_data', userJson);
  }

  static Future<String?> getUser() async {
    final prefs = await _getPrefs();
    final user = prefs.getString('user_data');
    if (user == null || user.isEmpty) return null;
    return user;
  }

  static Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.remove(StorageKeys.token);
    await prefs.remove('user_data');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
