class ApiConstants {
  static const String baseUrl    = 'https://simagang.komdigi.go.id/api';
  static const String login      = '/login';
  static const String logout     = '/logout';
  static const String profile    = '/profile';
  static const String fcmToken   = '/profile/fcm-token';
  static const String checkIn    = '/attendance/check-in';
  static const String checkOut   = '/attendance/check-out';
  static const String todayAttendance = '/attendance/today';
  static const String attendanceHistory = '/attendance/history';
  static const String logbooks   = '/logbooks';
  static const String microSkills = '/micro-skills';
}

class StorageKeys {
  static const String token = 'api_token';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
}
