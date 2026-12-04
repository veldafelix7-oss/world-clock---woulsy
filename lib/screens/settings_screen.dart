import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/data_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsProvider>();
    final data = context.watch<DataProvider>();

    Widget sectionTitle(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
          child: Text(text,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B2F36))),
        );

    Widget row(Widget child) => GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: child,
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Text(l.tabSettings,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2B2F36))),
            ),

            // ===== Tampilan =====
            sectionTitle(l.appearance),
            row(
              DropdownButtonFormField<bool>(
                value: s.analogClock,
                decoration: InputDecoration(labelText: l.clockFace, border: InputBorder.none),
                items: [
                  DropdownMenuItem(value: false, child: Text(l.digital)),
                  DropdownMenuItem(value: true, child: Text(l.analog)),
                ],
                onChanged: (v) => context.read<SettingsProvider>().analogClock = v ?? false,
              ),
            ),
            const SizedBox(height: 8),
            row(
              DropdownButtonFormField<bool>(
                value: s.hour24,
                decoration: InputDecoration(labelText: l.timeFormat, border: InputBorder.none),
                items: [
                  DropdownMenuItem(value: true, child: Text(l.hour24)),
                  DropdownMenuItem(value: false, child: Text(l.hour12)),
                ],
                onChanged: (v) => context.read<SettingsProvider>().hour24 = v ?? true,
              ),
            ),
            const SizedBox(height: 8),
            row(
              SwitchListTile(
                title: Text(l.showSeconds),
                value: s.showSeconds,
                activeColor: const Color(0xFF3D6FD8),
                onChanged: (v) => context.read<SettingsProvider>().showSeconds = v,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 8),
            row(
              DropdownButtonFormField<int>(
                value: s.textScaleIndex,
                decoration: InputDecoration(labelText: l.textSize, border: InputBorder.none),
                items: [
                  DropdownMenuItem(value: 0, child: Text(l.small)),
                  DropdownMenuItem(value: 1, child: Text(l.normal)),
                  DropdownMenuItem(value: 2, child: Text(l.large)),
                ],
                onChanged: (v) => context.read<SettingsProvider>().textScaleIndex = v ?? 1,
              ),
            ),

            // ===== Bahasa =====
            sectionTitle(l.language),
            row(
              DropdownButtonFormField<String>(
                value: s.language,
                decoration: InputDecoration(labelText: l.language, border: InputBorder.none),
                items: const [
                  DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (v) => context.read<SettingsProvider>().language = v ?? 'id',
              ),
            ),

            // ===== Alarm & Suara =====
            sectionTitle(l.alarmSound),
            row(
              DropdownButtonFormField<int>(
                value: s.snoozeMinutes,
                decoration: InputDecoration(labelText: l.defaultSnooze, border: InputBorder.none),
                items: [5, 10, 15]
                    .map((m) => DropdownMenuItem(value: m, child: Text('$m ${l.minutes}')))
                    .toList(),
                onChanged: (v) => context.read<SettingsProvider>().snoozeMinutes = v ?? 10,
              ),
            ),
            const SizedBox(height: 8),
            row(
              SwitchListTile(
                title: Text(l.vibrate),
                value: s.vibrate,
                activeColor: const Color(0xFF3D6FD8),
                onChanged: (v) => context.read<SettingsProvider>().vibrate = v,
                contentPadding: EdgeInsets.zero,
              ),
            ),

            // ===== Umum =====
            sectionTitle(l.general),
            row(
              DropdownButtonFormField<String>(
                value: data.cities.any((c) => c.name == s.defaultCity)
                    ? s.defaultCity
                    : (data.cities.isNotEmpty ? data.cities.first.name : 'Jakarta'),
                decoration: InputDecoration(labelText: l.defaultCity, border: InputBorder.none),
                items: (data.cities.isEmpty
                        ? const ['Jakarta']
                        : data.cities.map((c) => c.name).toList())
                    .map((name) => DropdownMenuItem(value: name, child: Text(name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) context.read<SettingsProvider>().defaultCity = v;
                },
              ),
            ),
            const SizedBox(height: 8),
            row(
              SwitchListTile(
                title: Text(l.animations),
                subtitle: Text(s.animationsOn ? l.on : l.off),
                value: s.animationsOn,
                activeColor: const Color(0xFF3D6FD8),
                onChanged: (v) => context.read<SettingsProvider>().animationsOn = v,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 8),
            row(
              ListTile(
                title: Text(l.about),
                subtitle: Text(l.aboutBody),
                leading: const Icon(Icons.watch_later_outlined, color: Color(0xFF3D6FD8)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
