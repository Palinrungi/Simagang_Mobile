import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api_client.dart';
import 'constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true, badge: true, sound: true,
    );

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) await _sendTokenToServer(token);

    FirebaseMessaging.instance.onTokenRefresh
        .listen((newToken) => _sendTokenToServer(newToken));

    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsDarwin = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await _localNotifications.initialize(initializationSettings);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(
        message.notification?.title ?? '',
        message.notification?.body  ?? '',
      );
    });
  }

  static Future<void> _sendTokenToServer(String token) async {
    try {
      await ApiClient.instance.post(
        ApiConstants.fcmToken,
        data: {'fcm_token': token},
      );
    } catch (_) {}
  }

  static Future<void> _showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'simagang_channel',
      'Simagang Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails();
    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _localNotifications.show(
      0, title, body, platformDetails,
    );
  }
}
