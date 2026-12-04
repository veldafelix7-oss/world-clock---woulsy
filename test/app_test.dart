import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:woulsy/app.dart';
import 'package:woulsy/providers/data_provider.dart';
import 'package:woulsy/providers/settings_provider.dart';

void main() {
  testWidgets('opens clock, alarm, stopwatch, and settings; stopwatch survives tab switch', (tester) async {
    SharedPreferences.setMockInitialValues({'permissions_intro_shown_v1_0_5': true});
    tz.initializeTimeZones();
    await initializeDateFormatting('id');
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ChangeNotifierProvider(create: (_) => DataProvider()),
    ], child: const WoulsyApp()));
    await tester.pumpAndSettle();
    expect(find.text('Waktu Dunia'), findsOneWidget);
    await tester.tap(find.text('Alarm').last);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada alarm'), findsOneWidget);
    await tester.tap(find.text('Stopwatch').last);
    await tester.pumpAndSettle();
    expect(find.text('00:00:00.00'), findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Jeda'), findsOneWidget);
    await tester.drag(find.byType(PageView).first, const Offset(-500, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Jam & Tampilan'), findsWidgets);
    await tester.drag(find.byType(PageView).first, const Offset(500, 0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Jeda'), findsOneWidget);
    await tester.tap(find.text('Jeda'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('empty home customization shows a recovery action instead of a blank page', (tester) async {
    SharedPreferences.setMockInitialValues({'permissions_intro_shown_v1_0_5': true});
    tz.initializeTimeZones();
    await initializeDateFormatting('id');
    final settings = SettingsProvider()..homeSections = [];
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider<SettingsProvider>.value(value: settings),
      ChangeNotifierProvider(create: (_) => DataProvider()),
    ], child: const WoulsyApp()));
    await tester.pumpAndSettle();
    expect(find.text('Beranda sedang kosong'), findsOneWidget);
    await tester.tap(find.text('Pulihkan beranda'));
    await tester.pump();
    expect(find.text('Waktu Dunia'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
