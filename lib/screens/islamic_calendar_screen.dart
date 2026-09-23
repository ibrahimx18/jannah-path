import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/hijri_date.dart';

class IslamicCalendarScreen extends StatefulWidget {
  const IslamicCalendarScreen({super.key});

  @override
  State<IslamicCalendarScreen> createState() => _IslamicCalendarScreenState();
}

class _IslamicCalendarScreenState extends State<IslamicCalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  late HijriDate _hijriDate;

  // Islamic months
  static const List<String> _hijriMonths = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Sha\'ban',
    'Ramadan', 'Shawwal', 'Dhu al-Qa\'dah', 'Dhu al-Hijjah'
  ];

  static const List<String> _hijriMonthsArabic = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
    'جمادى الأولى', 'جمادى الثانية', 'رجب', 'شعبان',
    'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'
  ];

  // Important Islamic dates
  static const List<Map<String, dynamic>> _importantDates = [
    {'day': 1, 'month': 1, 'name': 'Islamic New Year', 'arabic': 'رأس السنة الهجرية'},
    {'day': 10, 'month': 1, 'name': 'Day of Ashura', 'arabic': 'يوم عاشوراء'},
    {'day': 12, 'month': 3, 'name': 'Mawlid an-Nabi', 'arabic': 'المولد النبوي'},
    {'day': 1, 'month': 7, 'name': 'Beginning of Rajab', 'arabic': 'بداية رجب'},
    {'day': 27, 'month': 7, 'name': 'Isra and Mi\'raj', 'arabic': 'الإسراء والمعراج'},
    {'day': 15, 'month': 8, 'name': 'Laylat al-Bara\'at', 'arabic': 'ليلة البراءة'},
    {'day': 1, 'month': 9, 'name': 'First Day of Ramadan', 'arabic': 'أول رمضان'},
    {'day': 27, 'month': 9, 'name': 'Laylat al-Qadr (estimated)', 'arabic': 'ليلة القدر'},
    {'day': 1, 'month': 10, 'name': 'Eid al-Fitr', 'arabic': 'عيد الفطر'},
    {'day': 9, 'month': 12, 'name': 'Day of Arafah', 'arabic': 'يوم عرفة'},
    {'day': 10, 'month': 12, 'name': 'Eid al-Adha', 'arabic': 'عيد الأضحى'},
    {'day': 8, 'month': 12, 'name': 'Hajj begins', 'arabic': 'بداية الحج'},
  ];

  @override
  void initState() {
    super.initState();
    _hijriDate = HijriDate.fromDate(_selectedDate);
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + delta, 1);
      _hijriDate = HijriDate.fromDate(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Get calendar grid for current Gregorian month
    final firstOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final daysInMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
    final firstWeekday = firstOfMonth.weekday;

    return Scaffold(
      appBar: AppBar(title: const Text('Islamic Calendar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Month header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0xFF1B5E20), const Color(0xFF0A3D0F)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, color: Colors.white),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Column(
                        children: [
                          Text(
                            _hijriMonths[_hijriDate.hMonth - 1],
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _hijriMonthsArabic[_hijriDate.hMonth - 1],
                            style: GoogleFonts.amiri(color: Colors.white70, fontSize: 18),
                          ),
                          Text(
                            '${_hijriDate.hYear} AH',
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: Colors.white),
                        onPressed: () => _changeMonth(1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Today's date
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.today, color: Color(0xFFFFD700)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Today', style: theme.textTheme.bodySmall),
                        Text(
                          '${_hijriDate.hDay} ${_hijriMonths[_hijriDate.hMonth - 1]} ${_hijriDate.hYear} AH',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _hijriMonthsArabic[_hijriDate.hMonth - 1],
                    style: GoogleFonts.amiri(fontSize: 20, color: const Color(0xFF1B5E20)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Calendar grid
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Weekday headers
                  Row(
                    children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d) =>
                      Expanded(child: Center(child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(d, style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                      )))).toList(),
                  ),
                  const SizedBox(height: 4),
                  // Days grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: daysInMonth + firstWeekday - 1,
                    itemBuilder: (context, index) {
                      if (index < firstWeekday - 1) {
                        return const SizedBox.shrink();
                      }
                      final day = index - firstWeekday + 2;
                      final date = DateTime(_selectedDate.year, _selectedDate.month, day);
                      final hijri = HijriDate.fromDate(date);
                      final isToday = date.day == DateTime.now().day &&
                          date.month == DateTime.now().month &&
                          date.year == DateTime.now().year;
                      final isImportant = _importantDates.any((d) =>
                          d['day'] == hijri.hDay && d['month'] == hijri.hMonth);

                      return Container(
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFF1B5E20)
                              : isImportant
                                  ? const Color(0xFFFFD700).withOpacity(0.15)
                                  : null,
                          borderRadius: BorderRadius.circular(8),
                          border: isImportant && !isToday
                              ? Border.all(color: const Color(0xFFFFD700).withOpacity(0.5))
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isToday ? Colors.white : null,
                              ),
                            ),
                            Text(
                              '${hijri.hDay}',
                              style: TextStyle(
                                fontSize: 9,
                                color: isToday ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Important dates list
            _buildImportantDates(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildImportantDates(ThemeData theme) {
    final dates = List<Map<String, dynamic>>.from(_importantDates);
    dates.sort((a, b) => (a['month'] as int).compareTo(b['month'] as int));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Important Islamic Dates',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...dates.map((d) {
          final monthName = _hijriMonths[(d['month'] as int) - 1];
          final monthArabic = _hijriMonthsArabic[(d['month'] as int) - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '${d['day']}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                  ),
                ),
              ),
              title: Text(d['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('$monthName • ${d['arabic']}', style: theme.textTheme.bodySmall),
              trailing: Text(monthArabic, style: GoogleFonts.amiri(fontSize: 16, color: const Color(0xFF1B5E20))),
            ),
          );
        }),
      ],
    );
  }
}
