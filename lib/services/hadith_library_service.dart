import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HadithBook {
  final String id;
  final String name;
  final String arabicName;
  final String author;
  final int totalHadiths;
  final Color color;
  const HadithBook({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.author,
    required this.totalHadiths,
    required this.color,
  });
}

class HadithEntry {
  final String bookId;
  final String bookName;
  final int number;
  final String arabicText;
  final String englishText;
  final String narrator;
  final String grade;
  final String chapter;
  const HadithEntry({
    required this.bookId,
    required this.bookName,
    required this.number,
    required this.arabicText,
    required this.englishText,
    required this.narrator,
    required this.grade,
    required this.chapter,
  });
}

class HadithLibraryService {
  // Book definitions
  static const List<HadithBook> books = [
    HadithBook(
      id: 'bukhari',
      name: 'Sahih al-Bukhari',
      arabicName: 'صحيح البخاري',
      author: 'Imam Muhammad al-Bukhari',
      totalHadiths: 7563,
      color: Color(0xFF1B5E20),
    ),
    HadithBook(
      id: 'muslim',
      name: 'Sahih Muslim',
      arabicName: 'صحيح مسلم',
      author: 'Imam Muslim al-Naysaburi',
      totalHadiths: 7470,
      color: Color(0xFF0D47A1),
    ),
    HadithBook(
      id: 'abudawud',
      name: 'Sunan Abu Dawud',
      arabicName: 'سنن أبي داود',
      author: 'Imam Abu Dawud',
      totalHadiths: 5274,
      color: Color(0xFFE65100),
    ),
    HadithBook(
      id: 'tirmidhi',
      name: 'Jami at-Tirmidhi',
      arabicName: 'جامع الترمذي',
      author: 'Imam at-Tirmidhi',
      totalHadiths: 3956,
      color: Color(0xFF6A1B9A),
    ),
    HadithBook(
      id: 'nasai',
      name: 'Sunan an-Nasa\'i',
      arabicName: 'سنن النسائي',
      author: 'Imam an-Nasa\'i',
      totalHadiths: 5761,
      color: Color(0xFF00838F),
    ),
    HadithBook(
      id: 'ibnmajah',
      name: 'Sunan Ibn Majah',
      arabicName: 'سنن ابن ماجه',
      author: 'Imam Ibn Majah',
      totalHadiths: 4341,
      color: Color(0xFFBF360C),
    ),
    HadithBook(
      id: 'malik',
      name: 'Muwatta Imam Malik',
      arabicName: 'موطأ مالك',
      author: 'Imam Malik ibn Anas',
      totalHadiths: 1858,
      color: Color(0xFF4527A0),
    ),
  ];

  // Curated chapters per book for browsing
  static const Map<String, List<String>> chapters = {
    'bukhari': [
      'Book of Revelation', 'Book of Faith', 'Book of Knowledge', 'Book of Ablution',
      'Book of Prayer', 'Book of Funerals', 'Book of Zakat', 'Book of Fasting',
      'Book of Hajj', 'Book of Marriage', 'Book of Jihad', 'Book of Good Manners',
      'Book of Medicine', 'Book of Dress', 'Book of Good Conduct',
    ],
    'muslim': [
      'Book of Faith', 'Book of Purification', 'Book of Prayer', 'Book of Zakat',
      'Book of Fasting', 'Book of Pilgrimage', 'Book of Marriage', 'Book of Jihad',
      'Book of Remembrance', 'Book of Repentance', 'Book of Virtues',
    ],
    'abudawud': [
      'Book of Purification', 'Book of Prayer', 'Book of Funerals', 'Book of Zakat',
      'Book of Fasting', 'Book of Marriage', 'Book of Divorce', 'Book of Jihad',
    ],
    'tirmidhi': [
      'Book of Faith', 'Book of Purification', 'Book of Prayer', 'Book of Zakat',
      'Book of Fasting', 'Book of Hajj', 'Book of Virtues', 'Book of Manners',
    ],
    'nasai': [
      'Book of Purification', 'Book of Prayer', 'Book of Zakat', 'Book of Fasting',
      'Book of Hajj', 'Book of Marriage', 'Book of Divorce',
    ],
    'ibnmajah': [
      'Book of Faith', 'Book of Purification', 'Book of Prayer', 'Book of Zakat',
      'Book of Fasting', 'Book of Hajj', 'Book of Marriage', 'Book of Jihad',
    ],
    'malik': [
      'Book of Purification', 'Book of Prayer', 'Book of Zakat', 'Book of Fasting',
      'Book of Hajj', 'Book of Marriage', 'Book of Judgements',
    ],
  };

