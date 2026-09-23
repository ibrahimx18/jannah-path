import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PrayerTrackerService {
  static const String _key = 'prayer_tracker';
  static const String _streakKey = 'prayer_streak';

  // Prayer names
  static const List<String> prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  static const List<String> prayerArabic = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

  // Get today's date key
  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  // Load prayer records
  Future<Map<String, dynamic>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data != null) {
      return json.decode(data) as Map<String, dynamic>;
    }
    return {};
  }

  // Get prayers for a specific date
  Future<Map<String, bool>> getPrayersForDate(DateTime date) async {
    final records = await loadRecords();
    final key = _dateKey(date);
    final dayData = records[key];
    if (dayData is Map<String, dynamic>) {
      return dayData.map((k, v) => MapEntry(k, v as bool));
    }
    return {for (var p in prayers) p: false};
  }

  // Toggle prayer status
  Future<void> togglePrayer(DateTime date, String prayer, bool prayed) async {
    final records = await loadRecords();
    final key = _dateKey(date);
    if (records[key] == null) {
      records[key] = <String, dynamic>{};
    }
    (records[key] as Map<String, dynamic>)[prayer] = prayed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(records));
    await _updateStreak();
  }

  // Calculate streak
  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  Future<void> _updateStreak() async {
    final records = await loadRecords();
    int streak = 0;
    DateTime date = DateTime.now();
    // Count backwards from today
    while (true) {
      final key = _dateKey(date);
      final dayData = records[key];
      if (dayData is Map<String, dynamic>) {
        bool allPrayed = prayers.every((p) => dayData[p] == true);
        if (allPrayed) {
          streak++;
          date = date.subtract(const Duration(days: 1));
          continue;
        }
      }
      break;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakKey, streak);
  }

  // Get last 7 days stats
  Future<List<DayStat>> getLast7Days() async {
    final records = await loadRecords();
    final stats = <DayStat>[];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final key = _dateKey(date);
      final dayData = records[key];
      int count = 0;
      if (dayData is Map<String, dynamic>) {
        for (var p in prayers) {
          if (dayData[p] == true) count++;
        }
      }
      stats.add(DayStat(date: date, count: count, total: 5));
    }
    return stats;
  }

  // Get monthly stats
  Future<int> getMonthCompletion() async {
    final records = await loadRecords();
    int totalPrayers = 0;
    int prayedPrayers = 0;
    final now = DateTime.now();
    for (int d = 1; d <= now.day; d++) {
      final date = DateTime(now.year, now.month, d);
      final key = _dateKey(date);
      final dayData = records[key];
      if (dayData is Map<String, dynamic>) {
        totalPrayers += 5;
        for (var p in prayers) {
          if (dayData[p] == true) prayedPrayers++;
        }
      }
    }
    if (totalPrayers == 0) return 0;
    return ((prayedPrayers / totalPrayers) * 100).round();
  }
}

class DayStat {
  final DateTime date;
  final int count;
  final int total;
  const DayStat({required this.date, required this.count, required this.total});
}

class PrayerTrackerScreen extends StatefulWidget {
  const PrayerTrackerScreen({super.key});

  @override
  State<PrayerTrackerScreen> createState() => _PrayerTrackerScreenState();
}

class _PrayerTrackerScreenState extends State<PrayerTrackerScreen> {
  final _service = PrayerTrackerService();
  Map<String, bool> _todayPrayers = {};
  int _streak = 0;
  List<DayStat> _weekStats = [];
  int _monthCompletion = 0;
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prayers = await _service.getPrayersForDate(_selectedDate);
    final streak = await _service.getStreak();
    final weekStats = await _service.getLast7Days();
    final monthComp = await _service.getMonthCompletion();
    setState(() {
      _todayPrayers = prayers;
      _streak = streak;
      _weekStats = weekStats;
      _monthCompletion = monthComp;
      _loading = false;
    });
  }

  Future<void> _togglePrayer(String prayer) async {
    final newValue = !(_todayPrayers[prayer] ?? false);
    await _service.togglePrayer(_selectedDate, prayer, newValue);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Tracker')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Date display
            Text(
              _selectedDate.day == DateTime.now().day ? 'Today' : _dateLabel(_selectedDate),
              style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Streak card
            _buildStreakCard(theme),
            const SizedBox(height: 20),
            // Today's prayers
            _buildPrayerList(theme),
            const SizedBox(height: 20),
            // Week stats
            _buildWeekStats(theme),
            const SizedBox(height: 20),
            // Month progress
            _buildMonthProgress(theme),
          ],
        ),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildStreakCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFE65100), const Color(0xFFBF360C)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE65100).withOpacity(0.3),
            blurRadius: 12, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.local_fire_department, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          Text('$_streak', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
          Text('Day Streak', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
          const SizedBox(height: 4),
          Text('All 5 prayers completed in a day to extend streak',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildPrayerList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Today\'s Prayers',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...PrayerTrackerService.prayers.asMap().entries.map((entry) {
          final i = entry.key;
          final prayer = entry.value;
          final arabic = PrayerTrackerService.prayerArabic[i];
          final isPrayed = _todayPrayers[prayer] ?? false;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isPrayed
                      ? const Color(0xFF1B5E20).withOpacity(0.15)
                      : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPrayed ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isPrayed ? const Color(0xFF1B5E20) : Colors.grey,
                  size: 28,
                ),
              ),
              title: Text(prayer, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(arabic, style: GoogleFonts.amiri(fontSize: 16)),
              trailing: Switch(
                value: isPrayed,
                onChanged: (_) => _togglePrayer(prayer),
                activeColor: const Color(0xFF1B5E20),
              ),
              onTap: () => _togglePrayer(prayer),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWeekStats(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Last 7 Days', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _weekStats.map((stat) {
            final dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][stat.date.weekday - 1];
            final pct = stat.count / stat.total;
            return Column(
              children: [
                Text(dayName, style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        value: pct,
                        color: pct == 1.0 ? const Color(0xFF1B5E20) : const Color(0xFFFFD700),
                        backgroundColor: Colors.grey[300],
                        strokeWidth: 4,
                      ),
                    ),
                    Text('${stat.count}/5', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMonthProgress(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This Month', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text('$_monthCompletion%', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
              const SizedBox(height: 4),
              Text('Prayer completion this month', style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _monthCompletion / 100,
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                color: const Color(0xFF1B5E20),
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
