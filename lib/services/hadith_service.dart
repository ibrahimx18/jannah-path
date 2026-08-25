import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HadithService {
  static const String _cacheKey = 'cached_hadiths';
  
  static const List<Map<String, String>> _localHadiths = [
    {
      'text': 'Actions are judged by intentions.',
      'source': 'Sahih Bukhari 1',
      'narrator': 'Umar ibn Al-Khattab',
    },
    {
      'text': 'The strong person is not the one who can wrestle, but the one who controls himself when angry.',
      'source': 'Sahih Bukhari 6114',
      'narrator': 'Abu Hurairah',
    },
    {
      'text': 'None of you truly believes until he loves for his brother what he loves for himself.',
      'source': 'Sahih Bukhari 13',
      'narrator': 'Anas ibn Malik',
    },
    {
      'text': 'The best among you are those who learn the Quran and teach it.',
      'source': 'Sahih Bukhari 5027',
      'narrator': 'Uthman ibn Affan',
    },
    {
      'text': 'Allah does not judge you by your bodies and appearances, but He looks at your hearts and actions.',
      'source': 'Sahih Muslim 2564',
      'narrator': 'Abu Hurairah',
    },
    {
      'text': 'Whoever believes in Allah and the Last Day should speak good or remain silent.',
      'source': 'Sahih Bukhari 6018',
      'narrator': 'Abu Hurairah',
    },
    {
      'text': 'The best of people are those who benefit others.',
      'source': 'Tabarani',
      'narrator': 'Jabir ibn Abdullah',
    },
    {
      'text': 'A smile to your brother is charity.',
      'source': 'Jami at-Tirmidhi 1959',
      'narrator': 'Abu Dharr',
    },
    {
      'text': 'The world is a prison for the believer and paradise for the disbeliever.',
      'source': 'Sahih Muslim 2956',
      'narrator': 'Abu Hurairah',
    },
    {
      'text': 'He who does not thank people, does not thank Allah.',
      'source': 'Jami at-Tirmidhi 1955',
      'narrator': 'Abu Hurairah',
    },
    {
      'text': 'Make things easy and do not make them difficult.',
      'source': 'Sahih Bukhari 69',
      'narrator': 'Aisha',
    },
    {
      'text': 'The most complete of believers in faith are those with the best character.',
      'source': 'Jami at-Tirmidhi 2615',
      'narrator': 'Abu Hurairah',
    },
  ];
  
  /// Get a random hadith
  Future<Map<String, String>> getRandomHadith() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.hadith.gading.dev/books/bukhari/random'),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        if (data != null) {
          final hadith = <String, String>{
            'text': (data['contents']['en'] ?? data['contents']['id'] ?? '').toString(),
            'source': 'Sahih Bukhari ${data['number']}',
            'narrator': (data['contents']['perawi'] ?? 'Unknown').toString(),
          };
          await _cacheHadith(hadith);
          return hadith;
        }
      }
    } catch (e) {
      // Fall back to local collection
    }
    
    final random = Random();
    return Map<String, String>.from(_localHadiths[random.nextInt(_localHadiths.length)]);
  }
  
  Future<void> _cacheHadith(Map<String, String> hadith) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = prefs.getStringList(_cacheKey) ?? [];
    cache.insert(0, json.encode(hadith));
    if (cache.length > 30) cache.removeLast();
    await prefs.setStringList(_cacheKey, cache);
  }
}