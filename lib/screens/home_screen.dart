import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/city_time.dart';
import '../providers/data_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/analog_clock.dart';
import '../widgets/glass_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _fontFamilies = ['Roboto', 'serif', 'monospace', 'sans-serif-condensed'];
  late DateTime _now;
  Timer? _timer;
  @override void initState() {
    super.initState(); _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() => _now = DateTime.now()); });
  }
  @override void dispose() { _timer?.cancel(); super.dispose(); }

  String _greeting(AppLocalizations l) {
    final h = _now.hour;
    if (h < 11) return l.goodMorning;
    if (h < 15) return l.goodAfternoon;
    if (h < 19) return l.goodEvening;
    return l.goodNight;
  }
  String _formatTime(DateTime t, SettingsProvider s) {
    var h = t.hour; var suffix = '';
    if (!s.hour24) { suffix = h >= 12 ? ' PM' : ' AM'; h = h % 12; if (h == 0) h = 12; }
    final m = t.minute.toString().padLeft(2, '0');
    final sec = s.showSeconds ? ':${t.second.toString().padLeft(2, '0')}' : '';
    return '${h.toString().padLeft(2, '0')}:$m$sec$suffix';
  }
  String _diffText(CityTime city, AppLocalizations l) {
    final now = DateTime.now(); final cityTime = city.localNow();
    final minutes = cityTime.timeZoneOffset.inMinutes - now.timeZoneOffset.inMinutes;
    if (minutes == 0) return l.sameTime;
    final abs = minutes.abs() / 60;
    final base = '${abs.toStringAsFixed(abs % 1 == 0 ? 0 : 1)} ${minutes > 0 ? l.faster : l.slower}';
    final cityDate = DateTime.utc(cityTime.year, cityTime.month, cityTime.day);
    final localDate = DateTime.utc(now.year, now.month, now.day);
    if (cityDate.isBefore(localDate)) return l.yesterday;
    if (cityDate.isAfter(localDate)) return l.tomorrow;
    return base;
  }
  Future<void> _showAddCityDialog() async {
    final l = AppLocalizations.of(context); final data = context.read<DataProvider>();
    final available = DataProvider.cityPresets.where((c) => !data.cities.any((x) => x.name == c.name)).toList();
    if (available.isEmpty) return;
    final picked = await showDialog<CityTime>(context: context, builder: (ctx) => SimpleDialog(
      title: Text(l.addCity), children: available.map((c) => SimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, c), child: Text('${c.name}, ${c.country} (UTC${c.utcOffsetHours >= 0 ? '+' : ''}${c.utcOffsetHours})'),
      )).toList()));
    if (picked != null) data.addCity(picked);
  }

  @override Widget build(BuildContext context) {
    final l = AppLocalizations.of(context); final s = context.watch<SettingsProvider>(); final data = context.watch<DataProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bodyColor = Theme.of(context).textTheme.bodyMedium?.color;
    final muted = Theme.of(context).hintColor;
    final city = data.cities.where((c) => c.name == s.defaultCity).firstOrNull ?? (data.cities.isNotEmpty ? data.cities.first : null);
    final cityNow = city?.localNow() ?? _now;
    final date = DateFormat('EEEE, d MMMM yyyy', l.isId ? 'id' : 'en').format(cityNow);
    final clockScale = [0.84, 1.0, 1.14][s.clockSize];

    final greetingWidgets = <Widget>[
      Text(_greeting(l), style: TextStyle(fontSize: 15, color: muted, fontWeight: FontWeight.w500)),
      Text(date, style: TextStyle(fontSize: 13, color: muted)),
      const SizedBox(height: 14),
    ];
    final clockWidgets = <Widget>[
      GlassCard(padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16), glassOpacity: s.clockGlassOpacity, tintColor: s.clockAccent, child: Column(children: [
        if (s.analogClock) AnalogClock(size: 200 * s.textScale * clockScale, city: city, accent: s.clockAccent, smooth: s.animationsOn, dark: dark)
        else Text(_formatTime(cityNow, s), style: TextStyle(fontSize: 56 * s.textScale * clockScale, fontWeight: FontWeight.w700, color: bodyColor, fontFamily: _fontFamilies[s.clockFontIndex], letterSpacing: 2, fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(height: 8), Text('${city?.name ?? s.defaultCity} · ${s.hour24 ? '24 jam' : '12 jam'}', style: TextStyle(fontSize: 14, color: muted)),
      ])),
      const SizedBox(height: 14),
    ];
    final worldWidgets = <Widget>[
      Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(l.worldTime, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: bodyColor))),
      if (data.cities.isEmpty) GlassCard(child: Padding(padding: const EdgeInsets.all(20), child: Center(child: Text(l.emptyCities, textAlign: TextAlign.center, style: TextStyle(color: muted)))))
      else ...data.cities.map((c) {
        final local = c.localNow();
        return Padding(padding: const EdgeInsets.only(bottom: 6), child: Dismissible(
          key: ValueKey(c.name), direction: DismissDirection.endToStart,
          background: Container(decoration: BoxDecoration(color: Colors.redAccent.withOpacity(.85), borderRadius: BorderRadius.circular(24)), alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 24), child: const Icon(Icons.delete_outline, color: Colors.white)),
          onDismissed: (_) => data.removeCity(c.name),
          child: GlassCard(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18), child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: bodyColor)),
              Text(c.country, style: TextStyle(fontSize: 12, color: muted)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_formatTime(local, s), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: s.clockAccent, fontFeatures: const [FontFeature.tabularFigures()])),
              Text(_diffText(c, l), style: TextStyle(fontSize: 11, color: muted)),
            ]),
          ])),
        ));
      }),
    ];
    final sectionMap = <String, List<Widget>>{'greeting': greetingWidgets, 'clock': clockWidgets, 'world': worldWidgets};
    final visibleSections = s.homeSections.where(sectionMap.containsKey).toList();

    return Scaffold(backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(onPressed: _showAddCityDialog, backgroundColor: dark ? const Color(0xFF2C313A) : Colors.white.withOpacity(.75), foregroundColor: s.clockAccent, icon: const Icon(Icons.add_location_alt_outlined), label: Text(l.addCity)),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
        if (visibleSections.isEmpty) ...[
          const SizedBox(height: 90),
          GlassCard(child: Column(children: [
            Icon(Icons.dashboard_customize_outlined, size: 46, color: s.clockAccent),
            const SizedBox(height: 12),
            Text(l.isId ? 'Beranda sedang kosong' : 'Your home screen is empty', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: bodyColor)),
            const SizedBox(height: 8),
            Text(l.isId ? 'Bagian beranda mungkin disembunyikan. Pulihkan tampilan atau tambahkan kota dunia.' : 'Home sections may be hidden. Restore the default layout or add a world clock.', textAlign: TextAlign.center, style: TextStyle(color: muted)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: () => s.homeSections = ['greeting', 'clock', 'world'], icon: const Icon(Icons.restore), label: Text(l.isId ? 'Pulihkan beranda' : 'Restore home')),
          ])),
        ] else ...visibleSections.expand((key) => sectionMap[key] ?? const <Widget>[]),
      ])),
    );
  }
}
