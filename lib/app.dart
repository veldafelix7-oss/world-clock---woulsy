import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/settings_provider.dart';
import 'screens/alarm_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stopwatch_screen.dart';
import 'widgets/glass_bottom_nav.dart';

/// Tema glass putih-abu-abu + shell utama dengan 4 tab.
class WoulsyApp extends StatefulWidget {
  const WoulsyApp({super.key});

  @override
  State<WoulsyApp> createState() => _WoulsyAppState();
}

class _WoulsyAppState extends State<WoulsyApp> {
  int _index = 0;

  static const _icons = [
    Icons.access_time,
    Icons.alarm,
    Icons.timer_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final labels = [l.tabHome, l.tabAlarm, l.tabStopwatch, l.tabSettings];

    final pages = const [
      HomeScreen(),
      AlarmScreen(),
      StopwatchScreen(),
      SettingsScreen(),
    ];

    return MaterialApp(
      title: 'Woulsy',
      debugShowCheckedModeBanner: false,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFE8EAEE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B8DEF),
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFF2B2F36)),
        ),
      ),
      home: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF4F5F7),
              Color(0xFFE3E6EB),
              Color(0xFFDDE1E8),
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedSwitcher(
            duration: Duration(milliseconds: settings.animationsOn ? 250 : 0),
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: pages[_index],
            ),
          ),
          bottomNavigationBar: GlassBottomNav(
            currentIndex: _index,
            icons: _icons,
            labels: labels,
            onTap: (i) => setState(() => _index = i),
          ),
        ),
      ),
    );
  }
}