  // Curated hadiths for offline reading (key = bookId)
  static const Map<String, List<Map<String, dynamic>>> _localHadiths = {
    'bukhari': [
      {'number': 1, 'chapter': 'Book of Faith', 'narrator': 'Umar ibn al-Khattab', 'grade': 'Sahih', 'arabic': 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ', 'english': 'Actions are judged by intentions, and every person will have what they intended.'},
      {'number': 8, 'chapter': 'Book of Faith', 'narrator': 'Ibn Umar', 'grade': 'Sahih', 'arabic': 'بُنِيَ الإِسْلَامُ عَلَى خَمْسٍ', 'english': 'Islam is built upon five: testifying there is no god but Allah and Muhammad is His Messenger, establishing prayer, giving zakat, pilgrimage to the House, and fasting Ramadan.'},
      {'number': 13, 'chapter': 'Book of Faith', 'narrator': 'Anas ibn Malik', 'grade': 'Sahih', 'arabic': 'لا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ', 'english': 'None of you truly believes until he loves for his brother what he loves for himself.'},
      {'number': 6018, 'chapter': 'Book of Good Manners', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ', 'english': 'Whoever believes in Allah and the Last Day should speak good or remain silent.'},
      {'number': 6114, 'chapter': 'Book of Good Manners', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ', 'english': 'The strong person is not the one who can wrestle, but the one who controls himself when angry.'},
      {'number': 5027, 'chapter': 'Book of Knowledge', 'narrator': 'Uthman ibn Affan', 'grade': 'Sahih', 'arabic': 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ', 'english': 'The best among you are those who learn the Quran and teach it.'},
      {'number': 6019, 'chapter': 'Book of Good Manners', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ لَا يَرْحَمُ النَّاسَ لَا يَرْحَمُهُ اللَّهُ', 'english': 'Whoever does not show mercy to people, Allah will not show mercy to him.'},
      {'number': 6011, 'chapter': 'Book of Good Manners', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ', 'english': 'A Muslim is the one from whose tongue and hand the Muslims are safe.'},
      {'number': 1418, 'chapter': 'Book of Prayer', 'narrator': 'Malik ibn al-Huwayrith', 'grade': 'Sahih', 'arabic': 'صَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي', 'english': 'Pray as you have seen me pray.'},
      {'number': 38, 'chapter': 'Book of Faith', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ دَعَا إِلَى هُدًى كَانَ لَهُ مِنْ أَجْرِهِ', 'english': 'Whoever calls to guidance has a reward like the rewards of those who follow it.'},
      {'number': 6476, 'chapter': 'Book of Medicine', 'narrator': 'Ibn Abbas', 'grade': 'Sahih', 'arabic': 'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ', 'english': 'O Allah, Lord of mankind, remove the harm and heal, for You are the Healer.'},
      {'number': 5637, 'chapter': 'Book of Dress', 'narrator': 'Ibn Umar', 'grade': 'Sahih', 'arabic': 'مَنْ تَشَبَّهَ بِقَوْمٍ فَهُوَ مِنْهُمْ', 'english': 'Whoever imitates a people is one of them.'},
    ],
    'muslim': [
      {'number': 1, 'chapter': 'Book of Faith', 'narrator': 'Umar ibn al-Khattab', 'grade': 'Sahih', 'arabic': 'الإِسْلَامُ أَنْ تَشْهَدَ أَنْ لا إِلَهَ إِلاَّ اللَّهُ', 'english': 'Islam is to testify there is no god but Allah and Muhammad is His Messenger, to establish prayer, give zakat, fast Ramadan, and perform Hajj if able.'},
      {'number': 8, 'chapter': 'Book of Faith', 'narrator': 'Ibn Umar', 'grade': 'Sahih', 'arabic': 'بُنِيَ الإِسْلَامُ عَلَى خَمْسٍ', 'english': 'Islam is built upon five pillars.'},
      {'number': 45, 'chapter': 'Book of Faith', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ سَرَّتْهُ حَسَنَتُهُ وَسَاءَتْهُ سَيِّئَتُهُ فَهُوَ مُؤْمِنٌ', 'english': 'Whoever is pleased by his good deed and displeased by his bad deed is a believer.'},
      {'number': 2564, 'chapter': 'Book of Virtues', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'إِنَّ اللَّهَ لا يَنْظُرُ إِلَى صُوَرِكُمْ', 'english': 'Allah does not judge by your bodies and appearances, but He looks at your hearts and actions.'},
      {'number': 2699, 'chapter': 'Book of Remembrance', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ نَفَّسَ عَنْ مُؤْمِنٍ كُرْبَةً نَفَّسَ اللَّهُ عَنْهُ كُرْبَهًا', 'english': 'Whoever relieves a believer of a hardship, Allah will relieve him of a hardship on the Day of Judgment.'},
      {'number': 2956, 'chapter': 'Book of Repentance', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'الدُّنْيَا سِجْنُ الْمُؤْمِنِ وَجَنَّةُ الْكَافِرِ', 'english': 'The world is a prison for the believer and paradise for the disbeliever.'},
      {'number': 223, 'chapter': 'Book of Prayer', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'صَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي', 'english': 'Pray as you have seen me pray.'},
      {'number': 5937, 'chapter': 'Book of Virtues', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ لَا يَرْحَمُ لا يُرْحَمُ', 'english': 'Whoever does not show mercy will not be shown mercy.'},
    ],
    'abudawud': [
      {'number': 4250, 'chapter': 'Book of Good Manners', 'narrator': 'Abu al-Darda', 'grade': 'Sahih', 'arabic': 'مَا مِنْ شَيْءٍ أَثْقَلُ فِي مِيزَانِ الْمُؤْمِنِ يَوْمَ الْقِيَامَةِ مِنْ خُلُقٍ حَسَنٍ', 'english': 'Nothing is heavier on the scale of a believer on the Day of Judgment than good character.'},
      {'number': 4800, 'chapter': 'Book of Marriage', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'يَا مَعْشَرَ الشَّبَابِ مَنِ اسْتَطَاعَ الْبَاءَةَ فَلْيَتَزَوَّجْ', 'english': 'O young people, whoever among you can marry should marry, for it lowers the gaze and guards chastity.'},
      {'number': 3635, 'chapter': 'Book of Jihad', 'narrator': 'Anas ibn Malik', 'grade': 'Sahih', 'arabic': 'الْمُجَاهِدُ مَنْ جَاهَدَ نَفْسَهُ فِي طَاعَةِ اللَّهِ', 'english': 'The mujahid is the one who strives against his own self in obedience to Allah.'},
      {'number': 2855, 'chapter': 'Book of Funerals', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'أَكْثِرُوا ذِكْرَ هَاذِمِ اللَّذَّاتِ الْمَوْتِ', 'english': 'Remember often the destroyer of pleasures: death.'},
    ],
    'tirmidhi': [
      {'number': 1924, 'chapter': 'Book of Manners', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَسْكُتْ', 'english': 'Whoever believes in Allah and the Last Day should speak good or remain silent.'},
      {'number': 2616, 'chapter': 'Book of Virtues', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'أَكْمَلُ الْمُؤْمِنِينَ إِيمَانًا أَحْسَنُهُمْ خُلُقًا', 'english': 'The most complete of believers in faith are those with the best character.'},
      {'number': 1959, 'chapter': 'Book of Manners', 'narrator': 'Abu Dharr', 'grade': 'Hasan', 'arabic': 'تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ', 'english': 'Your smile to your brother is charity.'},
      {'number': 2504, 'chapter': 'Book of Virtues', 'narrator': 'Abdullah ibn Mas\'ud', 'grade': 'Sahih', 'arabic': 'عَلَيْكُمْ بِالصِّدْقِ فَإِنَّ الصِّدْقَ يَهْدِي إِلَى الْبِرِّ', 'english': 'Truthfulness leads to righteousness, and righteousness leads to Paradise.'},
    ],
    'nasai': [
      {'number': 1, 'chapter': 'Book of Purification', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'لا يَقْبَلُ اللَّهُ صَلاةَ بِغَيْرِ طُهُورٍ', 'english': 'Allah does not accept prayer without purification.'},
      {'number': 500, 'chapter': 'Book of Prayer', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'الصَّلاةُ خَيْرُ مَوْضُوعٍ', 'english': 'Prayer is the best of subjects. If you can, perform more.'},
    ],
    'ibnmajah': [
      {'number': 224, 'chapter': 'Book of Prayer', 'narrator': 'Abu Hurairah', 'grade': 'Sahih', 'arabic': 'الصَّلَوَاتُ الْخَمْسُ كَفَّارَةٌ لِلذُّنُوبِ', 'english': 'The five daily prayers are expiation for sins between them.'},
      {'number': 4032, 'chapter': 'Book of Manners', 'narrator': 'Sahl ibn Sa\'d', 'grade': 'Hasan', 'arabic': 'مَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ', 'english': 'Whoever relies on Allah, He is sufficient for him.'},
    ],
    'malik': [
      {'number': 1664, 'chapter': 'Book of Judgements', 'narrator': 'Umar ibn al-Khattab', 'grade': 'Sahih', 'arabic': 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ', 'english': 'Actions are but by intentions, and every person will have what they intended.'},
      {'number': 985, 'chapter': 'Book of Prayer', 'narrator': 'Talha ibn Ubaydullah', 'grade': 'Sahih', 'arabic': 'بَيْنَ الرُّكُوعِ وَالسُّجُودِ دُعَاءٌ', 'english': 'Between bowing and prostration there is a supplication that is answered.'},
    ],
  };

  List<HadithBook> getBooks() => books;

  List<String> getChapters(String bookId) => chapters[bookId] ?? [];

  List<HadithEntry> getHadiths(String bookId) {
    final local = _localHadiths[bookId] ?? [];
    final book = books.firstWhere((b) => b.id == bookId);
    return local
        .map((h) => HadithEntry(
              bookId: bookId,
              bookName: book.name,
              number: h['number'] as int,
              arabicText: h['arabic'] as String,
              englishText: h['english'] as String,
              narrator: h['narrator'] as String,
              grade: h['grade'] as String,
              chapter: h['chapter'] as String,
            ))
        .toList();
  }

  List<HadithEntry> getHadithsByChapter(String bookId, String chapter) {
    return getHadiths(bookId).where((h) => h.chapter == chapter).toList();
  }

  List<HadithEntry> searchHadiths(String query) {
    final results = <HadithEntry>[];
    for (final bookId in _localHadiths.keys) {
      final hadiths = getHadiths(bookId);
      results.addAll(hadiths.where((h) =>
          h.englishText.toLowerCase().contains(query.toLowerCase()) ||
          h.narrator.toLowerCase().contains(query.toLowerCase()) ||
          h.chapter.toLowerCase().contains(query.toLowerCase())));
    }
    return results;
  }

  // Fetch from API (fallback to local)
  Future<List<HadithEntry>> fetchFromApi(String bookId, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.hadith.gading.dev/books/$bookId/$page'),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['data'] as List?;
        if (items != null && items.isNotEmpty) {
          final book = books.firstWhere((b) => b.id == bookId);
          return items
              .map((item) => HadithEntry(
                    bookId: bookId,
                    bookName: book.name,
                    number: item['number'] ?? 0,
                    arabicText: item['arab'] ?? '',
                    englishText: item['id'] ?? '',
                    narrator: 'Unknown',
                    grade: 'Sahih',
                    chapter: '',
                  ))
              .toList();
        }
      }
    } catch (_) {}
    return getHadiths(bookId);
  }
}
