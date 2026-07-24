import 'package:home_widget/home_widget.dart';


class HomeWidgetService {
  static const String androidWidgetName = 'AttendanceWidgetProvider';

  static Future<void> updateWidget({
    required bool hasCheckedIn,
    required bool hasCheckedOut,
    bool isHoliday = false,
    String? checkInTime,
    String? checkOutTime,
  }) async {
    final now = DateTime.now();
    
    String status = "Memuat...";
    bool isDone = false;
    int targetTimeMs = 0;
    String timeDoneStr = "";

    if (hasCheckedOut) {
      status = "Sudah Checkout";
      isDone = true;
      timeDoneStr = checkOutTime ?? "--:--";
    } else if (hasCheckedIn) {
      status = "Sudah Check In";
      final checkoutStart = DateTime(now.year, now.month, now.day, 16, 0);
      final checkoutEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
      
      if (now.isBefore(checkoutStart)) {
        // Countdown ke jam 16:00
        isDone = false;
        targetTimeMs = checkoutStart.millisecondsSinceEpoch;
      } else if (now.isBefore(checkoutEnd)) {
        // Countdown ke jam 23:59 (batas checkout)
        isDone = false;
        targetTimeMs = checkoutEnd.millisecondsSinceEpoch;
      } else {
        isDone = true;
        timeDoneStr = "--:--"; // Lewat batas checkout
      }
    } else {
      status = "Belum Absen";
      final checkinStart = DateTime(now.year, now.month, now.day, 8, 0);
      final checkinEnd = DateTime(now.year, now.month, now.day, 11, 59);

      if (now.isBefore(checkinStart)) {
        // Countdown ke jam 08:00
        isDone = false;
        targetTimeMs = checkinStart.millisecondsSinceEpoch;
      } else if (now.isBefore(checkinEnd)) {
        // Countdown ke jam 11:59 (batas checkin)
        isDone = false;
        targetTimeMs = checkinEnd.millisecondsSinceEpoch;
      } else {
        // Terlambat checkin
        status = "Tidak Absen";
        isDone = true;
        timeDoneStr = "--:--";
      }
    }

    await HomeWidget.saveWidgetData<String>('attendance_status', status);
    await HomeWidget.saveWidgetData<bool>('is_done', isDone);
    await HomeWidget.saveWidgetData<bool>('is_holiday', isHoliday);
    await HomeWidget.saveWidgetData<int>('target_time_ms', targetTimeMs);
    await HomeWidget.saveWidgetData<String>('time_done', timeDoneStr);
    await HomeWidget.saveWidgetData<String>('check_in_time', checkInTime ?? '--:-- WITA');
    await HomeWidget.saveWidgetData<String>('check_out_time', checkOutTime ?? '--:-- WITA');

    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
    );
  }
}
