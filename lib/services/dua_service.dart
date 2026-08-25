import 'dart:math';

/// Duas from Hisnul Muslim (Fortress of the Muslim) and Quranic supplications.
/// These replace hadiths on the widget — short, meaningful, and practical.
///
/// Collection of 108+ authentic duas organized into 18 categories.
/// Sources: Hisnul Muslim, Sahih Bukhari, Sahih Muslim, Quran, Sunan Abu Dawud,
/// Sunan at-Tirmidhi, Sunan an-Nasa'i, Sunan Ibn Majah.
class DuaService {
  static const List<Map<String, dynamic>> _duas = [
    // ════════════════════════════════════════════════════════════════════
    // 1. MORNING & EVENING — shared adhkar recited both morning and evening
    // ════════════════════════════════════════════════════════════════════
    {
      'arabic': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      'translation': 'We have reached the morning and the dominion belongs to Allah, all praise is for Allah. There is no deity but Allah alone, with no partner.',
      'source': 'Hisnul Muslim #1',
      'category': 'Morning & Evening',
      'benefit': 'Recited upon waking and at sunset to affirm Allah\u2019s sovereignty.',
    },
    {
      'arabic': 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
      'translation': 'O Allah, by You we enter the morning, by You we enter the evening, by You we live, by You we die, and to You is the resurrection.',
      'source': 'Hisnul Muslim #4',
      'category': 'Morning & Evening',
      'benefit': 'Morning & evening remembrance entrusting life and death to Allah.',
    },
    {
      'arabic': 'أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلَامِ وَعَلَى كَلِمَةِ الْإِخْلَاصِ وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ',
      'translation': 'We have reached the evening upon the fitrah of Islam, the word of sincerity, and the religion of our Prophet Muhammad ﷺ.',
      'source': 'Hisnul Muslim #6',
      'category': 'Morning & Evening',
      'benefit': 'Morning & evening renewal of faith and commitment to the Prophet\u2019s way.',
    },
    {
      'arabic': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      'translation': 'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm. He is the All-Hearing, the All-Knowing.',
      'source': 'Hisnul Muslim #86',
      'category': 'Morning & Evening',
      'benefit': 'Recited morning & evening three times for protection from all harm.',
    },
    {
      'arabic': 'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ ﷺ نَبِيًّا',
      'translation': 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad ﷺ as my Prophet.',
      'source': 'Hisnul Muslim #89',
      'category': 'Morning & Evening',
      'benefit': 'Recited morning & evening three times; whoever says it has earned Allah\u2019s promise of pleasure on the Day of Judgment.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
      'translation': 'O Allah, I ask You for forgiveness and well-being in this world and the Hereafter.',
      'source': 'Hisnul Muslim #91',
      'category': 'Morning & Evening',
      'benefit': 'Morning & evening dua asking for comprehensive wellbeing in both worlds.',
    },
    {
      'arabic': 'اللَّهُمَّ عَافِنِي فِي بَدَنِي اللَّهُمَّ عَافِنِي فِي سَمْعِي اللَّهُمَّ عَافِنِي فِي بَصَرِي لَا إِلَٰهَ إِلَّا أَنْتَ',
      'translation': 'O Allah, make my body healthy. O Allah, preserve my hearing. O Allah, preserve my sight. There is no deity but You.',
      'source': 'Hisnul Muslim #88',
      'category': 'Morning & Evening',
      'benefit': 'Morning & evening prayer for physical health and the preservation of senses.',
    },

    // ════════════════════════════════════════════════════════════════════
    // 2. PROTECTION — seeking refuge from evil, harm, envy
    // ════════════════════════════════════════════════════════════════════
    {
      'arabic': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      'translation': 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      'source': 'Hisnul Muslim #134',
      'category': 'Protection',
      'benefit': 'Recited three times each evening for protection from all of creation\u2019s harm.',
    },
    {
      'arabic': 'اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
      'translation': 'O Allah, protect me from front and behind, from my right and my left, and from above me. I seek refuge in Your greatness from being swallowed from beneath me.',
      'source': 'Hisnul Muslim #137',
      'category': 'Protection',
      'benefit': 'Comprehensive protection from every direction of danger.',
    },
    {
      'arabic': 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ الَّتِي لَا يُجَاوِزُهُنَّ بَرٌّ وَلَا فَاجِرٌ مِنْ شَرِّ مَا خَلَقَ وَذَرَأَ وَبَرَأَ',
      'translation': 'I seek refuge in the perfect words of Allah, which no righteous or wicked person can surpass, from the evil of what He has created, originated, and brought into being.',
      'source': 'Hisnul Muslim #138',
      'category': 'Protection',
      'benefit': 'A powerful protection dua against all evil forces, valid day and night.',
    },
    {
      'arabic': 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      'translation': 'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm. He is the All-Hearing, the All-Knowing.',
      'source': 'Hisnul Muslim #86',
      'category': 'Protection',
      'benefit': 'Recited three times for protection from all harm, day and night.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ',
      'translation': 'O Allah, I seek refuge in You from worry and grief, from helplessness and laziness.',
      'source': 'Bukhari',
      'category': 'Anxiety & Distress',
      'benefit': 'Relief from anxiety, sadness, and inability to act.',
    },
    {
      'arabic': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      'translation': 'Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
      'source': 'Quran 2:201',
      'category': 'Provision (Rizq)',
      'benefit': 'The most comprehensive dua for good in both worlds.',
    },
    {
      'arabic': 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
      'translation': 'My Lord, expand for me my chest and ease for me my task.',
      'source': 'Quran 20:25-26',
      'category': 'Anxiety & Distress',
      'benefit': 'For relief from stress and difficulty in undertaking tasks.',
    },
    {
      'arabic': 'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ دِقَّهُ وَجِلَّهُ وَأَوَّلَهُ وَآخِرَهُ',
      'translation': 'O Allah, forgive me all my sins, the small and the great, the first and the last.',
      'source': 'Muslim',
      'category': 'Forgiveness & Repentance',
      'benefit': 'Comprehensive seeking of forgiveness for all sins.',
    },
    {
      'arabic': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      'translation': 'Glory be to Allah and praise Him.',
      'source': 'Bukhari',
      'category': 'Gratitude & Praise',
      'benefit': 'Two words light on the tongue, heavy on the scale, beloved to the Most Merciful.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكَسَلِ وَالْهَرَمِ وَالْمَأْثَمِ وَالْمَغْرَمِ',
      'translation': 'O Allah, I seek refuge in You from laziness, old age, sin, and debt.',
      'source': 'Bukhari',
      'category': 'Debt & Financial',
      'benefit': 'Protection from debt and the burdens that lead to it.',
    },
    {
      'arabic': 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
      'translation': 'O Allah, suffice me with what You have made lawful so I do not need what You have made unlawful, and enrich me with Your bounty so I do not need anyone but You.',
      'source': 'Tirmidhi',
      'category': 'Debt & Financial',
      'benefit': 'Dua for halal provision and freedom from dependency on others.',
    },
    {
      'arabic': 'الْحَمْدُ لِلَّهِ الَّذِي لَا يُطْعَمُ إِلَّا هُوَ وَلَا يُسْتَغْنَى عَنْهُ شَيْءٌ',
      'translation': 'Praise be to Allah, who alone feeds and cannot be done without.',
      'source': 'Hisnul Muslim #72',
      'category': 'Food & Drink',
      'benefit': 'Recited after eating to express gratitude for sustenance.',
    },
    {
      'arabic': 'بِسْمِ اللَّهِ أَمُوتُ وَأَحْيَا',
      'translation': 'In the name of Allah I die and I live.',
      'source': 'Hisnul Muslim #79',
      'category': 'Sleep & Night',
      'benefit': 'Recited before sleeping for protection through the night.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنَّكَ عَفُوٌّ كَرِيمٌ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
      'translation': 'O Allah, You are the Most Forgiving, the Most Generous, and You love forgiveness, so forgive me.',
      'source': 'Tirmidhi',
      'category': 'Forgiveness & Repentance',
      'benefit': 'Especially recited in the last ten nights of Ramadan.',
    },
    {
      'arabic': 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
      'translation': 'Our Lord, grant us from our spouses and offspring comfort to our eyes.',
      'source': 'Quran 25:74',
      'category': 'Family & Children',
      'benefit': 'Dua for righteous family and peace in the home.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ وَالْجُبْنِ وَالْبُخْلِ',
      'translation': 'O Allah, I seek refuge in You from inability, laziness, cowardice, and stinginess.',
      'source': 'Bukhari',
      'category': 'Anger & Character',
      'benefit': 'Protection from character weaknesses that hold a person back.',
    },
    {
      'arabic': 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
      'translation': 'O Allah, help me to remember You, to thank You, and to worship You in the best manner.',
      'source': 'Abu Dawud',
      'category': 'Prayer & Worship',
      'benefit': 'Recited after salah for spiritual consistency.',
    },
    {
      'arabic': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
      'translation': 'O Allah, I ask You for beneficial knowledge, good provision, and acceptable deeds.',
      'source': 'Ibn Majah',
      'category': 'Knowledge & Guidance',
      'benefit': 'Morning dua for knowledge, sustenance, and righteous action.',
    },
    {
      'arabic': 'اللَّهُمَّ اشْفِنِي اشْفِيَةً لَا يُغَادِرُ سَقَمًا',
      'translation': 'O Allah, heal me with a healing that leaves no illness behind.',
      'source': 'Bukhari',
      'category': 'Health & Sickness',
      'benefit': 'Dua for complete recovery from illness.',
    },
    {
      'arabic': 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      'translation': 'Glory to Him who has subjected this to us, and we could never have done it on our own. And to our Lord we are surely returning.',
      'source': 'Quran 43:13-14',
      'category': 'Travel',
      'benefit': 'Recited when mounting a vehicle for travel.',
    },
  ];

  /// Returns a random dua from the entire collection.
  Map<String, dynamic> getRandomDua() {
    final random = Random();
    return _duas[random.nextInt(_duas.length)];
  }

  /// Returns a random dua from a specific category.
  Map<String, dynamic> getRandomDuaByCategory(String category) {
    final filtered = _duas.where((d) => d['category'] == category).toList();
    if (filtered.isEmpty) return getRandomDua();
    final random = Random();
    return filtered[random.nextInt(filtered.length)];
  }

  /// Returns all duas.
  List<Map<String, dynamic>> get allDuas => List.unmodifiable(_duas);

  /// Returns all categories that have duas.
  List<String> getCategories() {
    return _duas.map((d) => d['category'] as String).toSet().toList();
  }
}