import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'api_client.dart';
import 'constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static const int _attendanceReminderId = 1001;
  static const String _defaultIcon = '@mipmap/ic_launcher';
  static Timer? _reminderTimer;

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

    // Buat notification channel secara eksplisit
    final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'simagang_reminder_v3',
          'Peringatan Absensi',
          description: 'Peringatan penting untuk absensi',
          importance: Importance.max,
        ),
      );
    }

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

  /// Tampilkan notifikasi pengingat check-in dengan hitungan mundur
  static Future<void> _showCheckInNotification() async {
    final now = tz.TZDateTime.now(tz.local);
    // Batas waktu: 11:59 hari ini (WITA)
    final deadline = tz.TZDateTime(tz.local, now.year, now.month, now.day, 11, 59);
    final int deadlineMillis = deadline.millisecondsSinceEpoch;

    // Hitung sisa waktu
    final remaining = deadline.difference(now);
    if (remaining.isNegative) {
      // Sudah lewat batas, hentikan timer
      _reminderTimer?.cancel();
      _reminderTimer = null;
      await _localNotifications.cancel(_attendanceReminderId);
      return;
    }
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    final androidDetails = AndroidNotificationDetails(
      'simagang_reminder_v3',
      'Peringatan Absensi',
      channelDescription: 'Peringatan penting untuk absensi',
      importance: Importance.max,
      priority: Priority.high,
      icon: _defaultIcon,
      visibility: NotificationVisibility.public,
      enableVibration: true,
      playSound: true,
      usesChronometer: true,
      chronometerCountDown: true,
      when: deadlineMillis,
      ongoing: true,
      autoCancel: false,
      styleInformation: BigTextStyleInformation(
        '<b><font size="20">${hours}j ${minutes}m tersisa</font></b>'
        '<br/><br/>'
        '<font color="#FF5722">Segera lakukan check-in sebelum waktu habis!</font>',
        htmlFormatBigText: true,
        contentTitle: '<b>Jangan Lupa Check-In!</b>',
        htmlFormatContentTitle: true,
        summaryText: 'Batas waktu: ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')} WITA',
        htmlFormatSummaryText: false,
      ),
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _localNotifications.show(
      _attendanceReminderId,
      'Jangan Lupa Check-In!',
      'Sisa waktu: ${hours}j ${minutes}m',
      platformDetails,
    );
  }

  static Future<void> scheduleDailyCheckInReminder() async {
    final now = tz.TZDateTime.now(tz.local);
    final scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 8, 0);
    
    // Batas waktu: 11:59 hari ini (WITA)
    final deadline = tz.TZDateTime(tz.local, now.year, now.month, now.day, 11, 59);

    if (now.isAfter(deadline)) {
      // Sudah lewat batas, tidak perlu notif
      return;
    }

    if (now.isAfter(scheduledDate)) {
      // Tampilkan notifikasi langsung
      await _showCheckInNotification();

      // Mulai timer berdering ulang setiap 5 menit
      _reminderTimer?.cancel();
      _reminderTimer = Timer.periodic(
        const Duration(minutes: 5),
        (_) => _showCheckInNotification(),
      );
    }
  }

  static Future<void> cancelCheckInReminder() async {
    _reminderTimer?.cancel();
    _reminderTimer = null;
    await _localNotifications.cancel(_attendanceReminderId);
  }

  static Future<void> _showLocalNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'simagang_channel',
      'Simagang Notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: _defaultIcon,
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
