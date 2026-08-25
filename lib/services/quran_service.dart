import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class QuranService {
  static const String _baseUrl = 'https://api.alquran.cloud/v1';
  static const String _cacheKey = 'cached_quran_verses';

  // 60+ well-known Quranic verses (Arabic + English) for offline variety
  static const List<Map<String, dynamic>> _localVerses = [
    {
      'arabic': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'translation': 'In the name of Allah, the Most Gracious, the Most Merciful',
      'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 1, 'surahArabic': 'الفاتحة',
    },
    {
      'arabic': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      'translation': 'All praise is due to Allah, Lord of the worlds',
      'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 2, 'surahArabic': 'الفاتحة',
    },
    {
      'arabic': 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      'translation': 'It is You we worship and You we ask for help',
      'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 5, 'surahArabic': 'الفاتحة',
    },
    {
      'arabic': 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
      'translation': 'Guide us to the straight path',
      'surah': 'Al-Fatiha', 'surahNumber': 1, 'ayahNumber': 6, 'surahArabic': 'الفاتحة',
    },
    {
      'arabic': 'ذَٰلِكَ الْكِتَابُ لَا رَيْبَ فِيهِ هُدًى لِّلْمُتَّقِينَ',
      'translation': 'This is the Book about which there is no doubt, a guidance for those conscious of Allah',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 2, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'إِنَّ اللَّهَ لَا يُضِيعُ أَجْرَ الْمُحْسِنِينَ',
      'translation': 'Indeed, Allah does not waste the reward of the doers of good',
      'surah': 'Hud', 'surahNumber': 11, 'ayahNumber': 115, 'surahArabic': 'هود',
    },
    {
      'arabic': 'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      'translation': 'Indeed, with hardship comes ease',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 6, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
      'translation': 'So indeed, with hardship comes ease',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 5, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'وَقُل رَّبِّ زِدْنِي عِلْمًا',
      'translation': 'And say: My Lord, increase me in knowledge',
      'surah': 'Ta-Ha', 'surahNumber': 20, 'ayahNumber': 114, 'surahArabic': 'طه',
    },
    {
      'arabic': 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
      'translation': 'Indeed, Allah is with the patient',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 153, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'لَا إِكْرَاهَ فِي الدِّينِ',
      'translation': 'There shall be no compulsion in religion',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 256, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
      'translation': 'Allah - there is no deity except Him, the Ever-Living, the Sustainer of existence',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 255, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا',
      'translation': 'And whoever fears Allah, He will make for him a way out',
      'surah': 'At-Talaq', 'surahNumber': 65, 'ayahNumber': 2, 'surahArabic': 'الطلاق',
    },
    {
      'arabic': 'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مِنْ أَمْرِهِ يُسْرًا',
      'translation': 'And whoever fears Allah, He will make for him ease in his affair',
      'surah': 'At-Talaq', 'surahNumber': 65, 'ayahNumber': 4, 'surahArabic': 'الطلاق',
    },
    {
      'arabic': 'وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
      'translation': 'And whoever relies upon Allah, then He is sufficient for him',
      'surah': 'At-Talaq', 'surahNumber': 65, 'ayahNumber': 3, 'surahArabic': 'الطلاق',
    },
    {
      'arabic': 'إِنَّ اللَّهَ يُحِبُّ التَّوَّابِينَ وَيُحِبُّ الْمُتَطَهِّرِينَ',
      'translation': 'Indeed, Allah loves those who are constantly repentant and loves those who purify themselves',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 222, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَأَحْسِنُوا إِنَّ اللَّهَ يُحِبُّ الْمُحْسِنِينَ',
      'translation': 'And do good, indeed Allah loves the doers of good',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 195, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'إِنَّ اللَّهَ يُحِبُّ الَّذِينَ يَتُوبُونَ',
      'translation': 'Indeed, Allah loves those who repent',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 222, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَاللَّهُ خَيْرُ الرَّازِقِينَ',
      'translation': 'And Allah is the best of providers',
      'surah': 'Al-Jumu\'ah', 'surahNumber': 62, 'ayahNumber': 11, 'surahArabic': 'الجمعة',
    },
    {
      'arabic': 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      'translation': 'Sufficient for us is Allah, and He is the best disposer of affairs',
      'surah': 'Al Imran', 'surahNumber': 3, 'ayahNumber': 173, 'surahArabic': 'آل عمران',
    },
    {
      'arabic': 'إِنَّ رَحْمَتَ اللَّهِ قَرِيبٌ مِّنَ الْمُحْسِنِينَ',
      'translation': 'Indeed, the mercy of Allah is near to the doers of good',
      'surah': 'Al-A\'raf', 'surahNumber': 7, 'ayahNumber': 56, 'surahArabic': 'الأعراف',
    },
    {
      'arabic': 'وَبَشِّرِ الصَّابِرِينَ',
      'translation': 'And give good tidings to the patient',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 155, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً',
      'translation': 'Our Lord, give us in this world good and in the Hereafter good',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 201, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا',
      'translation': 'Our Lord, do not impose blame upon us if we forget or err',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 286, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
      'translation': 'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers',
      'surah': 'Al-A\'raf', 'surahNumber': 7, 'ayahNumber': 23, 'surahArabic': 'الأعراف',
    },
    {
      'arabic': 'وَالْعَصْرِ ۖ إِنَّ الْإِنسَانَ لَفِي خُسْرٍ',
      'translation': 'By time, indeed mankind is in loss',
      'surah': 'Al-Asr', 'surahNumber': 103, 'ayahNumber': 1, 'surahArabic': 'العصر',
    },
    {
      'arabic': 'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ',
      'translation': 'Except for those who believe and do righteous deeds',
      'surah': 'Al-Asr', 'surahNumber': 103, 'ayahNumber': 3, 'surahArabic': 'العصر',
    },
    {
      'arabic': 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
      'translation': 'Indeed, We have granted you al-Kawthar',
      'surah': 'Al-Kawthar', 'surahNumber': 108, 'ayahNumber': 1, 'surahArabic': 'الكوثر',
    },
    {
      'arabic': 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
      'translation': 'So pray to your Lord and sacrifice',
      'surah': 'Al-Kawthar', 'surahNumber': 108, 'ayahNumber': 2, 'surahArabic': 'الكوثر',
    },
    {
      'arabic': 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      'translation': 'Say: He is Allah, the One',
      'surah': 'Al-Ikhlas', 'surahNumber': 112, 'ayahNumber': 1, 'surahArabic': 'الإخلاص',
    },
    {
      'arabic': 'اللَّهُ الصَّمَدُ',
      'translation': 'Allah, the Eternal Refuge',
      'surah': 'Al-Ikhlas', 'surahNumber': 112, 'ayahNumber': 2, 'surahArabic': 'الإخلاص',
    },
    {
      'arabic': 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      'translation': 'He neither begets nor is born',
      'surah': 'Al-Ikhlas', 'surahNumber': 112, 'ayahNumber': 3, 'surahArabic': 'الإخلاص',
    },
    {
      'arabic': 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      'translation': 'And there is none comparable to Him',
      'surah': 'Al-Ikhlas', 'surahNumber': 112, 'ayahNumber': 4, 'surahArabic': 'الإخلاص',
    },
    {
      'arabic': 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
      'translation': 'When the victory of Allah has come and the conquest',
      'surah': 'An-Nasr', 'surahNumber': 110, 'ayahNumber': 1, 'surahArabic': 'النصر',
    },
    {
      'arabic': 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ',
      'translation': 'Then exalt with praise of your Lord and ask His forgiveness',
      'surah': 'An-Nasr', 'surahNumber': 110, 'ayahNumber': 3, 'surahArabic': 'النصر',
    },
    {
      'arabic': 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      'translation': 'Say: I seek refuge in the Lord of mankind',
      'surah': 'An-Nas', 'surahNumber': 114, 'ayahNumber': 1, 'surahArabic': 'الناس',
    },
    {
      'arabic': 'مَلِكِ النَّاسِ',
      'translation': 'The Sovereign of mankind',
      'surah': 'An-Nas', 'surahNumber': 114, 'ayahNumber': 2, 'surahArabic': 'الناس',
    },
    {
      'arabic': 'إِلَٰهِ النَّاسِ',
      'translation': 'The God of mankind',
      'surah': 'An-Nas', 'surahNumber': 114, 'ayahNumber': 3, 'surahArabic': 'الناس',
    },
    {
      'arabic': 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
      'translation': 'From the evil of the retreating whisperer',
      'surah': 'An-Nas', 'surahNumber': 114, 'ayahNumber': 4, 'surahArabic': 'الناس',
    },
    {
      'arabic': 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
      'translation': 'Say: I seek refuge in the Lord of daybreak',
      'surah': 'Al-Falaq', 'surahNumber': 113, 'ayahNumber': 1, 'surahArabic': 'الفلق',
    },
    {
      'arabic': 'مِن شَرِّ مَا خَلَقَ',
      'translation': 'From the evil of that which He created',
      'surah': 'Al-Falaq', 'surahNumber': 113, 'ayahNumber': 2, 'surahArabic': 'الفلق',
    },
    {
      'arabic': 'تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ',
      'translation': 'Perish the hands of Abu Lahab, and perish he',
      'surah': 'Al-Masad', 'surahNumber': 111, 'ayahNumber': 1, 'surahArabic': 'المسد',
    },
    {
      'arabic': 'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ',
      'translation': 'Have you not seen how your Lord dealt with the companions of the elephant?',
      'surah': 'Al-Fil', 'surahNumber': 105, 'ayahNumber': 1, 'surahArabic': 'الفيل',
    },
    {
      'arabic': 'أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ',
      'translation': 'Did We not expand for you your breast?',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 1, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'وَوَضَعْنَا عَنكَ وِزْرَكَ',
      'translation': 'And We removed from you your burden',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 2, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'وَرَفَعْنَا لَكَ ذِكْرَكَ',
      'translation': 'And We raised high for you your repute',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 4, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'فَإِذَا فَرَغْتَ فَانصَبْ',
      'translation': 'So when you have finished, stand up for worship',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 7, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'وَإِلَى رَبِّكَ فَارْغَب',
      'translation': 'And to your Lord, direct your longing',
      'surah': 'Ash-Sharh', 'surahNumber': 94, 'ayahNumber': 8, 'surahArabic': 'الشرح',
    },
    {
      'arabic': 'إِنَّا أَنزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ',
      'translation': 'Indeed, We sent it down during the Night of Decree',
      'surah': 'Al-Qadr', 'surahNumber': 97, 'ayahNumber': 1, 'surahArabic': 'القدر',
    },
    {
      'arabic': 'لَيْلَةُ الْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ',
      'translation': 'The Night of Decree is better than a thousand months',
      'surah': 'Al-Qadr', 'surahNumber': 97, 'ayahNumber': 3, 'surahArabic': 'القدر',
    },
    {
      'arabic': 'سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ',
      'translation': 'Peace it is until the emergence of dawn',
      'surah': 'Al-Qadr', 'surahNumber': 97, 'ayahNumber': 5, 'surahArabic': 'القدر',
    },
    {
      'arabic': 'وَالشَّمْسِ وَضُحَاهَا',
      'translation': 'By the sun and its brightness',
      'surah': 'Ash-Shams', 'surahNumber': 91, 'ayahNumber': 1, 'surahArabic': 'الشمس',
    },
    {
      'arabic': 'قَدْ أَفْلَحَ مَن زَكَّاهَا',
      'translation': 'He has succeeded who purifies it',
      'surah': 'Ash-Shams', 'surahNumber': 91, 'ayahNumber': 9, 'surahArabic': 'الشمس',
    },
    {
      'arabic': 'وَقَدْ خَابَ مَن دَسَّاهَا',
      'translation': 'And he has failed who instills it with corruption',
      'surah': 'Ash-Shams', 'surahNumber': 91, 'ayahNumber': 10, 'surahArabic': 'الشمس',
    },
    {
      'arabic': 'وَالضُّحَىٰ ۖ وَاللَّيْلِ إِذَا سَجَىٰ',
      'translation': 'By the morning brightness, and by the night when it covers in stillness',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 1, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَىٰ',
      'translation': 'Your Lord has not abandoned you, nor has He become displeased',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 3, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'وَلَلْآخِرَةُ خَيْرٌ لَّكَ مِنَ الْأُولَىٰ',
      'translation': 'And the Hereafter is better for you than the present life',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 4, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'أَلَمْ يَجِدْكَ يَتِيمًا فَآوَىٰ',
      'translation': 'Did He not find you an orphan and give you shelter?',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 6, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'فَأَمَّا الْيَتِيمَ فَلَا تَقْهَرْ',
      'translation': 'So as for the orphan, do not oppress him',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 9, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'وَأَمَّا السَّائِلَ فَلَا تَنْهَرْ',
      'translation': 'And as for the petitioner, do not repel him',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 10, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'وَأَمَّا بِنِعْمَةِ رَبِّكَ فَحَدِّثْ',
      'translation': 'But as for the favor of your Lord, report it',
      'surah': 'Ad-Duha', 'surahNumber': 93, 'ayahNumber': 11, 'surahArabic': 'الضحى',
    },
    {
      'arabic': 'إِنَّا أَرْسَلْنَاكَ شَاهِدًا وَمُبَشِّرًا وَنَذِيرًا',
      'translation': 'Indeed, We have sent you as a witness, a bringer of good tidings, and a warner',
      'surah': 'Al-Fath', 'surahNumber': 48, 'ayahNumber': 8, 'surahArabic': 'الفتح',
    },
    {
      'arabic': 'إِنَّا فَتَحْنَا لَكَ فَتْحًا مُّبِينًا',
      'translation': 'Indeed, We have given you a clear conquest',
      'surah': 'Al-Fath', 'surahNumber': 48, 'ayahNumber': 1, 'surahArabic': 'الفتح',
    },
    {
      'arabic': 'لَّا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
      'translation': 'Allah does not burden a soul beyond that it can bear',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 286, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'translation': 'Unquestionably, by the remembrance of Allah hearts are assured',
      'surah': 'Ar-Ra\'d', 'surahNumber': 13, 'ayahNumber': 28, 'surahArabic': 'الرعد',
    },
    {
      'arabic': 'إِنَّ اللَّهَ نَصِيرُ الَّذِينَ آمَنُوا',
      'translation': 'Indeed, Allah is the ally of those who believe',
      'surah': 'Al-Hajj', 'surahNumber': 22, 'ayahNumber': 38, 'surahArabic': 'الحج',
    },
    {
      'arabic': 'وَمَن جَاهَدَ فَإِنَّمَا يُجَاهِدُ لِنَفْسِهِ',
      'translation': 'And whoever strives, he strives only for himself',
      'surah': 'Al-Ankabut', 'surahNumber': 29, 'ayahNumber': 6, 'surahArabic': 'العنكبوت',
    },
    {
      'arabic': 'إِنَّ أَكْرَمَكُمْ عِندَ اللَّهِ أَتْقَاكُمْ',
      'translation': 'Indeed, the most noble of you in the sight of Allah is the most righteous of you',
      'surah': 'Al-Hujurat', 'surahNumber': 49, 'ayahNumber': 13, 'surahArabic': 'الحجرات',
    },
    {
      'arabic': 'إِنَّمَا الْمُؤْمِنُونَ إِخْوَةٌ',
      'translation': 'The believers are but brothers',
      'surah': 'Al-Hujurat', 'surahNumber': 49, 'ayahNumber': 10, 'surahArabic': 'الحجرات',
    },
    {
      'arabic': 'وَقُولُوا لِلنَّاسِ حُسْنًا',
      'translation': 'And speak to people good words',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 83, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَافْعَلُوا الْخَيْرَ لَعَلَّكُمْ تُفْلِحُونَ',
      'translation': 'And do good that you may succeed',
      'surah': 'Al-Hajj', 'surahNumber': 22, 'ayahNumber': 77, 'surahArabic': 'الحج',
    },
    {
      'arabic': 'وَلَا تَيْأَسُوا مِن رَّوْحِ اللَّهِ',
      'translation': 'And do not despair of relief from Allah',
      'surah': 'Yusuf', 'surahNumber': 12, 'ayahNumber': 87, 'surahArabic': 'يوسف',
    },
    {
      'arabic': 'إِنَّهُ لَا يَيْأَسُ مِن رَّوْحِ اللَّهِ إِلَّا الْقَوْمُ الْكَافِرُونَ',
      'translation': 'Indeed, no one despairs of relief from Allah except the disbelieving people',
      'surah': 'Yusuf', 'surahNumber': 12, 'ayahNumber': 87, 'surahArabic': 'يوسف',
    },
    {
      'arabic': 'نِصْفُهُ أَوِ انقُصْ مِنْهُ قَلِيلًا',
      'translation': 'Half of it, or subtract from it a little',
      'surah': 'Al-Muzzammil', 'surahNumber': 73, 'ayahNumber': 3, 'surahArabic': 'المزمل',
    },
    {
      'arabic': 'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
      'translation': 'And seek help through patience and prayer',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 45, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'رَبِّ اشْرَحْ لِي صَدْرِي',
      'translation': 'My Lord, expand for me my breast',
      'surah': 'Ta-Ha', 'surahNumber': 20, 'ayahNumber': 25, 'surahArabic': 'طه',
    },
    {
      'arabic': 'وَيَسِّرْ لِي أَمْرِي',
      'translation': 'And ease for me my task',
      'surah': 'Ta-Ha', 'surahNumber': 20, 'ayahNumber': 26, 'surahArabic': 'طه',
    },
    {
      'arabic': 'وَاحْلُلْ عُقْدَةً مِّن لِّسَانِي',
      'translation': 'And untie the knot from my tongue',
      'surah': 'Ta-Ha', 'surahNumber': 20, 'ayahNumber': 27, 'surahArabic': 'طه',
    },
    {
      'arabic': 'يَسَّرْنَا الْقُرْآنَ لِلذِّكْرِ فَهَلْ مِن مُّدَّكِرٍ',
      'translation': 'And We have certainly made the Quran easy for remembrance, so is there any who will remember?',
      'surah': 'Al-Qamar', 'surahNumber': 54, 'ayahNumber': 17, 'surahArabic': 'القمر',
    },
    {
      'arabic': 'كُتِبَ عَلَيْكُمُ الصِّيَامُ',
      'translation': 'Fasting has been prescribed upon you',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 183, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ',
      'translation': 'The month of Ramadhan is that in which was revealed the Quran',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 185, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ',
      'translation': 'And when My servants ask you concerning Me, indeed I am near',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 186, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
      'translation': 'I respond to the invocation of the supplicant when he calls upon Me',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 186, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ',
      'translation': 'And establish prayer and give zakah',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 43, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
      'translation': 'Indeed, prayer has been decreed upon the believers at determined times',
      'surah': 'An-Nisa', 'surahNumber': 4, 'ayahNumber': 103, 'surahArabic': 'النساء',
    },
    {
      'arabic': 'وَأَن لَّيْسَ لِلْإِنسَانِ إِلَّا مَا سَعَىٰ',
      'translation': 'And that there is not for man except that for which he strives',
      'surah': 'An-Najm', 'surahNumber': 53, 'ayahNumber': 39, 'surahArabic': 'النجم',
    },
    {
      'arabic': 'وَأَنَّ سَعْيَهُ سَوْفَ يُرَىٰ',
      'translation': 'And that his effort will be seen',
      'surah': 'An-Najm', 'surahNumber': 53, 'ayahNumber': 40, 'surahArabic': 'النجم',
    },
    {
      'arabic': 'ثُمَّ يُجْزَاهُ جَزَاءً الْأَوْفَىٰ',
      'translation': 'Then he will be recompensed with the fullest reward',
      'surah': 'An-Najm', 'surahNumber': 53, 'ayahNumber': 41, 'surahArabic': 'النجم',
    },
    {
      'arabic': 'وَبِالْوَالِدَيْنِ إِحْسَانًا',
      'translation': 'And be good to parents',
      'surah': 'Al-Isra', 'surahNumber': 17, 'ayahNumber': 23, 'surahArabic': 'الإسراء',
    },
    {
      'arabic': 'وَقَضَىٰ رَبُّكَ أَلَّا تَعْبُدُوا إِلَّا إِيَّاهُ',
      'translation': 'And your Lord has decreed that you not worship except Him',
      'surah': 'Al-Isra', 'surahNumber': 17, 'ayahNumber': 23, 'surahArabic': 'الإسراء',
    },
    {
      'arabic': 'وَقُل لِّعِبَادِي يَقُولُوا الَّتِي هِيَ أَحْسَنُ',
      'translation': 'And tell My servants to say that which is best',
      'surah': 'Al-Isra', 'surahNumber': 17, 'ayahNumber': 53, 'surahArabic': 'الإسراء',
    },
    {
      'arabic': 'إِنَّ هَٰذَا لَهُوَ الْقَوْلُ الْفَصْلُ',
      'translation': 'Indeed, this is the decisive statement',
      'surah': 'An-Najm', 'surahNumber': 53, 'ayahNumber': 13, 'surahArabic': 'النجم',
    },
    {
      'arabic': 'وَمَا خَلَقْتُ الْجِنَّ وَالْإِنسَ إِلَّا لِيَعْبُدُونِ',
      'translation': 'And I did not create the jinn and mankind except to worship Me',
      'surah': 'Adh-Dhariyat', 'surahNumber': 51, 'ayahNumber': 56, 'surahArabic': 'الذاريات',
    },
    {
      'arabic': 'مَا يَفْتَحِ اللَّهُ لِلنَّاسِ مِن رَّحْمَةٍ فَلَا مُمْسِكَ لَهَا',
      'translation': 'Whatever Allah grants to people of mercy, none can withhold it',
      'surah': 'Fatir', 'surahNumber': 35, 'ayahNumber': 2, 'surahArabic': 'فاطر',
    },
    {
      'arabic': 'وَمَا بِكُم مِّن نِّعْمَةٍ فَمِنَ اللَّهِ',
      'translation': 'And whatever you have of favor, it is from Allah',
      'surah': 'An-Nahl', 'surahNumber': 16, 'ayahNumber': 53, 'surahArabic': 'النحل',
    },
    {
      'arabic': 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      'translation': 'So remember Me, I will remember you. And be grateful to Me and do not deny Me',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 152, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'وَلَا تَمُوتُنَّ إِلَّا وَأَنتُم مُّسْلِمُونَ',
      'translation': 'And do not die except while you are Muslims',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 132, 'surahArabic': 'البقرة',
    },
    {
      'arabic': 'يَا أَيَّتُهَا النَّفْسُ الْمُطْمَئِنَّةُ',
      'translation': 'O reassured soul',
      'surah': 'Al-Fajr', 'surahNumber': 89, 'ayahNumber': 27, 'surahArabic': 'الفجر',
    },
    {
      'arabic': 'ارْجِعِي إِلَىٰ رَبِّكِ رَاضِيَةً مَّرْضِيَّةً',
      'translation': 'Return to your Lord, well-pleased and pleasing',
      'surah': 'Al-Fajr', 'surahNumber': 89, 'ayahNumber': 28, 'surahArabic': 'الفجر',
    },
    {
      'arabic': 'فَادْخُلِي فِي عِبَادِي',
      'translation': 'Enter among My servants',
      'surah': 'Al-Fajr', 'surahNumber': 89, 'ayahNumber': 29, 'surahArabic': 'الفجر',
    },
    {
      'arabic': 'وَادْخُلِي جَنَّتِي',
      'translation': 'And enter My Paradise',
      'surah': 'Al-Fajr', 'surahNumber': 89, 'ayahNumber': 30, 'surahArabic': 'الفجر',
    },
    {
      'arabic': 'وَالْفَجْرِ ۖ وَلَيَالٍ عَشْرٍ',
      'translation': 'By the dawn, and by the ten nights',
      'surah': 'Al-Fajr', 'surahNumber': 89, 'ayahNumber': 1, 'surahArabic': 'الفجر',
    },
    {
      'arabic': 'إِنَّ رَبَّكَ هُوَ الْخَلَّاقُ الْعَلِيمُ',
      'translation': 'Indeed, your Lord is the Creator, the Knowing',
      'surah': 'Al-Hijr', 'surahNumber': 15, 'ayahNumber': 86, 'surahArabic': 'الحجر',
    },
    {
      'arabic': 'وَنَزَّلْنَا مِنَ السَّمَاءِ بَرَكَاتٍ',
      'translation': 'And We sent down from the sky blessed rain',
      'surah': 'Qaf', 'surahNumber': 50, 'ayahNumber': 9, 'surahArabic': 'ق',
    },
    {
      'arabic': 'كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ',
      'translation': 'Every soul will taste death',
      'surah': 'Al Imran', 'surahNumber': 3, 'ayahNumber': 185, 'surahArabic': 'آل عمران',
    },
    {
      'arabic': 'وَإِنَّ اللَّهَ لَذُو فَضْلٍ عَلَى النَّاسِ وَلَٰكِنَّ أَكْثَرَ النَّاسِ لَا يَشْكُرُونَ',
      'translation': 'And indeed Allah is full of bounty to people, but most people do not show gratitude',
      'surah': 'Al-Baqarah', 'surahNumber': 2, 'ayahNumber': 243, 'surahArabic': 'البقرة',
    },
  ];

  /// Fetch a random verse — tries API first, falls back to rich local collection
  Future<Map<String, dynamic>> getRandomVerse() async {
    try {
      final random = Random();
      // 50% chance: use API, 50%: use local (ensures variety even offline)
      if (random.nextBool()) {
        final verse = await _fetchFromApi();
        if (verse != null) {
          await _cacheVerse(verse);
          return verse;
        }
      }
      // Use local collection
      final verse = Map<String, dynamic>.from(_localVerses[random.nextInt(_localVerses.length)]);
      await _cacheVerse(verse);
      return verse;
    } catch (e) {
      return _getLocalVerse();
    }
  }

  Future<Map<String, dynamic>?> _fetchFromApi() async {
    try {
      final random = Random();
      final surahNumber = random.nextInt(114) + 1;

      final surahResponse = await http.get(
        Uri.parse('$_baseUrl/surah/$surahNumber'),
      ).timeout(const Duration(seconds: 5));

      if (surahResponse.statusCode != 200) return null;

      final surahData = json.decode(surahResponse.body)['data'] as Map<String, dynamic>;
      final ayahCount = surahData['numberOfAyahs'] as int;
      final ayahNumber = random.nextInt(ayahCount) + 1;

      final arabicResponse = await http.get(
        Uri.parse('$_baseUrl/ayah/$surahNumber:$ayahNumber'),
      ).timeout(const Duration(seconds: 5));

      if (arabicResponse.statusCode != 200) return null;

      final arabicData = json.decode(arabicResponse.body)['data'] as Map<String, dynamic>;

      String translation = '';
      try {
        final transResponse = await http.get(
          Uri.parse('$_baseUrl/ayah/$surahNumber:$ayahNumber/en.sahih'),
        ).timeout(const Duration(seconds: 5));
        if (transResponse.statusCode == 200) {
          final transData = json.decode(transResponse.body)['data'] as Map<String, dynamic>;
          translation = transData['text'] as String;
        }
      } catch (_) {}

      return <String, dynamic>{
        'arabic': arabicData['text'] as String,
        'translation': translation,
        'surah': surahData['englishName'] as String,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'surahArabic': surahData['name'] as String,
      };
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> _getLocalVerse() {
    final random = Random();
    return Map<String, dynamic>.from(_localVerses[random.nextInt(_localVerses.length)]);
  }

  Future<void> _cacheVerse(Map<String, dynamic> verse) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = prefs.getStringList(_cacheKey) ?? [];
    cache.insert(0, json.encode(verse));
    if (cache.length > 50) cache.removeLast();
    await prefs.setStringList(_cacheKey, cache);
  }
}
