import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:quran_widget_app/main.dart';

void main() {
  group('Jannah Path App Tests', () {

    testWidgets('App launches and shows Home tab', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('Home'), findsWidgets);
      expect(find.text('Quran'), findsWidgets);
      expect(find.text('Qibla'), findsWidgets);
      expect(find.text('Tasbih'), findsWidgets);
      expect(find.text('More'), findsWidgets);
    });

    testWidgets('Bottom navigation has all 5 tabs', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
    });

    testWidgets('Can navigate to Quran tab', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('Quran'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byIcon(Iconsax.book), findsWidgets);
    });

    testWidgets('Can navigate to Qibla tab', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('Qibla'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byIcon(Iconsax.direct), findsWidgets);
    });

    testWidgets('Can navigate to Tasbih tab', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byIcon(Iconsax.finger_scan), findsWidgets);
    });

    testWidgets('Can navigate to More tab', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Hisnul Muslim'), findsWidgets);
      expect(find.text('Hadith Library'), findsWidgets);
      expect(find.text('Prayer Tracker'), findsWidgets);
      expect(find.text('Zakat Calculator'), findsWidgets);
      expect(find.text('Quran Audio'), findsWidgets);
      expect(find.text('Mosque Finder'), findsWidgets);
      expect(find.text('Stories of the Prophets'), findsWidgets);
      expect(find.text('Islamic Calendar'), findsWidgets);
    });

    testWidgets('Full navigation cycle through all 5 tabs', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      // Home
      expect(find.byIcon(Iconsax.home), findsWidgets);

      // Quran
      await tester.tap(find.text('Quran'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Iconsax.book), findsWidgets);

      // Qibla
      await tester.tap(find.text('Qibla'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Iconsax.direct), findsWidgets);

      // Tasbih
      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Iconsax.finger_scan), findsWidgets);

      // More
      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Settings'), findsWidgets);

      // Back to Home
      await tester.tap(find.text('Home'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byIcon(Iconsax.home), findsWidgets);
    });

    testWidgets('Tasbih tab has counter and target chips', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('Tasbih'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('33'), findsWidgets);
      expect(find.text('99'), findsWidgets);
      expect(find.text('1000'), findsWidgets);
    });

    testWidgets('More tab shows new feature items', (tester) async {
      await tester.pumpWidget(const JannahPathApp());
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Hadith Library'), findsWidgets);
      expect(find.text('Zakat Calculator'), findsWidgets);
      expect(find.text('Stories of the Prophets'), findsWidgets);
    });
  });
}
