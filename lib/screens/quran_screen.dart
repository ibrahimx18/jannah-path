import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../services/quran_settings_service.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  List<Map<String, dynamic>> _surahs = [];
  bool _loading = true;
  String _searchQuery = '';

  // All 114 surahs data
  static const List<Map<String, dynamic>> _allSurahs = [
    {'number': 1, 'name': 'Al-Fatiha', 'arabicName': 'الفاتحة', 'ayahs': 7, 'revelation': 'Meccan'},
    {'number': 2, 'name': 'Al-Baqarah', 'arabicName': 'البقرة', 'ayahs': 286, 'revelation': 'Medinan'},
    {'number': 3, 'name': 'Aal-E-Imran', 'arabicName': 'آل عمران', 'ayahs': 200, 'revelation': 'Medinan'},
    {'number': 4, 'name': 'An-Nisa', 'arabicName': 'النساء', 'ayahs': 176, 'revelation': 'Medinan'},
    {'number': 5, 'name': 'Al-Maidah', 'arabicName': 'المائدة', 'ayahs': 120, 'revelation': 'Medinan'},
    {'number': 6, 'name': 'Al-Anam', 'arabicName': 'الأنعام', 'ayahs': 165, 'revelation': 'Meccan'},
    {'number': 7, 'name': 'Al-Araf', 'arabicName': 'الأعراف', 'ayahs': 206, 'revelation': 'Meccan'},
    {'number': 8, 'name': 'Al-Anfal', 'arabicName': 'الأنفال', 'ayahs': 75, 'revelation': 'Medinan'},
    {'number': 9, 'name': 'At-Tawbah', 'arabicName': 'التوبة', 'ayahs': 129, 'revelation': 'Medinan'},
    {'number': 10, 'name': 'Yunus', 'arabicName': 'يونس', 'ayahs': 109, 'revelation': 'Meccan'},
    {'number': 11, 'name': 'Hud', 'arabicName': 'هود', 'ayahs': 123, 'revelation': 'Meccan'},
    {'number': 12, 'name': 'Yusuf', 'arabicName': 'يوسف', 'ayahs': 111, 'revelation': 'Meccan'},
    {'number': 13, 'name': 'Ar-Rad', 'arabicName': 'الرعد', 'ayahs': 43, 'revelation': 'Medinan'},
    {'number': 14, 'name': 'Ibrahim', 'arabicName': 'إبراهيم', 'ayahs': 52, 'revelation': 'Meccan'},
    {'number': 15, 'name': 'Al-Hijr', 'arabicName': 'الحجر', 'ayahs': 99, 'revelation': 'Meccan'},
    {'number': 16, 'name': 'An-Nahl', 'arabicName': 'النحل', 'ayahs': 128, 'revelation': 'Meccan'},
    {'number': 17, 'name': 'Al-Isra', 'arabicName': 'الإسراء', 'ayahs': 111, 'revelation': 'Meccan'},
    {'number': 18, 'name': 'Al-Kahf', 'arabicName': 'الكهف', 'ayahs': 110, 'revelation': 'Meccan'},
    {'number': 19, 'name': 'Maryam', 'arabicName': 'مريم', 'ayahs': 98, 'revelation': 'Meccan'},
    {'number': 20, 'name': 'Ta-Ha', 'arabicName': 'طه', 'ayahs': 135, 'revelation': 'Meccan'},
    {'number': 21, 'name': 'Al-Anbiya', 'arabicName': 'الأنبياء', 'ayahs': 112, 'revelation': 'Meccan'},
    {'number': 22, 'name': 'Al-Hajj', 'arabicName': 'الحج', 'ayahs': 78, 'revelation': 'Medinan'},
    {'number': 23, 'name': 'Al-Muminun', 'arabicName': 'المؤمنون', 'ayahs': 118, 'revelation': 'Meccan'},
    {'number': 24, 'name': 'An-Nur', 'arabicName': 'النور', 'ayahs': 64, 'revelation': 'Medinan'},
    {'number': 25, 'name': 'Al-Furqan', 'arabicName': 'الفرقان', 'ayahs': 77, 'revelation': 'Meccan'},
    {'number': 26, 'name': 'Ash-Shuara', 'arabicName': 'الشعراء', 'ayahs': 227, 'revelation': 'Meccan'},
    {'number': 27, 'name': 'An-Naml', 'arabicName': 'النمل', 'ayahs': 93, 'revelation': 'Meccan'},
    {'number': 28, 'name': 'Al-Qasas', 'arabicName': 'القصص', 'ayahs': 88, 'revelation': 'Meccan'},
    {'number': 29, 'name': 'Al-Ankabut', 'arabicName': 'العنكبوت', 'ayahs': 69, 'revelation': 'Meccan'},
    {'number': 30, 'name': 'Ar-Rum', 'arabicName': 'الروم', 'ayahs': 60, 'revelation': 'Meccan'},
    {'number': 31, 'name': 'Luqman', 'arabicName': 'لقمان', 'ayahs': 34, 'revelation': 'Meccan'},
    {'number': 32, 'name': 'As-Sajdah', 'arabicName': 'السجدة', 'ayahs': 30, 'revelation': 'Meccan'},
    {'number': 33, 'name': 'Al-Ahzab', 'arabicName': 'الأحزاب', 'ayahs': 73, 'revelation': 'Medinan'},
    {'number': 34, 'name': 'Saba', 'arabicName': 'سبأ', 'ayahs': 54, 'revelation': 'Meccan'},
    {'number': 35, 'name': 'Fatir', 'arabicName': 'فاطر', 'ayahs': 45, 'revelation': 'Meccan'},
    {'number': 36, 'name': 'Ya-Sin', 'arabicName': 'يس', 'ayahs': 83, 'revelation': 'Meccan'},
    {'number': 37, 'name': 'As-Saffat', 'arabicName': 'الصافات', 'ayahs': 182, 'revelation': 'Meccan'},
    {'number': 38, 'name': 'Sad', 'arabicName': 'ص', 'ayahs': 88, 'revelation': 'Meccan'},
    {'number': 39, 'name': 'Az-Zumar', 'arabicName': 'الزمر', 'ayahs': 75, 'revelation': 'Meccan'},
    {'number': 40, 'name': 'Ghafir', 'arabicName': 'غافر', 'ayahs': 85, 'revelation': 'Meccan'},
    {'number': 41, 'name': 'Fussilat', 'arabicName': 'فصلت', 'ayahs': 54, 'revelation': 'Meccan'},
    {'number': 42, 'name': 'Ash-Shura', 'arabicName': 'الشورى', 'ayahs': 53, 'revelation': 'Meccan'},
    {'number': 43, 'name': 'Az-Zukhruf', 'arabicName': 'الزخرف', 'ayahs': 89, 'revelation': 'Meccan'},
    {'number': 44, 'name': 'Ad-Dukhan', 'arabicName': 'الدخان', 'ayahs': 59, 'revelation': 'Meccan'},
    {'number': 45, 'name': 'Al-Jathiyah', 'arabicName': 'الجاثية', 'ayahs': 37, 'revelation': 'Meccan'},
    {'number': 46, 'name': 'Al-Ahqaf', 'arabicName': 'الأحقاف', 'ayahs': 35, 'revelation': 'Meccan'},
    {'number': 47, 'name': 'Muhammad', 'arabicName': 'محمد', 'ayahs': 38, 'revelation': 'Medinan'},
    {'number': 48, 'name': 'Al-Fath', 'arabicName': 'الفتح', 'ayahs': 29, 'revelation': 'Medinan'},
    {'number': 49, 'name': 'Al-Hujurat', 'arabicName': 'الحجرات', 'ayahs': 18, 'revelation': 'Medinan'},
    {'number': 50, 'name': 'Qaf', 'arabicName': 'ق', 'ayahs': 45, 'revelation': 'Meccan'},
    {'number': 51, 'name': 'Adh-Dhariyat', 'arabicName': 'الذاريات', 'ayahs': 60, 'revelation': 'Meccan'},
    {'number': 52, 'name': 'At-Tur', 'arabicName': 'الطور', 'ayahs': 49, 'revelation': 'Meccan'},
    {'number': 53, 'name': 'An-Najm', 'arabicName': 'النجم', 'ayahs': 62, 'revelation': 'Meccan'},
    {'number': 54, 'name': 'Al-Qamar', 'arabicName': 'القمر', 'ayahs': 55, 'revelation': 'Meccan'},
    {'number': 55, 'name': 'Ar-Rahman', 'arabicName': 'الرحمن', 'ayahs': 78, 'revelation': 'Medinan'},
    {'number': 56, 'name': 'Al-Waqiah', 'arabicName': 'الواقعة', 'ayahs': 96, 'revelation': 'Meccan'},
    {'number': 57, 'name': 'Al-Hadid', 'arabicName': 'الحديد', 'ayahs': 29, 'revelation': 'Medinan'},
    {'number': 58, 'name': 'Al-Mujadila', 'arabicName': 'المجادلة', 'ayahs': 22, 'revelation': 'Medinan'},
    {'number': 59, 'name': 'Al-Hashr', 'arabicName': 'الحشر', 'ayahs': 24, 'revelation': 'Medinan'},
    {'number': 60, 'name': 'Al-Mumtahanah', 'arabicName': 'الممتحنة', 'ayahs': 13, 'revelation': 'Medinan'},
    {'number': 61, 'name': 'As-Saff', 'arabicName': 'الصف', 'ayahs': 14, 'revelation': 'Medinan'},
    {'number': 62, 'name': 'Al-Jumuah', 'arabicName': 'الجمعة', 'ayahs': 11, 'revelation': 'Medinan'},
    {'number': 63, 'name': 'Al-Munafiqun', 'arabicName': 'المنافقون', 'ayahs': 11, 'revelation': 'Medinan'},
    {'number': 64, 'name': 'At-Taghabun', 'arabicName': 'التغابن', 'ayahs': 18, 'revelation': 'Medinan'},
    {'number': 65, 'name': 'At-Talaq', 'arabicName': 'الطلاق', 'ayahs': 12, 'revelation': 'Medinan'},
    {'number': 66, 'name': 'At-Tahrim', 'arabicName': 'التحريم', 'ayahs': 12, 'revelation': 'Medinan'},
    {'number': 67, 'name': 'Al-Mulk', 'arabicName': 'الملك', 'ayahs': 30, 'revelation': 'Meccan'},
    {'number': 68, 'name': 'Al-Qalam', 'arabicName': 'القلم', 'ayahs': 52, 'revelation': 'Meccan'},
    {'number': 69, 'name': 'Al-Haqqah', 'arabicName': 'الحاقة', 'ayahs': 52, 'revelation': 'Meccan'},
    {'number': 70, 'name': 'Al-Maarij', 'arabicName': 'المعارج', 'ayahs': 44, 'revelation': 'Meccan'},
    {'number': 71, 'name': 'Nuh', 'arabicName': 'نوح', 'ayahs': 28, 'revelation': 'Meccan'},
    {'number': 72, 'name': 'Al-Jinn', 'arabicName': 'الجن', 'ayahs': 28, 'revelation': 'Meccan'},
    {'number': 73, 'name': 'Al-Muzzammil', 'arabicName': 'المزمل', 'ayahs': 20, 'revelation': 'Meccan'},
    {'number': 74, 'name': 'Al-Muddaththir', 'arabicName': 'المدثر', 'ayahs': 56, 'revelation': 'Meccan'},
    {'number': 75, 'name': 'Al-Qiyamah', 'arabicName': 'القيامة', 'ayahs': 40, 'revelation': 'Meccan'},
    {'number': 76, 'name': 'Al-Insan', 'arabicName': 'الإنسان', 'ayahs': 31, 'revelation': 'Medinan'},
    {'number': 77, 'name': 'Al-Mursalat', 'arabicName': 'المرسلات', 'ayahs': 50, 'revelation': 'Meccan'},
    {'number': 78, 'name': 'An-Naba', 'arabicName': 'النبأ', 'ayahs': 40, 'revelation': 'Meccan'},
    {'number': 79, 'name': 'An-Naziat', 'arabicName': 'النازعات', 'ayahs': 46, 'revelation': 'Meccan'},
    {'number': 80, 'name': 'Abasa', 'arabicName': 'عبس', 'ayahs': 42, 'revelation': 'Meccan'},
    {'number': 81, 'name': 'At-Takwir', 'arabicName': 'التكوير', 'ayahs': 29, 'revelation': 'Meccan'},
    {'number': 82, 'name': 'Al-Infitar', 'arabicName': 'الإنفطار', 'ayahs': 19, 'revelation': 'Meccan'},
    {'number': 83, 'name': 'Al-Mutaffifin', 'arabicName': 'المطففين', 'ayahs': 36, 'revelation': 'Meccan'},
    {'number': 84, 'name': 'Al-Inshiqaq', 'arabicName': 'الإنشقاق', 'ayahs': 25, 'revelation': 'Meccan'},
    {'number': 85, 'name': 'Al-Buruj', 'arabicName': 'البروج', 'ayahs': 22, 'revelation': 'Meccan'},
    {'number': 86, 'name': 'At-Tariq', 'arabicName': 'الطارق', 'ayahs': 17, 'revelation': 'Meccan'},
    {'number': 87, 'name': 'Al-Ala', 'arabicName': 'الأعلى', 'ayahs': 19, 'revelation': 'Meccan'},
    {'number': 88, 'name': 'Al-Ghashiyah', 'arabicName': 'الغاشية', 'ayahs': 26, 'revelation': 'Meccan'},
    {'number': 89, 'name': 'Al-Fajr', 'arabicName': 'الفجر', 'ayahs': 30, 'revelation': 'Meccan'},
    {'number': 90, 'name': 'Al-Balad', 'arabicName': 'البلد', 'ayahs': 20, 'revelation': 'Meccan'},
    {'number': 91, 'name': 'Ash-Shams', 'arabicName': 'الشمس', 'ayahs': 15, 'revelation': 'Meccan'},
    {'number': 92, 'name': 'Al-Layl', 'arabicName': 'الليل', 'ayahs': 21, 'revelation': 'Meccan'},
    {'number': 93, 'name': 'Ad-Duha', 'arabicName': 'الضحى', 'ayahs': 11, 'revelation': 'Meccan'},
    {'number': 94, 'name': 'Ash-Sharh', 'arabicName': 'الشرح', 'ayahs': 8, 'revelation': 'Meccan'},
    {'number': 95, 'name': 'At-Tin', 'arabicName': 'التين', 'ayahs': 8, 'revelation': 'Meccan'},
    {'number': 96, 'name': 'Al-Alaq', 'arabicName': 'العلق', 'ayahs': 19, 'revelation': 'Meccan'},
    {'number': 97, 'name': 'Al-Qadr', 'arabicName': 'القدر', 'ayahs': 5, 'revelation': 'Meccan'},
    {'number': 98, 'name': 'Al-Bayyinah', 'arabicName': 'البينة', 'ayahs': 8, 'revelation': 'Medinan'},
    {'number': 99, 'name': 'Az-Zalzalah', 'arabicName': 'الزلزلة', 'ayahs': 8, 'revelation': 'Medinan'},
    {'number': 100, 'name': 'Al-Adiyat', 'arabicName': 'العاديات', 'ayahs': 11, 'revelation': 'Meccan'},
    {'number': 101, 'name': 'Al-Qariah', 'arabicName': 'القارعة', 'ayahs': 11, 'revelation': 'Meccan'},
    {'number': 102, 'name': 'At-Takathur', 'arabicName': 'التكاثر', 'ayahs': 8, 'revelation': 'Meccan'},
    {'number': 103, 'name': 'Al-Asr', 'arabicName': 'العصر', 'ayahs': 3, 'revelation': 'Meccan'},
    {'number': 104, 'name': 'Al-Humazah', 'arabicName': 'الهمزة', 'ayahs': 9, 'revelation': 'Meccan'},
    {'number': 105, 'name': 'Al-Fil', 'arabicName': 'الفيل', 'ayahs': 5, 'revelation': 'Meccan'},
    {'number': 106, 'name': 'Quraysh', 'arabicName': 'قريش', 'ayahs': 4, 'revelation': 'Meccan'},
    {'number': 107, 'name': 'Al-Maun', 'arabicName': 'الماعون', 'ayahs': 7, 'revelation': 'Meccan'},
    {'number': 108, 'name': 'Al-Kawthar', 'arabicName': 'الكوثر', 'ayahs': 3, 'revelation': 'Meccan'},
    {'number': 109, 'name': 'Al-Kafirun', 'arabicName': 'الكافرون', 'ayahs': 6, 'revelation': 'Meccan'},
    {'number': 110, 'name': 'An-Nasr', 'arabicName': 'النصر', 'ayahs': 3, 'revelation': 'Medinan'},
    {'number': 111, 'name': 'Al-Masad', 'arabicName': 'المسد', 'ayahs': 5, 'revelation': 'Meccan'},
    {'number': 112, 'name': 'Al-Ikhlas', 'arabicName': 'الإخلاص', 'ayahs': 4, 'revelation': 'Meccan'},
    {'number': 113, 'name': 'Al-Falaq', 'arabicName': 'الفلق', 'ayahs': 5, 'revelation': 'Meccan'},
    {'number': 114, 'name': 'An-Nas', 'arabicName': 'الناس', 'ayahs': 6, 'revelation': 'Meccan'},
  ];

  @override
  void initState() {
    super.initState();
    _surahs = List.from(_allSurahs);
    _loading = false;
  }

  List<Map<String, dynamic>> get _filteredSurahs {
    if (_searchQuery.isEmpty) return _surahs;
    return _surahs.where((s) =>
      s['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
      s['arabicName'].toString().contains(_searchQuery) ||
      s['number'].toString() == _searchQuery
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quran'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search surah...',
                prefixIcon: const Icon(Iconsax.search_normal),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
        ),
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _filteredSurahs.length,
            itemBuilder: (context, index) {
              final surah = _filteredSurahs[index];
              final isMeccan = surah['revelation'] == 'Meccan';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: theme.colorScheme.primaryContainer,
                    ),
                    child: Center(
                      child: Text(
                        '${surah['number']}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    surah['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${surah['ayahs']} ayahs • ${surah['revelation']}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Text(
                    surah['arabicName'],
                    style: GoogleFonts.amiri(fontSize: 20),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SurahReaderScreen(
                          surahNumber: surah['number'],
                          surahName: surah['name'],
                          arabicName: surah['arabicName'],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
    );
  }
}

class SurahReaderScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String arabicName;

  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.arabicName,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  List<Map<String, dynamic>> _ayahs = [];
  bool _loading = true;
  double _fontSize = 24.0;
  Set<int> _bookmarks = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
    _fetchSurah();
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('bookmark_${widget.surahNumber}_'));
    setState(() {
      _bookmarks = keys.map((k) => int.parse(k.split('_').last)).toSet();
    });
  }

  Future<void> _toggleBookmark(int ayahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'bookmark_${widget.surahNumber}_$ayahNumber';
    if (_bookmarks.contains(ayahNumber)) {
      await prefs.remove(key);
      setState(() => _bookmarks.remove(ayahNumber));
    } else {
      await prefs.setString(key, '${widget.surahName}:$ayahNumber');
      setState(() => _bookmarks.add(ayahNumber));
    }
  }

  Future<void> _fetchSurah() async {
    try {
      // Load user preferences
      final arabicEdition = await QuranSettingsService.getArabicEdition();
      final translationEdition = await QuranSettingsService.getTranslationEdition();
      final showTransliteration = await QuranSettingsService.getShowTransliteration();

      // Fetch Arabic text with selected edition
      final arabicRes = await http.get(
        Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/$arabicEdition'),
      ).timeout(const Duration(seconds: 15));

      // Fetch selected English translation
      final translationRes = await http.get(
        Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/$translationEdition'),
      ).timeout(const Duration(seconds: 15));

      // Optionally fetch transliteration
      http.Response? transliterationRes;
      if (showTransliteration) {
        transliterationRes = await http.get(
          Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/en.transliteration'),
        ).timeout(const Duration(seconds: 15));
      }

      if (arabicRes.statusCode != 200 || translationRes.statusCode != 200) {
        setState(() => _loading = false);
        return;
      }
      if (showTransliteration && transliterationRes != null && transliterationRes.statusCode != 200) {
        // ignore transliteration errors, continue without it
        transliterationRes = null;
      }

      final arabicData = json.decode(arabicRes.body);
      final translationData = json.decode(translationRes.body);
      final transliterationData = transliterationRes != null ? json.decode(transliterationRes.body) : null;

      final arabicAyahs = arabicData['data']['ayahs'] as List;
      final translationAyahs = translationData['data']['ayahs'] as List;
      final transliterationAyahs = transliterationData != null ? transliterationData['data']['ayahs'] as List : null;

      List<Map<String, dynamic>> ayahs = [];
      for (int i = 0; i < arabicAyahs.length; i++) {
        ayahs.add({
          'number': arabicAyahs[i]['numberInSurah'],
          'arabic': arabicAyahs[i]['text'],
          'translation': i < translationAyahs.length ? translationAyahs[i]['text'] : '',
          'transliteration': transliterationAyahs != null && i < transliterationAyahs.length ? transliterationAyahs[i]['text'] : null,
        });
      }

      setState(() {
        _ayahs = ayahs;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _openSettingsDialog() async {
    // Load current preferences
    final currentArabic = await QuranSettingsService.getArabicEdition();
    final currentTranslation = await QuranSettingsService.getTranslationEdition();
    final currentTransliteration = await QuranSettingsService.getShowTransliteration();

    final arabicOptions = QuranSettingsService.getAvailableArabicEditions();
    final translationOptions = QuranSettingsService.getAvailableTranslationEditions();

    String selectedArabic = currentArabic;
    String selectedTranslation = currentTranslation;
    bool showTransliteration = currentTransliteration;

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Quran Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedArabic,
                        decoration: const InputDecoration(labelText: 'Arabic Script'),
                        items: arabicOptions.map((e) => DropdownMenuItem(value: e['id'], child: Text(e['name']!))).toList(),
                        onChanged: (val) => setStateSB(() => selectedArabic = val!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedTranslation,
                        decoration: const InputDecoration(labelText: 'Translation'),
                        items: translationOptions.map((e) => DropdownMenuItem(value: e['id'], child: Text(e['name']!))).toList(),
                        onChanged: (val) => setStateSB(() => selectedTranslation = val!),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Show Transliteration'),
                        value: showTransliteration,
                        onChanged: (val) => setStateSB(() => showTransliteration = val),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () async {
                          await QuranSettingsService.setArabicEdition(selectedArabic);
                          await QuranSettingsService.setTranslationEdition(selectedTranslation);
                          await QuranSettingsService.setShowTransliteration(showTransliteration);
                          Navigator.of(context).pop();
                          setState(() {
                            _loading = true;
                          });
                          await _fetchSurah();
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surahName),
        actions: [
        IconButton(
          icon: const Icon(Iconsax.text),
          onPressed: () {
            setState(() {
              _fontSize = _fontSize == 24.0 ? 30.0 : _fontSize == 30.0 ? 18.0 : 24.0;
            });
          },
          tooltip: 'Font size',
        ),
        IconButton(
          icon: const Icon(Iconsax.setting),
          onPressed: _openSettingsDialog,
          tooltip: 'Quran Settings',
        ),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _ayahs.isEmpty
          ? const Center(child: Text('Could not load surah. Check internet connection.'))
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _ayahs.length,
              itemBuilder: (context, index) {
                final ayah = _ayahs[index];
                final ayahNum = ayah['number'] as int;
                final isBookmarked = _bookmarks.contains(ayahNum);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isBookmarked
                      ? theme.colorScheme.primaryContainer.withOpacity(0.3)
                      : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: isBookmarked
                      ? Border.all(color: theme.colorScheme.primary, width: 1)
                      : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ayah number badge
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.primary,
                            ),
                            child: Center(
                              child: Text(
                                '$ayahNum',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              isBookmarked ? Iconsax.bookmark : Iconsax.bookmark,
                              size: 20,
                              color: isBookmarked ? theme.colorScheme.primary : null,
                            ),
                            onPressed: () => _toggleBookmark(ayahNum),
                            tooltip: 'Bookmark',
                          ),
                          IconButton(
                            icon: const Icon(Iconsax.share, size: 18),
                            onPressed: () {
                              Share.share(
                                '${ayah['arabic']}\n\n${ayah['translation']}\n\n— ${widget.surahName} $ayahNum\n\nShared from Jannah Path',
                              );
                            },
                            tooltip: 'Share',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Arabic text
                      Text(
                        ayah['arabic'],
                        style: GoogleFonts.amiri(fontSize: _fontSize, height: 1.8),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 12),
                      // Transliteration (if available)
                      if (ayah['transliteration'] != null) ...[
                        Text(
                          ayah['transliteration'],
                          style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey),
                          textAlign: TextAlign.left,
                        ),
                        const SizedBox(height: 8),
                      ],
                      // Translation
                      Text(
                        ayah['translation'],
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
