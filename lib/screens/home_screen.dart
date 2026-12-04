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

/// Layar Beranda (Jam): jam utama + daftar waktu dunia.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _greeting(AppLocalizations l) {
    final h = _now.hour;
    if (h < 11) return l.goodMorning;
    if (h < 15) return l.goodAfternoon;
    if (h < 19) return l.goodEvening;
    return l.goodNight;
  }

  String _formatTime(DateTime t, SettingsProvider s) {
    var h = t.hour;
    String suffix = '';
    if (!s.hour24) {
      suffix = h >= 12 ? ' PM' : ' AM';
      h = h % 12;
      if (h == 0) h = 12;
    }
    final m = t.minute.toString().padLeft(2, '0');
    final sec = s.showSeconds ? ':${t.second.toString().padLeft(2, '0')}' : '';
    return '${h.toString().padLeft(2, '0')}:$m$sec$suffix';
  }

  String _diffText(CityTime city, AppLocalizations l) {
    final now = DateTime.now();
    final cityTime = city.localNow();
    final diffMinutes = cityTime.timeZoneOffset.inMinutes - now.timeZoneOffset.inMinutes;
    if (diffMinutes == 0) return l.sameTime;
    final abs = diffMinutes.abs() / 60;
    final base = diffMinutes > 0
        ? '${abs.toStringAsFixed(abs % 1 == 0 ? 0 : 1)} ${l.faster}'
        : '${abs.toStringAsFixed(abs % 1 == 0 ? 0 : 1)} ${l.slower}';
    final cityDate = DateTime.utc(cityTime.year, cityTime.month, cityTime.day);
    final localDate = DateTime.utc(now.year, now.month, now.day);
    if (cityDate.isBefore(localDate)) return l.yesterday;
    if (cityDate.isAfter(localDate)) return l.tomorrow;
    return base;
  }

  Future<void> _showAddCityDialog() async {
    final l = AppLocalizations.of(context);
    final data = context.read<DataProvider>();
    final available = DataProvider.cityPresets
        .where((c) => !data.cities.any((x) => x.name == c.name))
        .toList();
    if (available.isEmpty) return;
    final picked = await showDialog<CityTime>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.addCity),
        children: available
            .map((c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, c),
                  child: Text('${c.name}, ${c.country} (UTC${c.utcOffsetHours >= 0 ? '+' : ''}${c.utcOffsetHours})'),
                ))
            .toList(),
      ),
    );
    if (picked != null) data.addCity(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final data = context.watch<DataProvider>();
    final selectedCity = data.cities.where((c) => c.name == settings.defaultCity).firstOrNull ?? (data.cities.isNotEmpty ? data.cities.first : null);
    final selectedTime = selectedCity?.localNow() ?? _now;
    final dateText = DateFormat('EEEE, d MMMM yyyy', l.isId ? 'id' : 'en').format(selectedTime);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCityDialog,
        backgroundColor: Colors.white.withOpacity(0.75),
        foregroundColor: const Color(0xFF3D6FD8),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(l.addCity),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            // Sapaan + tanggal
            Text(_greeting(l),
                style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500)),
            Text(dateText,
                style: const TextStyle(
                    fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 14),

            // Kartu jam utama
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  if (settings.analogClock)
                    AnalogClock(size: 200 * settings.textScale, city: selectedCity)
                  else
                    Text(
                      _formatTime(selectedTime, settings),
                      style: TextStyle(
                        fontSize: 56 * settings.textScale,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2B2F36),
                        letterSpacing: 2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    '${selectedCity?.name ?? settings.defaultCity} · ${settings.hour24 ? '24 jam' : '12 jam'}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Judul waktu dunia
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(l.worldTime,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2B2F36))),
            ),

            // Daftar kota — geser untuk hapus (animasi smooth)
            if (data.cities.isEmpty)
              GlassCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.emptyCities,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600)),
                  ),
                ),
              )
            else
              ...data.cities.map((city) {
                final local = city.localNow();
                return Dismissible(
                  key: ValueKey(city.name),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => data.removeCity(city.name),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(city.name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2B2F36))),
                              Text(city.country,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_formatTime(local, settings),
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF3D6FD8),
                                    fontFeatures: [FontFeature.tabularFigures()])),
                            Text(_diffText(city, l),
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
