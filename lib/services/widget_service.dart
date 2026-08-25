import 'dart:async';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'prayer_time_service.dart';
import 'dua_service.dart';

/// Saves widget data to SharedPreferences and tells the native
/// QuranWidgetProvider to refresh via MethodChannel.
class WidgetService {
  static const _channel = MethodChannel('com.example.quran_widget_app/widget');
  
  final QuranData _quranData = QuranData();
  final DuaService _duaService = DuaService();
  
  Timer? _updateTimer;
  
  // Widget color presets
  static const Map<String, int> widgetColors = {
    'Green (Default)': 0xFF1B5E20,
    'Navy Blue': 0xFF0D47A1,
    'Royal Blue': 0xFF1565C0,
    'Purple': 0xFF4A148C,
    'Black': 0xFF212121,
    'Dark Brown': 0xFF3E2723,
    'Teal': 0xFF00695C,
    'Indigo': 0xFF1A237E,
    'Maroon': 0xFF4A0000,
    'Slate Grey': 0xFF37474F,
  };
  
  Future<void> initialize() async {
    try {
      await updateWidget();
    } catch (e) {
      await _saveFallbackData();
    }
    startPeriodicUpdates();
  }
  
  Future<void> updateWidget() async {
    try {
      final verse = await _quranData.getRandomVerse();
      final dua = await _duaService.getRandomDua();
      final nextPrayer = await _getNextPrayerTime();
      
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString('verse_arabic', verse['arabic'] ?? '');
      await prefs.setString('verse_translation', verse['translation'] ?? '');
      await prefs.setString('verse_surah', verse['surah'] ?? '');
      await prefs.setString('verse_number', '${verse['surahNumber']}:${verse['ayahNumber']}');
      // Save dua instead of hadith
      await prefs.setString('hadith_text', dua['arabic'] ?? '');
      await prefs.setString('hadith_source', dua['source'] ?? '');
      await prefs.setString('dua_translation', dua['translation'] ?? '');
      await prefs.setString('next_prayer', '${nextPrayer['name']} - ${nextPrayer['time']}');
      await prefs.setString('next_prayer_arabic', nextPrayer['arabicName'] ?? '');
      await prefs.setString('next_prayer_time', nextPrayer['time']);
      await prefs.setString('time_remaining', _formatTimeRemaining(nextPrayer));
      
      // Save all 6 prayer times + date so the native widget can recalculate
      // the next prayer even when the app is closed
      await prefs.setString('prayer_fajr', nextPrayer['allTimes']?['Fajr'] ?? '');
      await prefs.setString('prayer_sunrise', nextPrayer['allTimes']?['Sunrise'] ?? '');
      await prefs.setString('prayer_dhuhr', nextPrayer['allTimes']?['Dhuhr'] ?? '');
      await prefs.setString('prayer_asr', nextPrayer['allTimes']?['Asr'] ?? '');
      await prefs.setString('prayer_maghrib', nextPrayer['allTimes']?['Maghrib'] ?? '');
      await prefs.setString('prayer_isha', nextPrayer['allTimes']?['Isha'] ?? '');
      await prefs.setString('prayer_date', DateTime.now().toIso8601String().substring(0, 10));
      
      // Tell Android to refresh the widget
      try {
        await _channel.invokeMethod('updateWidget');
      } catch (e) {
        // MethodChannel might not be ready, that's ok
      }
    } catch (e) {
      await _saveFallbackData();
    }
  }
  
  /// Save widget color preference (stored as hex string to avoid Int/Long mismatch)
  static Future<void> setWidgetColor(int colorValue) async {
    final prefs = await SharedPreferences.getInstance();
    final hex = colorValue.toRadixString(16).padLeft(8, '0');
    await prefs.setString('widget_color', hex);
  }
  
  /// Get current widget color
  static Future<int> getWidgetColor() async {
    final prefs = await SharedPreferences.getInstance();
    final hex = prefs.getString('widget_color');
    if (hex != null) {
      try {
        return int.parse(hex, radix: 16);
      } catch (_) {}
    }
    return prefs.getInt('widget_color') ?? 0xFF1B5E20;
  }

  /// Text size options for the widget
  static const Map<String, int> widgetTextSizes = {
    'Small': 0,
    'Medium (Default)': 1,
    'Large': 2,
    'Extra Large': 3,
  };

  /// Set widget text size (0=Small, 1=Medium, 2=Large, 3=Extra Large)
  /// Stored as string — shared_preferences_android stores all values as strings,
  /// and the native Kotlin widget reads them via getString() to match.
  static Future<void> setWidgetTextSize(int size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_text_size', size.toString());
  }

