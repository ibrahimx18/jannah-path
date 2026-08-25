import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'prayer_time_service.dart';

class PrayerNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static Timer? _checkTimer;
  static bool _initialized = false;
  static String? _lastNotifiedPrayer;

  // Notification IDs for each prayer (so they don't overwrite each other)
  static const int _baseNotificationId = 100;
  static const String _channelId = 'prayer_times_channel';
  static const String _channelName = 'Prayer Times';
  static const String _channelDesc = 'Notifications for prayer times';

  /// Initialize the notification plugin and timezone data
  static Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Notification tapped — could open app
      },
    );

    // Request permission on Android 13+
    await _requestPermissions();

    _initialized = true;
  }

  static Future<void> _requestPermissions() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      // Request exact alarm permission (Android 12+)
      try {
        await android.requestExactAlarmsPermission();
      } catch (_) {}
    }
  }

  /// Schedule all 5 daily prayers as exact alarms.
  /// This works even when the app is closed — Android fires the alarm.
  static Future<void> scheduleAllPrayers() async {
    await initialize();

    final prefs = await SharedPreferences.getInstance();
    final city = prefs.getString('selected_city');

    double lat, lng;
    if (city != null) {
      if (PrayerTimeService.nigerianStates.containsKey(city)) {
        final coords = PrayerTimeService.nigerianStates[city]!;
        lat = coords['lat']!;
        lng = coords['lng']!;
      } else if (PrayerTimeService.internationalCities.containsKey(city)) {
        final coords = PrayerTimeService.internationalCities[city]!;
        lat = coords['lat']!;
        lng = coords['lng']!;
      } else {
        final savedLat = prefs.getDouble('saved_lat');
        final savedLng = prefs.getDouble('saved_lng');
        if (savedLat != null && savedLng != null) {
          lat = savedLat;
          lng = savedLng;
        } else {
          lat = 9.0765;
          lng = 7.3986;
        }
      }
    } else {
      lat = 9.0765;
      lng = 7.3986;
    }

    try {
      final response = await http.get(
        Uri.parse('https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lng&method=3&school=0'),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return;

      final data = json.decode(response.body);
      final timings = data['data']['timings'] as Map<String, dynamic>;

      final prayers = {
        'Fajr': timings['Fajr']?.toString().split(' ').first ?? '',
        'Dhuhr': timings['Dhuhr']?.toString().split(' ').first ?? '',
        'Asr': timings['Asr']?.toString().split(' ').first ?? '',
        'Maghrib': timings['Maghrib']?.toString().split(' ').first ?? '',
        'Isha': timings['Isha']?.toString().split(' ').first ?? '',
      };

      // Cancel all previously scheduled prayers
      for (int i = 0; i < 5; i++) {
        await _notifications.cancel(_baseNotificationId + i);
      }

      final now = tz.TZDateTime.now(tz.local);
      int id = 0;

      for (final entry in prayers.entries) {
        if (entry.value.isEmpty) continue;

        final parts = entry.value.split(':');
        if (parts.length < 2) continue;

        final hour = int.tryParse(parts[0]) ?? -1;
        final minute = int.tryParse(parts[1]) ?? -1;
        if (hour < 0 || minute < 0) continue;

        // Schedule for today
        var scheduledTime = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

        // If the time has already passed today, schedule for tomorrow
        if (scheduledTime.isBefore(now)) {
          scheduledTime = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour, minute);
        }

        await _schedulePrayerNotification(entry.key, scheduledTime, _baseNotificationId + id);
        id++;
      }

      // Store the next prayer info for display
      await _storeNextPrayerInfo(prayers);
    } catch (e) {
      // If API fails, fall back to timer-based checking
    }
  }

  /// Schedule a single prayer notification using exact alarm
  static Future<void> _schedulePrayerNotification(String prayerName, tz.TZDateTime scheduledTime, int notificationId) async {
    final arabicName = PrayerTimeService.arabicPrayerNames[prayerName] ?? prayerName;

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500]),
      enableVibration: true,
      playSound: true,
      category: AndroidNotificationCategory.reminder,
      styleInformation: BigTextStyleInformation(
        'It is time for $prayerName ($arabicName) prayer. May Allah accept your prayers.',
        contentTitle: '🕌 Prayer Time: $prayerName',
        summaryText: 'Quran Widget',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.zonedSchedule(
      notificationId,
      '🕌 Prayer Time: $prayerName',
      'It is time for $prayerName ($arabicName) prayer. May Allah accept your prayers.',
      scheduledTime,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      // This makes the notification fire even if the app is killed
      matchDateTimeComponents: null,
    );
  }

  /// Store next prayer info in SharedPreferences for the widget
  static Future<void> _storeNextPrayerInfo(Map<String, String> prayers) async {
    try {
      final now = DateTime.now();
      String? nextPrayer;
      String? nextTime;

      final orderedPrayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

      for (final prayer in orderedPrayers) {
        final timeStr = prayers[prayer];
        if (timeStr == null || timeStr.isEmpty) continue;

        final parts = timeStr.split(':');
        if (parts.length < 2) continue;

        final hour = int.tryParse(parts[0]) ?? -1;
        final minute = int.tryParse(parts[1]) ?? -1;
        if (hour < 0 || minute < 0) continue;

        final prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
        if (prayerTime.isAfter(now)) {
          nextPrayer = prayer;
          nextTime = timeStr;
          break;
        }
      }

      if (nextPrayer == null) {
        nextPrayer = 'Fajr';
        nextTime = prayers['Fajr'] ?? '05:30';
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('next_prayer', nextPrayer);
      await prefs.setString('next_prayer_time', nextTime ?? '05:30');
      await prefs.setString('next_prayer_arabic', PrayerTimeService.arabicPrayerNames[nextPrayer] ?? nextPrayer);
    } catch (_) {}
  }

  /// Start prayer checker — now uses scheduled alarms + fallback timer
  static Future<void> startPrayerChecker() async {
    await initialize();

    // Schedule all prayers as exact alarms (works when app is closed)
    await scheduleAllPrayers();

    // Also keep a lightweight timer as backup (checks every 2 minutes)
    // This re-schedules prayers for the next day if the app is open
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(minutes: 2), (_) async {
      // Re-schedule if it's past midnight (new day)
      final now = DateTime.now();
      final lastScheduleDate = (await SharedPreferences.getInstance()).getString('last_schedule_date');
      final today = '${now.year}-${now.month}-${now.day}';

      if (lastScheduleDate != today) {
        await scheduleAllPrayers();
        (await SharedPreferences.getInstance()).setString('last_schedule_date', today);
      }
    });
  }

  /// Stop the prayer checker
  static void stopPrayerChecker() {
    _checkTimer?.cancel();
    _checkTimer = null;
  }

  /// Cancel all scheduled prayer notifications
  static Future<void> cancelAllPrayers() async {
    for (int i = 0; i < 5; i++) {
      await _notifications.cancel(_baseNotificationId + i);
    }
  }

  /// Send a test notification (for settings/testing)
  static Future<void> sendTestNotification() async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
    );

    const notificationDetails = NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails());

    await _notifications.show(
      _baseNotificationId + 99,
      '🕌 Test Notification',
      'Prayer notifications are working! Your phone will vibrate when prayer time arrives.',
      notificationDetails,
    );
  }

  /// Check if notifications are enabled
  static Future<bool> isNotificationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('prayer_notifications_enabled') ?? true;
  }

  /// Enable/disable notifications
  static Future<void> setNotificationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications_enabled', enabled);

    if (enabled) {
      await startPrayerChecker();
    } else {
      stopPrayerChecker();
      await cancelAllPrayers();
    }
  }
}
