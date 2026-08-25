import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:quran_widget_app/main.dart';

void main() {
  group('Prayer Mate App Tests', () {

    testWidgets('App launches and shows Home tab', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Quran'), findsWidgets);
      expect(find.text('Qibla'), findsWidgets);
      expect(find.text('Tasbih'), findsWidgets);
      expect(find.text('More'), findsWidgets);
    });

    testWidgets('Bottom navigation has all 5 tabs', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
    });

    testWidgets('Can navigate to Quran tab', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('Quran'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.byIcon(Icons.menu_book), findsWidgets);
    });

    testWidgets('Can navigate to Qibla tab', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('Qibla'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.byIcon(Icons.explore), findsWidgets);
    });

    testWidgets('Can navigate to Tasbih tab', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.byIcon(Icons.fingerprint), findsWidgets);
    });

    testWidgets('Can navigate to More tab', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.byIcon(Icons.grid_view), findsWidgets);
    });

    testWidgets('Full navigation cycle through all 5 tabs', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      // Home
      expect(find.byIcon(Icons.home), findsWidgets);
      
      // Quran
      await tester.tap(find.text('Quran'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.menu_book), findsWidgets);
      
      // Qibla
      await tester.tap(find.text('Qibla'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.explore), findsWidgets);
      
      // Tasbih
      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.fingerprint), findsWidgets);
      
      // More
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.grid_view), findsWidgets);
      
      // Back to Home
      await tester.tap(find.text('Home'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Icons.home), findsWidgets);
    });

    testWidgets('Tasbih tab has counter and target chips', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.text('33'), findsWidgets);
      expect(find.text('99'), findsWidgets);
      expect(find.text('1000'), findsWidgets);
    });

    testWidgets('More tab shows content', (tester) async {
      await tester.pumpWidget(const PrayerMateApp());
      await tester.pump(const Duration(seconds: 3));
      
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));
      
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