  /// Get current widget text size
  static Future<int> getWidgetTextSize() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('widget_text_size');
    if (str != null) {
      return int.tryParse(str) ?? 1;
    }
    return 1;
  }
  
  /// Lightweight refresh — just tells Android to re-read SharedPreferences
  /// without fetching new verse/hadith/prayer data
  static Future<void> refreshWidget() async {
    try {
      await _channel.invokeMethod('updateWidget');
    } catch (_) {}
  }
  
  Future<Map<String, dynamic>> _getNextPrayerTime() async {
    try {
      final prayerService = PrayerTimeService();
      
      // Try saved city first
      final savedCity = await prayerService.getSavedCity();
      final savedCoords = await prayerService.getSavedCoordinates();
      
      Map<String, dynamic> prayerTimes;
      
      if (savedCoords != null) {
        prayerTimes = await prayerService.getPrayerTimes(savedCoords['lat']!, savedCoords['lng']!);
      } else if (savedCity != null && PrayerTimeService.nigerianStates.containsKey(savedCity)) {
        prayerTimes = await prayerService.getPrayerTimesForState(savedCity);
      } else if (savedCity != null && PrayerTimeService.internationalCities.containsKey(savedCity)) {
        final coords = PrayerTimeService.internationalCities[savedCity]!;
        prayerTimes = await prayerService.getPrayerTimesForCustomCity(savedCity, coords['lat']!, coords['lng']!);
      } else {
        // Default to Abuja if nothing saved
        prayerTimes = await prayerService.getPrayerTimes(9.0765, 7.3986);
      }
      
      final next = prayerService.getNextPrayer(prayerTimes);
      next['allTimes'] = prayerTimes;
      return next;
    } catch (e) {
      return {'name': 'Fajr', 'time': '5:30 AM', 'totalMinutes': 0};
    }
  }
  
  String _formatTimeRemaining(Map<String, dynamic> nextPrayer) {
    final minutes = nextPrayer['totalMinutes'] as int? ?? 0;
    if (minutes <= 0) return 'Soon';
    if (minutes < 60) return 'in $minutes min';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return 'in ${hours}h ${mins}m';
  }
  
  Future<void> _saveFallbackData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('verse_arabic', 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ');
      await prefs.setString('verse_translation', 'In the name of Allah, the Most Gracious, the Most Merciful');
      await prefs.setString('verse_surah', 'Al-Fatiha');
      await prefs.setString('verse_number', '1:1');
      await prefs.setString('hadith_text', 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ');
      await prefs.setString('hadith_source', 'Quran 2:201');
      await prefs.setString('dua_translation', 'Our Lord, give us good in this world and good in the Hereafter, and protect us from the Fire.');
      await prefs.setString('next_prayer', 'Fajr - 5:30 AM');
      await prefs.setString('next_prayer_arabic', 'الفجر');
      await prefs.setString('next_prayer_time', '5:30 AM');
      await prefs.setString('time_remaining', '');
      
      try {
        await _channel.invokeMethod('updateWidget');
      } catch (_) {}
    } catch (_) {}
  }
  
  void startPeriodicUpdates({Duration interval = const Duration(minutes: 30)}) {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(interval, (_) => updateWidget());
  }
  
  void stopPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }
}

class QuranData {
  final _verses = <Map<String, dynamic>>[
    {'arabic': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'translation': 'In the name of Allah, the Most Gracious, the Most Merciful', 'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 1},
    {'arabic': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'translation': 'All praise is due to Allah, Lord of the worlds', 'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 2},
    {'arabic': 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ', 'translation': 'Indeed, Allah is with the patient', 'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 153},
    {'arabic': 'وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ', 'translation': 'And whoever relies upon Allah, then He is sufficient for him', 'surah': 'At-Talaq', 'surahNumber': 65, 'ayahNumber': 3},
    {'arabic': 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا', 'translation': 'Indeed, with hardship comes ease', 'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 5},
    {'arabic': 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا', 'translation': 'Allah does not burden a soul beyond its capacity', 'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 286},
    {'arabic': 'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ', 'translation': 'Indeed we belong to Allah, and indeed to Him we return', 'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 156},
    {'arabic': 'قُلْ هُوَ اللَّهُ أَحَدٌ', 'translation': 'Say: He is Allah, the One', 'surah': 'Al-Ikhlas', 'surahNumber': 112, 'ayahNumber': 1},
    {'arabic': 'وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِّلْعَالَمِينَ', 'translation': 'And We have not sent you except as a mercy to the worlds', 'surah': 'Al-Anbiya', 'surahNumber': 21, 'ayahNumber': 107},
  ];
  
  Future<Map<String, dynamic>> getRandomVerse() async {
    final random = Random();
    return Map<String, dynamic>.from(_verses[random.nextInt(_verses.length)]);
  }
}

class HadithData {
  final _hadiths = <Map<String, String>>[
    {'text': 'Actions are judged by intentions.', 'source': 'Sahih Bukhari 1'},
    {'text': 'The strong person controls himself when angry.', 'source': 'Sahih Bukhari 6114'},
    {'text': 'None truly believes until he loves for his brother what he loves for himself.', 'source': 'Sahih Bukhari 13'},
    {'text': 'The best among you are those who learn the Quran and teach it.', 'source': 'Sahih Bukhari 5027'},
    {'text': 'Whoever believes in Allah and the Last Day should speak good or remain silent.', 'source': 'Sahih Bukhari 6018'},
    {'text': 'A smile to your brother is charity.', 'source': 'Tirmidhi 1959'},
    {'text': 'Make things easy, do not make them difficult.', 'source': 'Sahih Bukhari 69'},
    {'text': 'The most complete believers have the best character.', 'source': 'Tirmidhi 2615'},
  ];
  
  Future<Map<String, String>> getRandomHadith() async {
    final random = Random();
    return Map<String, String>.from(_hadiths[random.nextInt(_hadiths.length)]);
  }
}
