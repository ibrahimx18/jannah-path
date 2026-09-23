import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/hijri_date.dart';
import '../settings_page.dart';
import '../services/prayer_time_service.dart';
import 'hisnul_muslim_screen.dart';
import 'hadith_library_screen.dart';
import 'prayer_tracker_screen.dart';
import 'quran_audio_screen.dart';
import 'islamic_calendar_screen.dart';
import 'mosque_finder_screen.dart';
import 'prophet_stories_screen.dart';
import 'zakat_calculator_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hijri Calendar Card
          _buildHijriCard(context, theme),
          const SizedBox(height: 12),

          // Hisnul Muslim
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.shield,
            color: const Color(0xFF1B5E20),
            title: 'Hisnul Muslim',
            subtitle: 'Fortress of the Muslim — Complete dua collection',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const HisnulMuslimScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Hadith Library
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.book_1,
            color: const Color(0xFF00695C),
            title: 'Hadith Library',
            subtitle: 'Bukhari, Muslim, Abu Dawud, Tirmidhi & more',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const HadithLibraryScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Prayer Tracker
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.tick_circle,
            color: const Color(0xFF2E7D32),
            title: 'Prayer Tracker',
            subtitle: 'Track your daily prayers & streak',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const PrayerTrackerScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Islamic Calendar
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.calendar_2,
            color: const Color(0xFF1565C0),
            title: 'Islamic Calendar',
            subtitle: 'Hijri calendar with key dates',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const IslamicCalendarScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Zakat Calculator
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.calculator,
            color: const Color(0xFFE65100),
            title: 'Zakat Calculator',
            subtitle: 'Calculate your annual Zakat (2.5%)',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const ZakatCalculatorScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Quran Audio
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.audio_square,
            color: const Color(0xFF6A1B9A),
            title: 'Quran Audio',
            subtitle: 'Listen to recitations by famous Qaris',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const QuranAudioScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Mosque Finder
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.location,
            color: const Color(0xFF0277BD),
            title: 'Mosque Finder',
            subtitle: 'Find nearby mosques & prayer facilities',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const MosqueFinderScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Stories of the Prophets
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.book,
            color: const Color(0xFF8D6E63),
            title: 'Stories of the Prophets',
            subtitle: 'Qisas al-Anbiya — Prophetic narratives',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const ProphetStoriesScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // 99 Names of Allah
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.star_1,
            color: const Color(0xFFFFD700),
            title: '99 Names of Allah',
            subtitle: 'Asma ul Husna',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const AsmaUlHusnaScreen(),
              ));
            },
          ),
          const SizedBox(height: 8),

          // Settings
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.setting,
            color: theme.colorScheme.primary,
            title: 'Settings',
            subtitle: 'City, notifications, widget, appearance',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => SettingsPage(
                  prayerService: PrayerTimeService(),
                  onCityChanged: (_) {},
                  selectedCity: '',
                  onColorChanged: () {},
                ),
              ));
            },
          ),
          const SizedBox(height: 8),

          // About
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.information,
            color: theme.colorScheme.secondary,
            title: 'About Jannah Path',
            subtitle: 'Version 5.0.0',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Jannah Path',
                applicationVersion: '5.0.0',
                applicationLegalese: 'A comprehensive Islamic companion app.\nPrayer times, Quran, Qibla, Tasbih, Hadith Library, Zakat Calculator & more.',
              );
            },
          ),
          const SizedBox(height: 8),

          // Rate
          _buildMenuCard(
            context,
            theme,
            icon: Iconsax.star,
            color: Colors.amber,
            title: 'Rate App',
            subtitle: 'Help us reach more Muslims',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Available on Play Store soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHijriCard(BuildContext context, ThemeData theme) {
    String hijriDate;
    String monthName;
    try {
      final now = DateTime.now();
      final hijri = HijriDate.fromDate(now);
      hijriDate = '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} AH';
      monthName = hijri.longMonthName;
    } catch (_) {
      hijriDate = 'Unable to load';
      monthName = '';
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1B5E20),
              const Color(0xFF0A3D0F),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Iconsax.calendar, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Hijri Calendar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              hijriDate,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Important Islamic Dates:',
              style: TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            _hijriDate('1 Muharram', 'Islamic New Year'),
            _hijriDate('10 Muharram', 'Day of Ashura'),
            _hijriDate('12 Rabi al-Awwal', 'Mawlid (Birth of Prophet ﷺ)'),
            _hijriDate('1 Ramadan', 'Start of Ramadan'),
            _hijriDate('27 Ramadan', 'Laylat al-Qadr'),
            _hijriDate('1 Shawwal', 'Eid al-Fitr'),
            _hijriDate('9 Dhu al-Hijjah', 'Day of Arafah'),
            _hijriDate('10 Dhu al-Hijjah', 'Eid al-Adha'),
          ],
        ),
      ),
    );
  }

  Widget _hijriDate(String date, String event) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Text('• ', style: TextStyle(color: Colors.white54, fontSize: 13)),
          Text(date, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          const Text(' — ', style: TextStyle(color: Colors.white54, fontSize: 13)),
          Expanded(child: Text(event, style: const TextStyle(color: Colors.white70, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    ThemeData theme, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: const Icon(Iconsax.arrow_right_3),
        onTap: onTap,
      ),
    );
  }
}

