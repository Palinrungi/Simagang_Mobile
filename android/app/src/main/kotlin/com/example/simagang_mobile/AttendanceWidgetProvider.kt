package com.example.simagang_mobile

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class AttendanceWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_layout).apply {
                val status = widgetData.getString("attendance_status", "Memuat...") ?: "Memuat..."
                val isDone = widgetData.getBoolean("is_done", false)
                val isHoliday = widgetData.getBoolean("is_holiday", false)
                val targetTimeMs = try {
                    widgetData.getLong("target_time_ms", 0L)
                } catch (e: ClassCastException) {
                    widgetData.getInt("target_time_ms", 0).toLong()
                }
                val timeDone = widgetData.getString("time_done", "")
                val checkInTime = widgetData.getString("check_in_time", "--:-- WITA") ?: "--:-- WITA"
                val checkOutTime = widgetData.getString("check_out_time", "--:-- WITA") ?: "--:-- WITA"

                // Set Current Date
                val sdf = SimpleDateFormat("EEEE, dd MMM yyyy", Locale("id", "ID"))
                setTextViewText(R.id.tv_date, sdf.format(Date()))

                if (isHoliday) {
                    setTextViewText(R.id.tv_status_pill, "HARI LIBUR")
                    setTextColor(R.id.tv_status_pill, 0xFFFFA726.toInt()) // Orange text
                    
                    setViewVisibility(R.id.ll_time_boxes, View.GONE)
                    setViewVisibility(R.id.ll_holiday_warning, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.ll_time_boxes, View.VISIBLE)
                    setViewVisibility(R.id.ll_holiday_warning, View.GONE)
                    
                    // Set Status Pill
                    setTextViewText(R.id.tv_status_pill, status.uppercase())
                    if (status.contains("Check In") || status.contains("Hadir")) {
                        setTextColor(R.id.tv_status_pill, 0xFF4CAF50.toInt()) // Green text
                    } else if (status.contains("Checkout")) {
                        setTextColor(R.id.tv_status_pill, 0xFF81C784.toInt()) // Light green
                    } else {
                        setTextColor(R.id.tv_status_pill, 0xFFE57373.toInt()) // Red text
                    }

                    // Set Check In Box
                    setTextViewText(R.id.tv_check_in_time, checkInTime)

                    // Set Check Out Box / Countdown
                    if (isDone) {
                        setViewVisibility(R.id.chronometer_countdown, View.GONE)
                        setViewVisibility(R.id.tv_check_out_time, View.VISIBLE)
                        setTextViewText(R.id.tv_check_out_time, if (timeDone.isNullOrEmpty()) checkOutTime else timeDone)
                        setTextViewText(R.id.tv_checkout_label, "Check Out")
                    } else {
                        if (targetTimeMs > System.currentTimeMillis()) {
                            setViewVisibility(R.id.chronometer_countdown, View.VISIBLE)
                            setViewVisibility(R.id.tv_check_out_time, View.GONE)
                            
                            if (status.contains("Check In")) {
                                setTextViewText(R.id.tv_checkout_label, "Sisa Waktu Pulang")
                            } else {
                                setTextViewText(R.id.tv_checkout_label, "Batas Check In")
                            }
                            
                            val base = SystemClock.elapsedRealtime() + (targetTimeMs - System.currentTimeMillis())
                            setChronometer(R.id.chronometer_countdown, base, null, true)
                        } else {
                            setViewVisibility(R.id.chronometer_countdown, View.GONE)
                            setViewVisibility(R.id.tv_check_out_time, View.VISIBLE)
                            setTextViewText(R.id.tv_check_out_time, "--:--")
                            setTextViewText(R.id.tv_checkout_label, "Waktu Habis")
                        }
                    }
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
