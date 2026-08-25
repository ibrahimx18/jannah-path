/// Simple Hijri date calculator — no external dependencies needed.
/// Based on the Umm al-Qura calendar approximation.
class HijriDate {
  final int hDay;
  final int hMonth;
  final int hYear;
  final String monthName;

  HijriDate({required this.hDay, required this.hMonth, required this.hYear, required this.monthName});

  static const List<String> _monthNames = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Shaban',
    'Ramadan', 'Shawwal', 'Dhu al-Qadah', 'Dhu al-Hijjah'
  ];

  /// Convert Gregorian date to Hijri (approximate)
  factory HijriDate.fromDate(DateTime date) {
    // Days since the Hijri epoch (July 16, 622 CE Julian)
    // Using the algorithm from astronomical calculations
    final jd = _gregorianToJulian(date);
    final hijri = _julianToHijri(jd);
    return HijriDate(
      hDay: hijri[0],
      hMonth: hijri[1],
      hYear: hijri[2],
      monthName: _monthNames[hijri[1] - 1],
    );
  }

  String get longMonthName => monthName;

  @override
  String toString() => '$hDay $monthName $hYear AH';

  static int _gregorianToJulian(DateTime date) {
    int year = date.year;
    int month = date.month;
    int day = date.day;

    if (month < 3) {
      year--;
      month += 12;
    }

    int a = year ~/ 100;
    int b = 2 - a + a ~/ 4;
    return (36525 * (year + 4716) ~/ 100) + (306 * (month + 1) ~/ 10) + day + b - 1524;
  }

  static List<int> _julianToHijri(int jd) {
    jd = jd - 1948440 + 10632;
    int n = (jd - 1) ~/ 10631;
    jd = jd - 10631 * n + 354;
    int j = ((10985 - jd) ~/ 5316) * ((50 - jd) ~/ 17719 + (jd ~/ 5670));
    jd = jd - ((30 - (jd ~/ 365)) ~/ 1023) * ((j + 2) ~/ 12 + 1);
    int j2 = ((j + 2) ~/ 12) * (30 - (jd ~/ 365));
    int day = jd - (365 * (jd ~/ 365)) + 1;
    int month = j2 == 0 ? 12 : j2;

    // Adjust
    if (day > 30) {
      day = 30;
    }
    if (month > 12) {
      month = 12;
    }
    if (month < 1) {
      month = 1;
    }
    if (day < 1) {
      day = 1;
    }

    int year = 30 * n + j2 - 30;
    return [day, month, year];
  }
}
