import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'providers/settings_provider.dart';
import 'screens/alarm_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stopwatch_screen.dart';
import 'services/alarm_service.dart';
import 'widgets/glass_bottom_nav.dart';

class WoulsyApp extends StatefulWidget {
  const WoulsyApp({super.key});
  @override State<WoulsyApp> createState() => _WoulsyAppState();
}

class _WoulsyAppState extends State<WoulsyApp> {
  int _index = 0;
  final PageController _pages = PageController();
  static const _icons = [Icons.access_time, Icons.alarm, Icons.timer_outlined, Icons.settings_outlined];
  @override void dispose() { _pages.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'Woulsy', debugShowCheckedModeBanner: false,
      locale: settings.locale, themeMode: settings.flutterThemeMode,
      theme: _woulsyTheme(settings, dark: false),
      darkTheme: _woulsyTheme(settings, dark: true),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizationsDelegate(), GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      home: Builder(builder: (context) {
        final l = AppLocalizations.of(context);
        final labels = [l.tabHome, l.tabAlarm, l.tabStopwatch, l.tabSettings];
        final dark = Theme.of(context).brightness == Brightness.dark;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: settings.animationsOn ? .96 : 1, end: 1),
          duration: Duration(milliseconds: settings.animationsOn ? 620 : 0),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Transform.scale(scale: value, child: Opacity(opacity: value, child: child)),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: dark
              ? const [Color(0xFF171A20), Color(0xFF101216), Color(0xFF252A33)]
              : const [Color(0xFFF4F5F7), Color(0xFFE3E6EB), Color(0xFFDDE1E8)])),
            child: _LaunchReveal(enabled: settings.animationsOn, child: _FirstRunPermissionGate(child: Scaffold(
              backgroundColor: Colors.transparent,
              body: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                physics: settings.animationsOn ? const PageScrollPhysics() : const NeverScrollableScrollPhysics(),
                children: const [HomeScreen(), AlarmScreen(), StopwatchScreen(), SettingsScreen()],
              ),
              bottomNavigationBar: GlassBottomNav(
                currentIndex: _index, icons: _icons, labels: labels, animationsOn: settings.animationsOn,
                onTap: (i) => settings.animationsOn
                  ? _pages.animateToPage(i, duration: const Duration(milliseconds: 440), curve: Curves.easeInOutCubic)
                  : _pages.jumpToPage(i),
              ),
            ))),
          ),
        );
      }),
    );
  }
}

ThemeData _woulsyTheme(SettingsProvider settings, {required bool dark}) => ThemeData(
  useMaterial3: true,
  brightness: dark ? Brightness.dark : Brightness.light,
  scaffoldBackgroundColor: dark ? const Color(0xFF101216) : const Color(0xFFE8EAEE),
  colorScheme: ColorScheme.fromSeed(seedColor: settings.clockAccent, brightness: dark ? Brightness.dark : Brightness.light, surface: dark ? const Color(0xFF1C2027) : const Color(0xFFF7F8FC)),
  textTheme: TextTheme(bodyMedium: TextStyle(color: dark ? const Color(0xFFF2F4F7) : const Color(0xFF2B2F36))),
  popupMenuTheme: PopupMenuThemeData(color: dark ? const Color(0xFF272C35).withOpacity(.96) : const Color(0xFFF8F9FC).withOpacity(.96), surfaceTintColor: Colors.transparent, elevation: 16, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: Colors.white.withOpacity(.5)))),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? settings.clockAccent : null),
    trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? settings.clockAccent.withOpacity(.35) : null),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: dark ? const Color(0xFF343A46).withOpacity(.8) : Colors.white.withOpacity(.68),
    selectedColor: settings.clockAccent.withOpacity(.2),
    side: BorderSide(color: Colors.white.withOpacity(dark ? .24 : .8)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
    labelStyle: TextStyle(color: dark ? Colors.white : const Color(0xFF263044)),
  ),
  timePickerTheme: TimePickerThemeData(
    backgroundColor: dark ? const Color(0xFF20242C).withOpacity(.97) : const Color(0xFFF7F8FC).withOpacity(.97),
    dialBackgroundColor: dark ? const Color(0xFF343A46) : const Color(0xFFE8EDF8), dialHandColor: settings.clockAccent,
    hourMinuteColor: settings.clockAccent.withOpacity(.15), hourMinuteTextColor: dark ? Colors.white : const Color(0xFF263044),
    dayPeriodColor: settings.clockAccent.withOpacity(.16), dayPeriodTextColor: dark ? Colors.white : const Color(0xFF263044),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: Colors.white.withOpacity(.5))),
  ),
  dialogTheme: DialogTheme(
    backgroundColor: dark ? const Color(0xFF20242C).withOpacity(.97) : const Color(0xFFF8F8FD).withOpacity(.97),
    surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: Colors.white.withOpacity(.55))),
  ),
);

class _LaunchReveal extends StatefulWidget {
  final Widget child;
  final bool enabled;
  const _LaunchReveal({required this.child, required this.enabled});
  @override State<_LaunchReveal> createState() => _LaunchRevealState();
}

