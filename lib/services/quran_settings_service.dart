import 'package:shared_preferences/shared_preferences.dart';

class QuranSettingsService {
  // Preference keys
  static const String _arabicKey = 'arabic_edition';
  static const String _translationKey = 'translation_edition';
  static const String _transliterationKey = 'show_transliteration';

  // Default values
  static const String _defaultArabic = 'quran-uthmani';
  static const String _defaultTranslation = 'en.sahih';
  static const bool _defaultTransliteration = false;

  // Setters
  static Future<void> setArabicEdition(String edition) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_arabicKey, edition);
  }

  static Future<void> setTranslationEdition(String edition) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_translationKey, edition);
  }

  static Future<void> setShowTransliteration(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_transliterationKey, show);
  }

  // Getters
  static Future<String> getArabicEdition() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_arabicKey) ?? _defaultArabic;
  }

  static Future<String> getTranslationEdition() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_translationKey) ?? _defaultTranslation;
  }

  static Future<bool> getShowTransliteration() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_transliterationKey) ?? _defaultTransliteration;
  }

  // Available editions (id + display name)
  static List<Map<String, String>> getAvailableArabicEditions() {
    return const [
      {'id': 'quran-uthmani', 'name': 'Uthmani'},
      {'id': 'quran-simple', 'name': 'Simple'},
      {'id': 'quran-simple-clean', 'name': 'Simple (clean)'},
      {'id': 'quran-simple-enhanced', 'name': 'Simple (enhanced)'},
      {'id': 'quran-tajweed', 'name': 'Tajweed'},
      {'id': 'quran-uthmani-min', 'name': 'Uthmani Minimal'},
      {'id': 'quran-unicode', 'name': 'Unicode'},
    ];
  }

  static List<Map<String, String>> getAvailableTranslationEditions() {
    return const [
      {'id': 'en.sahih', 'name': 'Saheeh International'},
      {'id': 'en.pickthall', 'name': 'Pickthall'},
      {'id': 'en.yusufali', 'name': 'Yusuf Ali'},
      {'id': 'en.hilali', 'name': 'Hilali & Khan'},
      {'id': 'en.shakir', 'name': 'Shakir'},
      {'id': 'en.itani', 'name': 'Clear Qur\'an (Talal Itani)'},
      {'id': 'en.asad', 'name': 'Asad'},
      {'id': 'en.arberry', 'name': 'Arberry'},
      {'id': 'en.daryabadi', 'name': 'Daryabadi'},
      {'id': 'en.ahmedali', 'name': 'Ahmed Ali'},
      {'id': 'en.maududi', 'name': 'Maududi'},
      {'id': 'en.qarai', 'name': 'Qarai'},
      {'id': 'en.wahiduddin', 'name': 'Wahiduddin Khan'},
      {'id': 'en.sarwar', 'name': 'Sarwar'},
      {'id': 'en.ahmedraza', 'name': 'Ahmed Raza Khan'},
      {'id': 'en.qaribullah', 'name': 'Qaribullah & Darwish'},
      {'id': 'en.mubarakpuri', 'name': 'Mubarakpuri'},
    ];
  }
}