// 99 Names of Allah Screen
class AsmaUlHusnaScreen extends StatelessWidget {
  const AsmaUlHusnaScreen({super.key});

  static const List<Map<String, String>> _names = [
    {'number': '1', 'arabic': 'الرَّحْمَنُ', 'transliteration': 'Ar-Rahman', 'meaning': 'The Most Compassionate'},
    {'number': '2', 'arabic': 'الرَّحِيمُ', 'transliteration': 'Ar-Raheem', 'meaning': 'The Most Merciful'},
    {'number': '3', 'arabic': 'الْمَلِكُ', 'transliteration': 'Al-Malik', 'meaning': 'The King'},
    {'number': '4', 'arabic': 'الْقُدُّوسُ', 'transliteration': 'Al-Quddus', 'meaning': 'The Holy'},
    {'number': '5', 'arabic': 'السَّلَامُ', 'transliteration': 'As-Salam', 'meaning': 'The Source of Peace'},
    {'number': '6', 'arabic': 'الْمُؤْمِنُ', 'transliteration': 'Al-Mumin', 'meaning': 'The Guardian of Faith'},
    {'number': '7', 'arabic': 'الْمُهَيْمِنُ', 'transliteration': 'Al-Muhaymin', 'meaning': 'The Protector'},
    {'number': '8', 'arabic': 'الْعَزِيزُ', 'transliteration': 'Al-Aziz', 'meaning': 'The Almighty'},
    {'number': '9', 'arabic': 'الْجَبَّارُ', 'transliteration': 'Al-Jabbar', 'meaning': 'The Compeller'},
    {'number': '10', 'arabic': 'الْمُتَكَبِّرُ', 'transliteration': 'Al-Mutakabbir', 'meaning': 'The Majestic'},
    {'number': '11', 'arabic': 'الْخَالِقُ', 'transliteration': 'Al-Khaliq', 'meaning': 'The Creator'},
    {'number': '12', 'arabic': 'الْبَارِئُ', 'transliteration': 'Al-Bari', 'meaning': 'The Maker'},
    {'number': '13', 'arabic': 'الْمُصَوِّرُ', 'transliteration': 'Al-Musawwir', 'meaning': 'The Fashioner'},
    {'number': '14', 'arabic': 'الْغَفَّارُ', 'transliteration': 'Al-Ghaffar', 'meaning': 'The Forgiver'},
    {'number': '15', 'arabic': 'الْقَهَّارُ', 'transliteration': 'Al-Qahhar', 'meaning': 'The Subduer'},
    {'number': '16', 'arabic': 'الْوَهَّابُ', 'transliteration': 'Al-Wahhab', 'meaning': 'The Bestower'},
    {'number': '17', 'arabic': 'الرَّزَّاقُ', 'transliteration': 'Ar-Razzaq', 'meaning': 'The Provider'},
    {'number': '18', 'arabic': 'الْفَتَّاحُ', 'transliteration': 'Al-Fattah', 'meaning': 'The Opener'},
    {'number': '19', 'arabic': 'الْعَلِيمُ', 'transliteration': 'Al-Alim', 'meaning': 'The All-Knowing'},
    {'number': '20', 'arabic': 'الْقَابِضُ', 'transliteration': 'Al-Qabid', 'meaning': 'The Withholder'},
    {'number': '21', 'arabic': 'الْبَاسِطُ', 'transliteration': 'Al-Basit', 'meaning': 'The Expander'},
    {'number': '22', 'arabic': 'الْخَافِضُ', 'transliteration': 'Al-Khafid', 'meaning': 'The Abaser'},
    {'number': '23', 'arabic': 'الرَّافِعُ', 'transliteration': 'Ar-Rafi', 'meaning': 'The Exalter'},
    {'number': '24', 'arabic': 'الْمُعِزُّ', 'transliteration': 'Al-Muizz', 'meaning': 'The Bestower of Honor'},
    {'number': '25', 'arabic': 'الْمُذِلُّ', 'transliteration': 'Al-Mudhill', 'meaning': 'The Humiliator'},
    {'number': '26', 'arabic': 'السَّمِيعُ', 'transliteration': 'As-Sami', 'meaning': 'The All-Hearing'},
    {'number': '27', 'arabic': 'الْبَصِيرُ', 'transliteration': 'Al-Basir', 'meaning': 'The All-Seeing'},
    {'number': '28', 'arabic': 'الْحَكَمُ', 'transliteration': 'Al-Hakam', 'meaning': 'The Judge'},
    {'number': '29', 'arabic': 'الْعَدْلُ', 'transliteration': 'Al-Adl', 'meaning': 'The Just'},
    {'number': '30', 'arabic': 'اللَّطِيفُ', 'transliteration': 'Al-Latif', 'meaning': 'The Subtle One'},
    {'number': '31', 'arabic': 'الْخَبِيرُ', 'transliteration': 'Al-Khabir', 'meaning': 'The All-Aware'},
    {'number': '32', 'arabic': 'الْحَلِيمُ', 'transliteration': 'Al-Halim', 'meaning': 'The Forbearing'},
    {'number': '33', 'arabic': 'الْعَظِيمُ', 'transliteration': 'Al-Azim', 'meaning': 'The Magnificent'},
    {'number': '34', 'arabic': 'الْغَفُورُ', 'transliteration': 'Al-Ghafur', 'meaning': 'The All-Forgiving'},
    {'number': '35', 'arabic': 'الشَّكُورُ', 'transliteration': 'Ash-Shakur', 'meaning': 'The Appreciative'},
    {'number': '36', 'arabic': 'الْعَلِيُّ', 'transliteration': 'Al-Ali', 'meaning': 'The Most High'},
    {'number': '37', 'arabic': 'الْكَبِيرُ', 'transliteration': 'Al-Kabir', 'meaning': 'The Greatest'},
    {'number': '38', 'arabic': 'الْحَفِيظُ', 'transliteration': 'Al-Hafiz', 'meaning': 'The Preserver'},
    {'number': '39', 'arabic': 'الْمُقِيتُ', 'transliteration': 'Al-Muqit', 'meaning': 'The Sustainer'},
    {'number': '40', 'arabic': 'الْحَسِيبُ', 'transliteration': 'Al-Hasib', 'meaning': 'The Reckoner'},
    {'number': '41', 'arabic': 'الْجَلِيلُ', 'transliteration': 'Al-Jalil', 'meaning': 'The Majestic'},
    {'number': '42', 'arabic': 'الْكَرِيمُ', 'transliteration': 'Al-Karim', 'meaning': 'The Generous'},
    {'number': '43', 'arabic': 'الرَّقِيبُ', 'transliteration': 'Ar-Raqib', 'meaning': 'The Watchful'},
    {'number': '44', 'arabic': 'الْمُجِيبُ', 'transliteration': 'Al-Mujib', 'meaning': 'The Responsive'},
    {'number': '45', 'arabic': 'الْوَاسِعُ', 'transliteration': 'Al-Wasi', 'meaning': 'The All-Encompassing'},
    {'number': '46', 'arabic': 'الْحَكِيمُ', 'transliteration': 'Al-Hakim', 'meaning': 'The Wise'},
    {'number': '47', 'arabic': 'الْوَدُودُ', 'transliteration': 'Al-Wadud', 'meaning': 'The Loving'},
    {'number': '48', 'arabic': 'الْمَجِيدُ', 'transliteration': 'Al-Majid', 'meaning': 'The Glorious'},
    {'number': '49', 'arabic': 'الْبَاعِثُ', 'transliteration': 'Al-Bait', 'meaning': 'The Resurrector'},
    {'number': '50', 'arabic': 'الشَّهِيدُ', 'transliteration': 'Ash-Shahid', 'meaning': 'The Witness'},
    {'number': '51', 'arabic': 'الْحَقُّ', 'transliteration': 'Al-Haqq', 'meaning': 'The Truth'},
    {'number': '52', 'arabic': 'الْوَكِيلُ', 'transliteration': 'Al-Wakil', 'meaning': 'The Trustee'},
    {'number': '53', 'arabic': 'الْقَوِيُّ', 'transliteration': 'Al-Qawiyy', 'meaning': 'The Strong'},
    {'number': '54', 'arabic': 'الْمَتِينُ', 'transliteration': 'Al-Matin', 'meaning': 'The Firm'},
    {'number': '55', 'arabic': 'الْوَلِيُّ', 'transliteration': 'Al-Waliyy', 'meaning': 'The Protector'},
    {'number': '56', 'arabic': 'الْحَمِيدُ', 'transliteration': 'Al-Hamid', 'meaning': 'The Praised'},
    {'number': '57', 'arabic': 'الْمُحْصِي', 'transliteration': 'Al-Muhsi', 'meaning': 'The All-Enumerating'},
    {'number': '58', 'arabic': 'الْمُبْدِئُ', 'transliteration': 'Al-Mubdi', 'meaning': 'The Originator'},
    {'number': '59', 'arabic': 'الْمُعِيدُ', 'transliteration': 'Al-Muid', 'meaning': 'The Restorer'},
    {'number': '60', 'arabic': 'الْمُحْيِي', 'transliteration': 'Al-Muhyi', 'meaning': 'The Giver of Life'},
    {'number': '61', 'arabic': 'الْمُمِيتُ', 'transliteration': 'Al-Mumit', 'meaning': 'The Bringer of Death'},
    {'number': '62', 'arabic': 'الْحَيُّ', 'transliteration': 'Al-Hayy', 'meaning': 'The Ever-Living'},
    {'number': '63', 'arabic': 'الْقَيُّومُ', 'transliteration': 'Al-Qayyum', 'meaning': 'The Sustainer of All'},
    {'number': '64', 'arabic': 'الْوَاجِدُ', 'transliteration': 'Al-Wajid', 'meaning': 'The Perceiver'},
    {'number': '65', 'arabic': 'الْمَاجِدُ', 'transliteration': 'Al-Majid', 'meaning': 'The Illustrious'},
    {'number': '66', 'arabic': 'الْوَاحِدُ', 'transliteration': 'Al-Wahid', 'meaning': 'The One'},
    {'number': '67', 'arabic': 'الْأَحَدُ', 'transliteration': 'Al-Ahad', 'meaning': 'The Unique'},
    {'number': '68', 'arabic': 'السَّمَدُ', 'transliteration': 'As-Samad', 'meaning': 'The Eternal Refuge'},
    {'number': '69', 'arabic': 'الْقَادِرُ', 'transliteration': 'Al-Qadir', 'meaning': 'The Capable'},
    {'number': '70', 'arabic': 'الْمُقْتَدِرُ', 'transliteration': 'Al-Muqtadir', 'meaning': 'The Powerful'},
    {'number': '71', 'arabic': 'الْمُقَدِّمُ', 'transliteration': 'Al-Muqaddim', 'meaning': 'The Expediter'},
    {'number': '72', 'arabic': 'الْمُؤَخِّرُ', 'transliteration': 'Al-Muakhkhir', 'meaning': 'The Delayer'},
    {'number': '73', 'arabic': 'الْأَوَّلُ', 'transliteration': 'Al-Awwal', 'meaning': 'The First'},
    {'number': '74', 'arabic': 'الْآخِرُ', 'transliteration': 'Al-Akhir', 'meaning': 'The Last'},
    {'number': '75', 'arabic': 'الظَّاهِرُ', 'transliteration': 'Az-Zahir', 'meaning': 'The Manifest'},
    {'number': '76', 'arabic': 'الْبَاطِنُ', 'transliteration': 'Al-Batin', 'meaning': 'The Hidden'},
    {'number': '77', 'arabic': 'الْوَالِي', 'transliteration': 'Al-Wali', 'meaning': 'The Governor'},
    {'number': '78', 'arabic': 'الْمُتَعَالِي', 'transliteration': 'Al-Mutaali', 'meaning': 'The Most Exalted'},
    {'number': '79', 'arabic': 'الْبَرُّ', 'transliteration': 'Al-Barr', 'meaning': 'The Most Kind'},
    {'number': '80', 'arabic': 'التَّوَّابُ', 'transliteration': 'At-Tawwab', 'meaning': 'The Accepter of Repentance'},
    {'number': '81', 'arabic': 'الْمُنْتَقِمُ', 'transliteration': 'Al-Muntaqim', 'meaning': 'The Avenger'},
    {'number': '82', 'arabic': 'الْعَفُوُّ', 'transliteration': 'Al-Afuww', 'meaning': 'The Pardoner'},
    {'number': '83', 'arabic': 'الرَّؤُوفُ', 'transliteration': 'Ar-Rauf', 'meaning': 'The Compassionate'},
    {'number': '84', 'arabic': 'مَالِكُ الْمُلْكِ', 'transliteration': 'Malik-ul-Mulk', 'meaning': 'Master of the Kingdom'},
    {'number': '85', 'arabic': 'ذُو الْجَلَالِ وَالْإِكْرَامِ', 'transliteration': 'Dhul-Jalali wal-Ikram', 'meaning': 'Lord of Majesty and Bounty'},
    {'number': '86', 'arabic': 'الْمُقْسِطُ', 'transliteration': 'Al-Muqsit', 'meaning': 'The Equitable'},
    {'number': '87', 'arabic': 'الْجَامِعُ', 'transliteration': 'Al-Jami', 'meaning': 'The Gatherer'},
    {'number': '88', 'arabic': 'الْغَنِيُّ', 'transliteration': 'Al-Ghani', 'meaning': 'The Self-Sufficient'},
    {'number': '89', 'arabic': 'الْمُغْنِي', 'transliteration': 'Al-Mughni', 'meaning': 'The Enricher'},
    {'number': '90', 'arabic': 'الْمَانِعُ', 'transliteration': 'Al-Mani', 'meaning': 'The Preventer'},
    {'number': '91', 'arabic': 'الضَّارُّ', 'transliteration': 'Ad-Darr', 'meaning': 'The Distresser'},
    {'number': '92', 'arabic': 'النَّافِعُ', 'transliteration': 'An-Nafi', 'meaning': 'The Benefactor'},
    {'number': '93', 'arabic': 'النُّورُ', 'transliteration': 'An-Nur', 'meaning': 'The Light'},
    {'number': '94', 'arabic': 'الْهَادِي', 'transliteration': 'Al-Hadi', 'meaning': 'The Guide'},
    {'number': '95', 'arabic': 'الْبَدِيعُ', 'transliteration': 'Al-Badi', 'meaning': 'The Incomparable'},
    {'number': '96', 'arabic': 'الْبَاقِي', 'transliteration': 'Al-Baqi', 'meaning': 'The Everlasting'},
    {'number': '97', 'arabic': 'الْوَارِثُ', 'transliteration': 'Al-Warith', 'meaning': 'The Inheritor'},
    {'number': '98', 'arabic': 'الرَّشِيدُ', 'transliteration': 'Ar-Rashid', 'meaning': 'The Guide to the Right Path'},
    {'number': '99', 'arabic': 'الصَّبُورُ', 'transliteration': 'As-Sabur', 'meaning': 'The Patient'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _names.length,
        itemBuilder: (context, index) {
          final name = _names[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1B5E20).withOpacity(0.1),
                ),
                child: Center(
                  child: Text(
                    name['number']!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name['transliteration']!,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          name['meaning']!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    name['arabic']!,
                    style: GoogleFonts.amiri(fontSize: 22),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
