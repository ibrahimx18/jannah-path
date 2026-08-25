package com.example.quran_widget_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.widget.RemoteViews
import java.util.Calendar
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.Date
import kotlin.concurrent.thread

class QuranWidgetProvider : AppWidgetProvider() {
    
    companion object {
        private const val PREFIX = "flutter."
        private const val UPDATE_ACTION = "com.example.quran_widget_app.WIDGET_UPDATE"
        private const val ALARM_INTERVAL_MS = 15 * 60 * 1000L // 15 minutes
        private const val MIDNIGHT_REFRESH_ACTION = "com.example.quran_widget_app.MIDNIGHT_REFRESH"
        private const val PRAYER_ALARM_ACTION = "com.example.quran_widget_app.PRAYER_ALARM"
        
        private val arabicNames = mapOf(
            "Fajr" to "الفجر",
            "Sunrise" to "الشروق",
            "Dhuhr" to "الظهر",
            "Asr" to "العصر",
            "Maghrib" to "المغرب",
            "Isha" to "العشاء"
        )
        
        private val prayerOrder = listOf("Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha")
    }
    
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
        scheduleNextUpdate(context)
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val action = intent.action
        if (action == UPDATE_ACTION ||
            action == MIDNIGHT_REFRESH_ACTION ||
            action == PRAYER_ALARM_ACTION ||
            action == Intent.ACTION_DATE_CHANGED ||
            action == Intent.ACTION_TIME_TICK ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_BOOT_COMPLETED) {

            // If it's a midnight/date change or boot, update the prayer_date
            // and fetch fresh prayer times from the API in the background
            if (action == MIDNIGHT_REFRESH_ACTION ||
                action == Intent.ACTION_DATE_CHANGED ||
                action == Intent.ACTION_BOOT_COMPLETED) {
                try {
                    val edit = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).edit()
                    edit.putString("${PREFIX}prayer_date", SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date()))
                    edit.apply()
                } catch (e: Exception) {}
                
