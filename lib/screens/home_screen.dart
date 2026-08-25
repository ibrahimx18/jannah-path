import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/hijri_date.dart';
import 'package:share_plus/share_plus.dart';

import '../services/quran_service.dart';
import '../services/hadith_service.dart';
import '../services/prayer_time_service.dart';
import '../services/widget_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _quranService = QuranService();
  final _hadithService = HadithService();
  final _prayerService = PrayerTimeService();
  final _widgetService = WidgetService();

  Map<String, dynamic>? _verse;
  Map<String, String>? _hadith;
  Map<String, dynamic>? _prayerTimes;
  Map<String, dynamic>? _nextPrayer;
  bool _loading = true;
  String _selectedCity = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initWidget();
    // Update countdown every second
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_prayerTimes != null && mounted) {
        setState(() {
          _nextPrayer = _prayerService.getNextPrayer(_prayerTimes!);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initWidget() async {
    try {
      await _widgetService.initialize();
    } catch (_) {}
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      _selectedCity = await _prayerService.getSavedCity() ?? 'FCT (Abuja)';

      final verse = await _quranService.getRandomVerse();
      final hadith = await _hadithService.getRandomHadith();

      Map<String, dynamic> times;

      if (PrayerTimeService.nigerianStates.containsKey(_selectedCity)) {
        times = await _prayerService.getPrayerTimesForState(_selectedCity);
      } else if (PrayerTimeService.internationalCities.containsKey(_selectedCity)) {
        final coords = PrayerTimeService.internationalCities[_selectedCity]!;
        times = await _prayerService.getPrayerTimesForCustomCity(
            _selectedCity, coords['lat']!, coords['lng']!);
      } else {
        final coords = await _prayerService.getSavedCoordinates();
        if (coords != null) {
          times = await _prayerService.getPrayerTimes(coords['lat']!, coords['lng']!);
        } else {
          _selectedCity = 'FCT (Abuja)';
          times = await _prayerService.getPrayerTimesForState('FCT (Abuja)');
        }
      }

      final next = _prayerService.getNextPrayer(times);

      setState(() {
        _verse = verse;
        _hadith = hadith;
        _prayerTimes = times;
        _nextPrayer = next;
        _loading = false;
      });

      // Save to prefs for widget
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('next_prayer', '${next['name']} - ${next['time']}');
        await prefs.setString('next_prayer_arabic', next['arabicName'] ?? '');
        await prefs.setString('next_prayer_time', next['time'] ?? '');
        final totalMin = next['totalMinutes'] as int? ?? 0;
        String tr;
        if (totalMin <= 0) { tr = 'Soon'; }
        else if (totalMin < 60) { tr = 'in $totalMin min'; }
        else { tr = 'in ${totalMin ~/ 60}h ${totalMin % 60}m'; }
        await prefs.setString('time_remaining', tr);
        await prefs.setString('prayer_fajr', times['Fajr'] ?? '');
        await prefs.setString('prayer_sunrise', times['Sunrise'] ?? '');
        await prefs.setString('prayer_dhuhr', times['Dhuhr'] ?? '');
        await prefs.setString('prayer_asr', times['Asr'] ?? '');
        await prefs.setString('prayer_maghrib', times['Maghrib'] ?? '');
        await prefs.setString('prayer_isha', times['Isha'] ?? '');
        await prefs.setString('prayer_date', DateTime.now().toIso8601String().substring(0, 10));
        await WidgetService.refreshWidget();
      } catch (_) {}
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  String _getHijriDate() {
    try {
      final now = DateTime.now();
      final hijri = HijriDate.fromDate(now);
      return '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} AH';
    } catch (_) {
      return '';
    }
  }

  String _getCountdown() {
    if (_nextPrayer == null) return '';
    final totalMin = _nextPrayer!['totalMinutes'] as int? ?? 0;
    if (totalMin <= 0) return 'Now';
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    final s = (DateTime.now().second);
    if (h > 0) {
      return '${h}h ${m}m ${s}s';
    }
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hijriDate = _getHijriDate();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            // Gradient Header
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF1B5E20),
                        const Color(0xFF0A3D0F),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        Icon(Iconsax.building_3, size: 48, color: Colors.white.withOpacity(0.9)),
                        const SizedBox(height: 8),
                        Text(
                          'Jannah Path',
                          style: GoogleFonts.amiri(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (hijriDate.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              hijriDate,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              // Next Prayer Countdown Card
              SliverToBoxAdapter(
                child: _buildNextPrayerCard(theme),
              ),

              // Prayer Times Card
              SliverToBoxAdapter(
                child: _buildPrayerTimesCard(theme),
              ),

              // Quick Access Buttons
              SliverToBoxAdapter(
                child: _buildQuickAccess(theme),
              ),

              // Daily Verse
              SliverToBoxAdapter(
                child: _verse != null ? _buildVerseCard(theme) : const SizedBox.shrink(),
              ),

              // Daily Hadith
              SliverToBoxAdapter(
                child: _hadith != null ? _buildHadithCard(theme) : const SizedBox.shrink(),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNextPrayerCard(ThemeData theme) {
    if (_nextPrayer == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1B5E20),
            const Color(0xFF2E7D32),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Next Prayer',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _nextPrayer!['name'] ?? '',
            style: GoogleFonts.amiri(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            _nextPrayer!['arabicName'] ?? '',
            style: GoogleFonts.amiri(
              fontSize: 20,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _nextPrayer!['time'] ?? '',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD700), width: 1),
            ),
            child: Text(
              _getCountdown(),
              style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (_selectedCity.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '📍 $_selectedCity',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesCard(ThemeData theme) {
    final prayers = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    final icons = {
      'Fajr': Iconsax.sun_1,
      'Sunrise': Iconsax.sun,
      'Dhuhr': Iconsax.sun_1,
      'Asr': Iconsax.cloud,
      'Maghrib': Iconsax.moon,
      'Isha': Iconsax.moon,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Iconsax.clock, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Prayer Times',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...prayers.map((prayer) {
                final isNext = _nextPrayer?['name'] == prayer;
                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isNext
                        ? theme.colorScheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icons[prayer] ?? Iconsax.radio,
                        size: 20,
                        color: isNext ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        prayer,
                        style: TextStyle(
                          fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                          fontSize: 15,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _prayerTimes?[prayer] ?? '--:--',
                        style: TextStyle(
                          fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAccess(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _quickButton(theme, Iconsax.book_1, 'Quran', const Color(0xFF1B5E20)),
          _quickButton(theme, Iconsax.direct, 'Qibla', const Color(0xFF1565C0)),
          _quickButton(theme, Iconsax.finger_scan, 'Tasbih', const Color(0xFFE65100)),
          _quickButton(theme, Iconsax.message, 'Duas', const Color(0xFF6A1B9A)),
        ],
      ),
    );
  }

  Widget _quickButton(ThemeData theme, IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildVerseCard(ThemeData theme) {
    final arabic = _verse!['arabic'] ?? '';
    final surah = _verse!['surah'] ?? '';
    final surahNum = _verse!['surahNumber'] ?? '';
    final ayahNum = _verse!['ayahNumber'] ?? '';
    final translation = _verse!['translation'] ?? '';
    final shareText = '$arabic\n\n— $surah $surahNum:$ayahNum\n\n"$translation"\n\nShared from Jannah Path';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primaryContainer.withOpacity(0.3),
                theme.colorScheme.surface,
              ],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Iconsax.book, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('Verse of the Day', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Iconsax.share, size: 20),
                    onPressed: () => Share.share(shareText),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                arabic,
                style: GoogleFonts.amiri(fontSize: 24, height: 1.8),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 12),
              Text(
                '— $surah $surahNum:$ayahNum',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (translation.toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  translation,
                  style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, height: 1.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHadithCard(ThemeData theme) {
    final hadithText = _hadith!['text'] ?? '';
    final hadithSource = _hadith!['source'] ?? '';
    final shareText = '"$hadithText"\n\n— $hadithSource\n\nShared from Jannah Path';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                theme.colorScheme.secondaryContainer.withOpacity(0.3),
                theme.colorScheme.surface,
              ],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Iconsax.message, color: theme.colorScheme.secondary),
                  const SizedBox(width: 8),
                  Text('Hadith of the Day', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Iconsax.share, size: 20),
                    onPressed: () => Share.share(shareText),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '"$hadithText"',
                style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              Text(
                '— $hadithSource',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
