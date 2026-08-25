import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/quran_service.dart';
import 'services/hadith_service.dart';
import 'services/prayer_time_service.dart';
import 'services/widget_service.dart';
import 'services/prayer_notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/tasbih_screen.dart';
import 'screens/more_screen.dart';
import 'settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  // Initialize prayer notifications
  PrayerNotificationService.initialize().then((_) {
    PrayerNotificationService.isNotificationEnabled().then((enabled) {
      if (enabled) {
        PrayerNotificationService.startPrayerChecker();
      }
    });
  });

  runApp(const JannahPathApp());
}

class JannahPathApp extends StatelessWidget {
  const JannahPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jannah Path',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A1929),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A1929),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.dark, // Dark mode by default
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    QuranScreen(),
    QiblaScreen(),
    TasbihScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Iconsax.home),
            selectedIcon: Icon(Iconsax.home_1),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.book),
            selectedIcon: Icon(Iconsax.book_1),
            label: 'Quran',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.direct),
            selectedIcon: Icon(Iconsax.direct),
            label: 'Qibla',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.finger_scan),
            selectedIcon: Icon(Iconsax.finger_scan),
            label: 'Tasbih',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.grid_1),
            selectedIcon: Icon(Iconsax.grid_1),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