class _LaunchRevealState extends State<_LaunchReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _show = true;
  @override void initState() {
    super.initState();
    _show = widget.enabled;
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1050));
    if (widget.enabled) {
      _controller.forward().whenComplete(() { if (mounted) setState(() => _show = false); });
    }
  }
  @override void didUpdateWidget(covariant _LaunchReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled && _show) setState(() => _show = false);
  }
  @override void dispose() { _controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
    widget.child,
    if (_show) Positioned.fill(child: AnimatedBuilder(animation: _controller, builder: (context, _) {
      final progress = _controller.value;
      final logoOpacity = Curves.easeOut.transform((progress * 2.6).clamp(0.0, 1.0));
      final scale = .65 + .35 * Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
      final dark = Theme.of(context).brightness == Brightness.dark;
      final accent = Theme.of(context).colorScheme.primary;
      return IgnorePointer(child: Opacity(opacity: (1 - progress).clamp(0.0, 1.0), child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: dark
          ? const [Color(0xFF171A20), Color(0xFF101216), Color(0xFF252A33)]
          : const [Color(0xFFF4F5F7), Color(0xFFE3E6EB), Color(0xFFDDE1E8)])),
        child: Center(child: Opacity(opacity: logoOpacity, child: Transform.scale(scale: scale, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 112, height: 112, decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withOpacity(.14), border: Border.all(color: Colors.white.withOpacity(.82), width: 2), boxShadow: [BoxShadow(color: accent.withOpacity(.24), blurRadius: 28, spreadRadius: 3)]), child: Icon(Icons.access_time_rounded, size: 68, color: accent)),
          const SizedBox(height: 18),
          Text('Woulsy', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 2.2, color: dark ? Colors.white : const Color(0xFF263044))),
          const SizedBox(height: 5),
          Text(Localizations.localeOf(context).languageCode == 'id' ? 'WAKTU DALAM GENGGAMAN' : 'TIME, BEAUTIFULLY IN SYNC', style: TextStyle(fontSize: 9, letterSpacing: 2, color: Theme.of(context).hintColor)),
        ])))),
      )));
    })),
  ]);
}

class _FirstRunPermissionGate extends StatefulWidget {
  final Widget child;
  const _FirstRunPermissionGate({required this.child});
  @override
  State<_FirstRunPermissionGate> createState() => _FirstRunPermissionGateState();
}

class _FirstRunPermissionGateState extends State<_FirstRunPermissionGate> {
  static const _key = 'permissions_intro_shown_v1_0_5';
  bool _loaded = false;
  bool _launched = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() => _loaded = true);
      if (prefs.getBool(_key) != true && !_launched) {
        _launched = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _showIntro());
      }
    });
  }

  Future<void> _showIntro() async {
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key) == true) return;
    var busy = false;
    String? message;
    await showDialog<void>(context: context, barrierDismissible: false, builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined, size: 42),
        title: Text(Localizations.localeOf(context).languageCode == 'id' ? 'Siapkan izin alarm' : 'Set up alarm permissions'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(Localizations.localeOf(context).languageCode == 'id'
            ? 'Agar alarm berjalan tepat waktu dan dapat tampil di atas layar kunci, Woulsy memerlukan izin notifikasi dan alarm tepat waktu. Android mungkin juga meminta akses layar alarm penuh.'
            : 'For timely alarms and an optional alarm screen over the lock screen, Woulsy needs notification and exact-alarm access. Android may also ask for full-screen alarm access.'),
          if (message != null) ...[const SizedBox(height: 12), Text(message!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
          if (busy) const Padding(padding: EdgeInsets.only(top: 14), child: CircularProgressIndicator()),
        ]),
        actions: [
          TextButton(onPressed: busy ? null : () async { await prefs.setBool(_key, true); if (dialogContext.mounted) Navigator.pop(dialogContext); }, child: Text(Localizations.localeOf(context).languageCode == 'id' ? 'Nanti saja' : 'Not now')),
          FilledButton.icon(onPressed: busy ? null : () async {
            setDialogState(() { busy = true; message = null; });
            try {
              final ok = await AlarmService.requestPermissions();
              if (ok) {
                await prefs.setBool(_key, true);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              } else {
                setDialogState(() { busy = false; message = Localizations.localeOf(context).languageCode == 'id' ? 'Izin belum lengkap. Aktifkan notifikasi dan alarm tepat waktu, lalu coba lagi.' : 'Permissions are not complete. Enable notifications and exact alarms, then try again.'; });
              }
            } catch (e) {
              setDialogState(() { busy = false; message = '${Localizations.localeOf(context).languageCode == 'id' ? 'Tidak bisa membuka izin' : 'Could not request permissions'}: $e'; });
            }
          }, icon: const Icon(Icons.check), label: Text(Localizations.localeOf(context).languageCode == 'id' ? 'Izinkan sekarang' : 'Allow now')),
        ],
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
