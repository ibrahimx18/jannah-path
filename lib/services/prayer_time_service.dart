import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PrayerTimeService {
  static const String _apiUrl = 'https://api.aladhan.com/v1/timings';
  static const String _apiUrlByCity = 'https://api.aladhan.com/v1/timingsByCity';
  
  // Arabic prayer names
  static const Map<String, String> arabicPrayerNames = {
    'Fajr': 'الفجر',
    'Sunrise': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };
  
  // Popular international cities for quick selection
  static const Map<String, Map<String, double>> internationalCities = {
    // Saudi Arabia
    'Mecca, Saudi Arabia': {'lat': 21.3891, 'lng': 39.8579},
    'Medina, Saudi Arabia': {'lat': 24.5247, 'lng': 39.5692},
    'Riyadh, Saudi Arabia': {'lat': 24.7136, 'lng': 46.6753},
    'Jeddah, Saudi Arabia': {'lat': 21.4858, 'lng': 39.1925},
    // UAE
    'Dubai, UAE': {'lat': 25.2048, 'lng': 55.2708},
    'Abu Dhabi, UAE': {'lat': 24.4539, 'lng': 54.3773},
    'Sharjah, UAE': {'lat': 25.3463, 'lng': 55.4209},
    // Qatar
    'Doha, Qatar': {'lat': 25.2854, 'lng': 51.5310},
    // Turkey
    'Istanbul, Turkey': {'lat': 41.0082, 'lng': 28.9784},
    'Ankara, Turkey': {'lat': 39.9334, 'lng': 32.8597},
    // UK
    'London, UK': {'lat': 51.5074, 'lng': -0.1278},
    'Manchester, UK': {'lat': 53.4808, 'lng': -2.2426},
    'Birmingham, UK': {'lat': 52.4862, 'lng': -1.8904},
    // USA
    'New York, USA': {'lat': 40.7128, 'lng': -74.0060},
    'Washington DC, USA': {'lat': 38.9072, 'lng': -77.0369},
    'Chicago, USA': {'lat': 41.8781, 'lng': -87.6298},
    'Houston, USA': {'lat': 29.7604, 'lng': -95.3698},
    'Los Angeles, USA': {'lat': 34.0522, 'lng': -118.2437},
    // Canada
    'Toronto, Canada': {'lat': 43.6532, 'lng': -79.3832},
    'Ottawa, Canada': {'lat': 45.4215, 'lng': -75.6972},
    // Egypt
    'Cairo, Egypt': {'lat': 30.0444, 'lng': 31.2357},
    'Alexandria, Egypt': {'lat': 31.2001, 'lng': 29.9187},
    // Malaysia
    'Kuala Lumpur, Malaysia': {'lat': 3.1390, 'lng': 101.6869},
    // Indonesia
    'Jakarta, Indonesia': {'lat': -6.2088, 'lng': 106.8456},
    // Pakistan
    'Islamabad, Pakistan': {'lat': 33.6844, 'lng': 73.0479},
    'Lahore, Pakistan': {'lat': 31.5204, 'lng': 74.3587},
    'Karachi, Pakistan': {'lat': 24.8607, 'lng': 67.0011},
    // India
    'New Delhi, India': {'lat': 28.6139, 'lng': 77.2090},
    'Mumbai, India': {'lat': 19.0760, 'lng': 72.8777},
    'Hyderabad, India': {'lat': 17.3850, 'lng': 78.4867},
    // Bangladesh
    'Dhaka, Bangladesh': {'lat': 23.8103, 'lng': 90.4125},
    // Germany
    'Berlin, Germany': {'lat': 52.5200, 'lng': 13.4050},
    // France
    'Paris, France': {'lat': 48.8566, 'lng': 2.3522},
    // Australia
    'Sydney, Australia': {'lat': -33.8688, 'lng': 151.2093},
    'Melbourne, Australia': {'lat': -37.8136, 'lng': 144.9631},
    // South Africa
    'Johannesburg, South Africa': {'lat': -26.2041, 'lng': 28.0473},
    'Cape Town, South Africa': {'lat': -33.9249, 'lng': 18.4241},
    // Ghana
    'Accra, Ghana': {'lat': 5.6037, 'lng': -0.1870},
    // Kenya
    'Nairobi, Kenya': {'lat': -1.2921, 'lng': 36.8219},
    // Morocco
    'Casablanca, Morocco': {'lat': 33.5731, 'lng': -7.5898},
    'Rabat, Morocco': {'lat': 34.0209, 'lng': -6.8416},
    // Senegal
    'Dakar, Senegal': {'lat': 14.7167, 'lng': -17.4677},
    // Sudan
    'Khartoum, Sudan': {'lat': 15.5007, 'lng': 32.5599},
  };

  // All 36 Nigerian states + FCT with capital cities
  static const Map<String, Map<String, double>> nigerianStates = {
    'Abia (Umuahia)': {'lat': 5.5260, 'lng': 7.4895},
    'Adamawa (Yola)': {'lat': 9.2035, 'lng': 12.4954},
    'Akwa Ibom (Uyo)': {'lat': 5.0356, 'lng': 7.9206},
    'Anambra (Awka)': {'lat': 6.2070, 'lng': 7.0650},
    'Bauchi (Bauchi)': {'lat': 10.6319, 'lng': 10.0336},
    'Bayelsa (Yenagoa)': {'lat': 6.3319, 'lng': 6.1040},
    'Benue (Makurdi)': {'lat': 7.7310, 'lng': 8.5388},
    'Borno (Maiduguri)': {'lat': 11.8333, 'lng': 13.1500},
    'Cross River (Calabar)': {'lat': 4.9614, 'lng': 8.3158},
    'Delta (Asaba)': {'lat': 6.2054, 'lng': 6.7333},
    'Ebonyi (Abakaliki)': {'lat': 6.3230, 'lng': 8.1164},
    'Edo (Benin City)': {'lat': 6.3350, 'lng': 5.6037},
    'Ekiti (Ado-Ekiti)': {'lat': 7.6210, 'lng': 5.2340},
    'Enugu (Enugu)': {'lat': 6.5244, 'lng': 7.5213},
    'FCT (Abuja)': {'lat': 9.0765, 'lng': 7.3986},
    'Gombe (Gombe)': {'lat': 10.2939, 'lng': 11.1672},
    'Imo (Owerri)': {'lat': 5.4895, 'lng': 7.0342},
    'Jigawa (Dutse)': {'lat': 11.7078, 'lng': 9.3408},
    'Kaduna (Kaduna)': {'lat': 10.5222, 'lng': 7.4491},
    'Kano (Kano)': {'lat': 12.0022, 'lng': 8.5920},
    'Katsina (Katsina)': {'lat': 12.9808, 'lng': 7.6408},
    'Kebbi (Birnin Kebbi)': {'lat': 12.4589, 'lng': 4.5350},
    'Kogi (Lokoja)': {'lat': 7.8000, 'lng': 6.7333},
    'Kwara (Ilorin)': {'lat': 8.4799, 'lng': 4.5418},
    'Lagos (Lagos)': {'lat': 6.5244, 'lng': 3.3792},
    'Nasarawa (Lafia)': {'lat': 8.5167, 'lng': 8.3500},
    'Niger (Minna)': {'lat': 9.6142, 'lng': 6.5567},
    'Ogun (Abeokuta)': {'lat': 7.1557, 'lng': 3.3451},
    'Ondo (Akure)': {'lat': 7.2500, 'lng': 5.1950},
    'Osun (Osogbo)': {'lat': 7.7658, 'lng': 4.5660},
    'Oyo (Ibadan)': {'lat': 7.3776, 'lng': 3.9470},
    'Plateau (Jos)': {'lat': 9.9289, 'lng': 8.8925},
    'Rivers (Port Harcourt)': {'lat': 4.8156, 'lng': 7.0498},
    'Sokoto (Sokoto)': {'lat': 13.0622, 'lng': 5.2336},
    'Taraba (Jalingo)': {'lat': 8.8945, 'lng': 11.3622},
    'Yobe (Damaturu)': {'lat': 11.7447, 'lng': 11.4636},
    'Zamfara (Gusau)': {'lat': 12.1667, 'lng': 6.6667},
  };
  
  /// Get saved city from preferences
  Future<String?> getSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('selected_city');
  }
  
  /// Save selected city
  Future<void> saveCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_city', city);
  }
  
  /// Get saved coordinates
  Future<Map<String, double>?> getSavedCoordinates() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('saved_lat');
    final lng = prefs.getDouble('saved_lng');
    if (lat != null && lng != null) {
      return {'lat': lat, 'lng': lng};
    }
    return null;
  }
  
  /// Save coordinates
  Future<void> saveCoordinates(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('saved_lat', lat);
    await prefs.setDouble('saved_lng', lng);
  }
  
  /// Search for any city worldwide using Nominatim (OpenStreetMap)
  /// Returns list of {city, country, lat, lng, displayName}
  Future<List<Map<String, dynamic>>> searchCity(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=10&addressdetails=1',
        ),
        headers: {'Accept-Language': 'en'},
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode != 200) return [];
      
      final data = json.decode(response.body) as List;
      
      return data.map((item) {
        final address = item['address'] as Map<String, dynamic>?;
        String city = address?['city'] ?? address?['town'] ?? address?['village'] ?? address?['hamlet'] ?? address?['county'] ?? 'Unknown';
        String country = address?['country'] ?? '';
        String state = address?['state'] ?? '';
        
        return {
          'city': city,
          'country': country,
          'state': state,
          'lat': double.tryParse(item['lat'].toString()) ?? 0.0,
          'lng': double.tryParse(item['lon'].toString()) ?? 0.0,
          'displayName': item['display_name'] ?? '$city, $country',
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }
  
  /// Get prayer times using Aladhan API with coordinates
  Future<Map<String, dynamic>> getPrayerTimes(double lat, double lng) async {
    try {
      // Method 3 = Muslim World League
      final response = await http.get(
        Uri.parse('$_apiUrl?latitude=$lat&longitude=$lng&method=3&school=0'),
      ).timeout(const Duration(seconds: 15));
      
      if (response.statusCode != 200) {
        return _getDefaultTimes();
      }
      
      final data = json.decode(response.body);
      final timings = data['data']['timings'] as Map<String, dynamic>;
      final date = data['data']['date']['readable'] as String;
      
      return {
        'Fajr': _formatTime(timings['Fajr']),
        'Sunrise': _formatTime(timings['Sunrise']),
        'Dhuhr': _formatTime(timings['Dhuhr']),
        'Asr': _formatTime(timings['Asr']),
        'Maghrib': _formatTime(timings['Maghrib']),
        'Isha': _formatTime(timings['Isha']),
        'date': date,
      };
    } catch (e) {
      return _getDefaultTimes();
    }
  }
  
  /// Get prayer times for a saved Nigerian state
  Future<Map<String, dynamic>> getPrayerTimesForState(String stateName) async {
    final coords = nigerianStates[stateName];
    if (coords != null) {
      await saveCity(stateName);
      await saveCoordinates(coords['lat']!, coords['lng']!);
      return getPrayerTimes(coords['lat']!, coords['lng']!);
    }
    return _getDefaultTimes();
  }
  
  /// Get prayer times for a custom city (international)
  Future<Map<String, dynamic>> getPrayerTimesForCustomCity(
    String cityLabel, double lat, double lng
  ) async {
    await saveCity(cityLabel);
    await saveCoordinates(lat, lng);
    return getPrayerTimes(lat, lng);
  }
  
  /// Get the next prayer from saved times
  /// Returns name, arabicName, time, and remaining time
  Map<String, dynamic> getNextPrayer(Map<String, dynamic> prayerTimes) {
    final now = DateTime.now();
    final prayers = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    
    for (final prayer in prayers) {
      final timeStr = prayerTimes[prayer] as String?;
      if (timeStr == null) continue;
      
      final prayerTime = _parseTime(timeStr);
      if (prayerTime != null && prayerTime.isAfter(now)) {
        final difference = prayerTime.difference(now);
        return {
          'name': prayer,
          'arabicName': arabicPrayerNames[prayer] ?? prayer,
          'time': timeStr,
          'hoursRemaining': difference.inHours,
          'minutesRemaining': difference.inMinutes % 60,
          'totalMinutes': difference.inMinutes,
        };
      }
    }
    
    // All prayers passed - next is Fajr tomorrow
    return {
      'name': 'Fajr',
      'arabicName': arabicPrayerNames['Fajr']!,
      'time': prayerTimes['Fajr'] ?? '5:30 AM',
      'hoursRemaining': 0,
      'minutesRemaining': 0,
      'totalMinutes': 0,
    };
  }
  
  /// Format API time "05:30 (WAT)" to "5:30 AM"
  String _formatTime(dynamic time) {
    if (time == null) return '--:--';
    String timeStr = time.toString().split(' ').first; // Remove timezone
    final parts = timeStr.split(':');
    if (parts.length < 2) return '--:--';
    
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts[1]) ?? 0;
    
    String ampm = hour >= 12 ? 'PM' : 'AM';
    if (hour > 12) hour -= 12;
    if (hour == 0) hour = 12;
    
    return '$hour:${minute.toString().padLeft(2, '0')} $ampm';
  }
  
  DateTime? _parseTime(String timeStr) {
    try {
      final now = DateTime.now();
      final parts = timeStr.split(' ');
      final timePart = parts[0];
      final ampm = parts.length > 1 ? parts[1] : '';
      final hms = timePart.split(':');
      int hour = int.parse(hms[0]);
      final minute = int.parse(hms[1]);
      
      if (ampm == 'PM' && hour != 12) hour += 12;
      if (ampm == 'AM' && hour == 12) hour = 0;
      
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (e) {
      return null;
    }
  }
  
  Map<String, dynamic> _getDefaultTimes() {
    return {
      'Fajr': '5:30 AM',
      'Sunrise': '6:45 AM',
      'Dhuhr': '12:30 PM',
      'Asr': '3:45 PM',
      'Maghrib': '6:30 PM',
      'Isha': '8:00 PM',
      'date': 'Today',
    };
  }
}