                // Fetch fresh prayer times from the API in a background thread
                // so the widget has today's correct times without needing the app open
                fetchFreshPrayerTimes(context)
            }

            val appWidgetManager = AppWidgetManager.getInstance(context)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(
                ComponentName(context, QuranWidgetProvider::class.java)
            )
            for (appWidgetId in appWidgetIds) {
                updateWidget(context, appWidgetManager, appWidgetId)
            }
            scheduleNextUpdate(context)
        }
    }
    
    /**
     * Fetch fresh prayer times from the Aladhan API using saved coordinates.
     * Runs in a background thread. If no coordinates are saved, does nothing
     * (the widget will use yesterday's approximate times until the app is opened).
     */
    private fun fetchFreshPrayerTimes(context: Context) {
        thread {
            try {
                val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val lat = prefs.getString("${PREFIX}saved_lat", null)?.toDoubleOrNull()
                val lng = prefs.getString("${PREFIX}saved_lng", null)?.toDoubleOrNull()
                
                // Use saved coordinates, or fall back to Abuja
                val useLat = lat ?: 9.0765
                val useLng = lng ?: 7.3986
                
                val url = java.net.URL("https://api.aladhan.com/v1/timings?latitude=$useLat&longitude=$useLng&method=3&school=0")
                val conn = url.openConnection() as java.net.HttpURLConnection
                conn.connectTimeout = 10000
                conn.readTimeout = 10000
                conn.requestMethod = "GET"
                
                if (conn.responseCode == 200) {
                    val reader = java.io.BufferedReader(java.io.InputStreamReader(conn.inputStream))
                    val sb = StringBuilder()
                    var line: String? = reader.readLine()
                    while (line != null) {
                        sb.append(line)
                        line = reader.readLine()
                    }
                    reader.close()
                    
                    val json = org.json.JSONObject(sb.toString())
                    val timings = json.getJSONObject("data").getJSONObject("timings")
                    
                    val edit = prefs.edit()
                    edit.putString("${PREFIX}prayer_fajr", formatApiTime(timings.getString("Fajr")))
                    edit.putString("${PREFIX}prayer_sunrise", formatApiTime(timings.getString("Sunrise")))
                    edit.putString("${PREFIX}prayer_dhuhr", formatApiTime(timings.getString("Dhuhr")))
                    edit.putString("${PREFIX}prayer_asr", formatApiTime(timings.getString("Asr")))
                    edit.putString("${PREFIX}prayer_maghrib", formatApiTime(timings.getString("Maghrib")))
                    edit.putString("${PREFIX}prayer_isha", formatApiTime(timings.getString("Isha")))
                    edit.putString("${PREFIX}prayer_date", SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date()))
                    edit.apply()
                    
                    // Now refresh the widget with the new times
                    val appWidgetManager = AppWidgetManager.getInstance(context)
                    val appWidgetIds = appWidgetManager.getAppWidgetIds(
                        ComponentName(context, QuranWidgetProvider::class.java)
                    )
                    for (appWidgetId in appWidgetIds) {
                        updateWidget(context, appWidgetManager, appWidgetId)
                    }
                }
                conn.disconnect()
            } catch (e: Exception) {
                // Network might not be available; widget will use saved approximate times
            }
        }
    }
    
    /**
     * Format API time "05:30 (WAT)" to "5:30 AM"
     */
    private fun formatApiTime(timeStr: String): String {
        try {
            val cleaned = timeStr.split(" ").first()
            val parts = cleaned.split(":")
            if (parts.size < 2) return "--:--"
            var hour = parts[0].toIntOrNull() ?: 0
            val minute = parts[1].toIntOrNull() ?: 0
            val ampm = if (hour >= 12) "PM" else "AM"
            if (hour > 12) hour -= 12
            if (hour == 0) hour = 12
            return "$hour:${minute.toString().padStart(2, '0')} $ampm"
        } catch (e: Exception) {
            return timeStr
        }
    }
    
    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.quran_widget_layout)
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            
            // ── Background color ──
            try {
                val colorStr = prefs.getString("${PREFIX}widget_color", null)
                if (colorStr != null) {
                    try {
                        val bgColor = colorStr.toLong(16).toInt()
                        views.setInt(R.id.widget_root, "setBackgroundColor", bgColor)
                    } catch (e: Exception) {
                        views.setInt(R.id.widget_root, "setBackgroundColor", 0xFF1B5E20.toInt())
                    }
                } else {
                    try {
                        val bgColorLong = prefs.getLong("${PREFIX}widget_color", -1L)
                        if (bgColorLong != -1L) {
                            views.setInt(R.id.widget_root, "setBackgroundColor", bgColorLong.toInt())
                        }
                    } catch (e: Exception) {}
                }
            } catch (e: Exception) {}
            
            // ── Text size ──
            // Reads the text size from SharedPreferences (set by Flutter app).
            // shared_preferences_android stores ALL values as strings, so we read
            // via getString() and parse to int — matching how widget_color works.
            // Multiplier: 0 = Small, 1 = Medium (default), 2 = Large, 3 = Extra Large
            try {
                val textSizeStr = prefs.getString("${PREFIX}widget_text_size", "1")
                val textSizePref = textSizeStr?.toIntOrNull() ?: 1
                // Base sizes (medium) for each text element
                val sizes = when (textSizePref) {
                    0 -> floatArrayOf(9f, 5f, 5f, 5f, 4f, 6f, 5f, 5f, 6f, 5f)  // Small
                    2 -> floatArrayOf(16f, 10f, 10f, 10f, 8f, 13f, 10f, 10f, 12f, 11f)  // Large
                    3 -> floatArrayOf(24f, 14f, 14f, 14f, 12f, 18f, 14f, 14f, 16f, 15f)  // Extra Large
                    else -> floatArrayOf(12f, 7f, 7f, 7f, 5f, 9f, 7f, 7f, 8f, 7f)  // Medium (default)
                }
                views.setTextViewTextSize(R.id.widget_title, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[0])
                views.setTextViewTextSize(R.id.next_prayer_arabic, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[1])
                views.setTextViewTextSize(R.id.next_prayer, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[2])
                views.setTextViewTextSize(R.id.next_prayer_time, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[3])
                views.setTextViewTextSize(R.id.time_remaining, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[4])
                views.setTextViewTextSize(R.id.verse_arabic, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[5])
                views.setTextViewTextSize(R.id.verse_translation, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[6])
                views.setTextViewTextSize(R.id.verse_surah, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[7])
                views.setTextViewTextSize(R.id.hadith_text, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[8])
                views.setTextViewTextSize(R.id.dua_translation, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[9])
                views.setTextViewTextSize(R.id.hadith_source, android.util.TypedValue.COMPLEX_UNIT_DIP, sizes[7] - 1f)
            } catch (e: Exception) {}
            
            // ── Verse + Hadith ──
            try {
                val arabic = prefs.getString("${PREFIX}verse_arabic", null)
                if (arabic != null) views.setTextViewText(R.id.verse_arabic, arabic)
                
                val translation = prefs.getString("${PREFIX}verse_translation", null)
                if (translation != null && translation.isNotEmpty()) {
                    views.setTextViewText(R.id.verse_translation, translation)
                }
                
                val s = prefs.getString("${PREFIX}verse_surah", null)
                val n = prefs.getString("${PREFIX}verse_number", null)
                if (s != null && n != null) views.setTextViewText(R.id.verse_surah, "$s $n")
                
                val ht = prefs.getString("${PREFIX}hadith_text", null)
                if (ht != null) views.setTextViewText(R.id.hadith_text, ht)
                
                // Dua translation (new field)
                val duaTr = prefs.getString("${PREFIX}dua_translation", null)
                if (duaTr != null && duaTr.isNotEmpty()) {
                    views.setTextViewText(R.id.dua_translation, duaTr)
                }
                
                val hs = prefs.getString("${PREFIX}hadith_source", null)
                if (hs != null) views.setTextViewText(R.id.hadith_source, hs)
            } catch (e: Exception) {}
            
            // ── PRAYER TIME: Calculate next prayer natively ──
            try {
                val prayerInfo = calculateNextPrayer(prefs)
                
                if (prayerInfo != null) {
                    val name = prayerInfo["name"] as String
                    val time = prayerInfo["time"] as String
                    val arabicName = arabicNames[name] ?: name
                    val timeRemaining = prayerInfo["timeRemaining"] as String
                    
                    views.setTextViewText(R.id.next_prayer, name)
                    views.setTextViewText(R.id.next_prayer_arabic, arabicName)
                    views.setTextViewText(R.id.next_prayer_time, time)
                    views.setTextViewText(R.id.time_remaining, timeRemaining)
                } else {
                    // Fallback to saved values from Flutter
                    val np = prefs.getString("${PREFIX}next_prayer", null)
                    val npt = prefs.getString("${PREFIX}next_prayer_time", null)
                    val npa = prefs.getString("${PREFIX}next_prayer_arabic", null)
                    val tr = prefs.getString("${PREFIX}time_remaining", null)
                    
                    if (np != null) {
                        val prayerName = np.substringBefore(" - ").ifEmpty { np }
                        views.setTextViewText(R.id.next_prayer, prayerName)
                    }
                    if (npa != null && npa.isNotEmpty()) views.setTextViewText(R.id.next_prayer_arabic, npa)
                    if (npt != null && npt.isNotEmpty()) views.setTextViewText(R.id.next_prayer_time, npt)
                    if (tr != null && tr.isNotEmpty()) views.setTextViewText(R.id.time_remaining, tr)
                }
            } catch (e: Exception) {
                val np = prefs.getString("${PREFIX}next_prayer", null)
                if (np != null) {
                    val prayerName = np.substringBefore(" - ").ifEmpty { np }
                    views.setTextViewText(R.id.next_prayer, prayerName)
                }
            }
            
            // Click opens app
            val intent = Intent(context, MainActivity::class.java)
            val pi = PendingIntent.getActivity(context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_root, pi)
            
            appWidgetManager.updateAppWidget(appWidgetId, views)
        } catch (e: Exception) {}
    }
    
    /**
     * Schedule next self-update via AlarmManager so prayer time stays fresh
     * even when the Flutter app is closed. Fires every 15 minutes.
     * Also schedules a midnight refresh to reset the prayer date daily.
     *
     * Uses setAndAllowWhileIdle / setExactAndAllowWhileIdle on Android 6+
     * so alarms fire even in Doze mode — this is the key fix for the
     * "prayer time doesn't update unless app is open" issue.
     */
    private fun scheduleNextUpdate(context: Context) {
        try {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            
            // ── Regular 15-minute update alarm ──
            // Use setAndAllowWhileIdle on Android 6+ so it fires even in Doze
            val updateIntent = Intent(context, QuranWidgetProvider::class.java).apply {
                action = UPDATE_ACTION
            }
            val updatePi = PendingIntent.getBroadcast(
                context, 0, updateIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            alarmManager.cancel(updatePi)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.ELAPSED_REALTIME,
                    SystemClock.elapsedRealtime() + ALARM_INTERVAL_MS,
                    updatePi
                )
            } else {
                alarmManager.set(
                    AlarmManager.ELAPSED_REALTIME,
                    SystemClock.elapsedRealtime() + ALARM_INTERVAL_MS,
                    updatePi
                )
            }
            
            // ── Midnight refresh alarm ──
            // Calculates milliseconds until next midnight (00:05), then fires
            // to fetch fresh prayer times and update the widget for the new day.
            // Uses setExactAndAllowWhileIdle on Android 6+ for reliability in Doze.
            val cal = Calendar.getInstance()
            cal.set(Calendar.HOUR_OF_DAY, 0)
            cal.set(Calendar.MINUTE, 5)
            cal.set(Calendar.SECOND, 0)
            cal.set(Calendar.MILLISECOND, 0)
            cal.add(Calendar.DAY_OF_YEAR, 1) // Tomorrow at 00:05
            
            val midnightIntent = Intent(context, QuranWidgetProvider::class.java).apply {
                action = MIDNIGHT_REFRESH_ACTION
            }
            val midnightPi = PendingIntent.getBroadcast(
                context, 1, midnightIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            alarmManager.cancel(midnightPi)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    cal.timeInMillis,
                    midnightPi
                )
            } else {
                alarmManager.set(
                    AlarmManager.RTC_WAKEUP,
                    cal.timeInMillis,
                    midnightPi
                )
            }
            
            // ── Per-prayer alarm ──
            // Schedule an alarm at the next prayer time so the widget
            // updates right when a prayer time passes (more accurate than
            // waiting up to 15 minutes for the periodic update).
            scheduleNextPrayerAlarm(context, alarmManager)
        } catch (e: Exception) {}
    }
    
    /**
     * Schedule an alarm at the next prayer time so the widget refreshes
     * right when the current prayer ends. This ensures the widget shows
     * the NEXT prayer immediately, not up to 15 minutes later.
     */
    private fun scheduleNextPrayerAlarm(context: Context, alarmManager: AlarmManager) {
        try {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val prayerInfo = calculateNextPrayer(prefs) ?: return
            
            val prayerName = prayerInfo["name"] ?: return
            val timeStr = prayerInfo["time"] ?: return
            
            val prayerCal = parseTime(timeStr, Calendar.getInstance()) ?: return
            
            val prayerIntent = Intent(context, QuranWidgetProvider::class.java).apply {
                action = PRAYER_ALARM_ACTION
            }
            val prayerPi = PendingIntent.getBroadcast(
                context, 2, prayerIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            alarmManager.cancel(prayerPi)
            
            // Add 1 minute after the prayer time to ensure we're past it
            prayerCal.add(Calendar.MINUTE, 1)
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    prayerCal.timeInMillis,
                    prayerPi
                )
            } else {
                alarmManager.set(
                    AlarmManager.RTC_WAKEUP,
                    prayerCal.timeInMillis,
                    prayerPi
                )
            }
        } catch (e: Exception) {}
    }
    
    /**
     * Calculate the next prayer natively from saved prayer times.
     * This is the core fix — the widget figures out which prayer is next
     * based on current time, without needing the Flutter app to be open.
     */
    private fun calculateNextPrayer(prefs: android.content.SharedPreferences): Map<String, String>? {
        try {
            val prayerTimes = mutableMapOf<String, String>()
            prayerTimes["Fajr"] = prefs.getString("${PREFIX}prayer_fajr", "") ?: ""
            prayerTimes["Sunrise"] = prefs.getString("${PREFIX}prayer_sunrise", "") ?: ""
            prayerTimes["Dhuhr"] = prefs.getString("${PREFIX}prayer_dhuhr", "") ?: ""
            prayerTimes["Asr"] = prefs.getString("${PREFIX}prayer_asr", "") ?: ""
            prayerTimes["Maghrib"] = prefs.getString("${PREFIX}prayer_maghrib", "") ?: ""
            prayerTimes["Isha"] = prefs.getString("${PREFIX}prayer_isha", "") ?: ""
            
            if (prayerTimes["Fajr"].isNullOrEmpty() || prayerTimes["Isha"].isNullOrEmpty()) {
                return null
            }
            
            val now = Calendar.getInstance()
            val todayDate = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
            val savedDate = prefs.getString("${PREFIX}prayer_date", "") ?: ""
            
            // If saved times are from a previous day, we still use them as
            // approximate times for today. Prayer times shift only a few
            // minutes day-to-day, so yesterday's times are close enough
            // until the app is opened and fetches fresh ones from the API.
            // Previously this returned null, which caused the widget to
            // stop showing prayer times until the user manually opened the app.
            val isStaleDate = savedDate != todayDate
            
            // Find the next upcoming prayer
            for (prayerName in prayerOrder) {
                val timeStr = prayerTimes[prayerName]
                if (timeStr.isNullOrEmpty()) continue
                
                val prayerCal = parseTime(timeStr, now)
                if (prayerCal != null && prayerCal.after(now)) {
                    val diff = prayerCal.timeInMillis - now.timeInMillis
                    val totalMinutes = (diff / (1000 * 60)).toInt()
                    
                    return mapOf(
                        "name" to prayerName,
                        "time" to timeStr,
                        "timeRemaining" to formatTimeRemaining(totalMinutes)
                    )
                }
            }
            
            // All prayers passed — next is Fajr tomorrow
            val fajrTime = prayerTimes["Fajr"] ?: "5:30 AM"
            val fajrCal = parseTime(fajrTime, now)
            if (fajrCal != null) {
                fajrCal.add(Calendar.DAY_OF_YEAR, 1)
                val diff = fajrCal.timeInMillis - now.timeInMillis
                val totalMinutes = (diff / (1000 * 60)).toInt()
                
                return mapOf(
                    "name" to "Fajr",
                    "time" to fajrTime,
                    "timeRemaining" to formatTimeRemaining(totalMinutes)
                )
            }
            
            return null
        } catch (e: Exception) {
            return null
        }
    }
    
    private fun parseTime(timeStr: String, now: Calendar): Calendar? {
        try {
            val cleaned = timeStr.trim()
            val parts = cleaned.split(" ")
            if (parts.size < 2) return null
            
            val timePart = parts[0]
            val ampm = parts[1].uppercase()
            
            val hms = timePart.split(":")
            if (hms.size < 2) return null
            
            var hour = hms[0].toIntOrNull() ?: return null
            val minute = hms[1].toIntOrNull() ?: return null
            
            if (ampm == "PM" && hour != 12) hour += 12
            if (ampm == "AM" && hour == 12) hour = 0
            
            val cal = now.clone() as Calendar
            cal.set(Calendar.HOUR_OF_DAY, hour)
            cal.set(Calendar.MINUTE, minute)
            cal.set(Calendar.SECOND, 0)
            cal.set(Calendar.MILLISECOND, 0)
            
            return cal
        } catch (e: Exception) {
            return null
        }
    }
    
    private fun formatTimeRemaining(totalMinutes: Int): String {
        if (totalMinutes <= 0) return "Soon"
        if (totalMinutes < 60) return "in $totalMinutes min"
        val hours = totalMinutes / 60
        val mins = totalMinutes % 60
        return if (mins == 0) "in ${hours}h" else "in ${hours}h ${mins}m"
    }
}
