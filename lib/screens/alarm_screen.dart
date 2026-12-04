import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/alarm_item.dart';
import '../providers/data_provider.dart';
import '../providers/settings_provider.dart';
import '../services/alarm_service.dart';
import '../widgets/glass_card.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  static const _dayNamesId = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _dayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Future<void> _showAlarmDialog(BuildContext context, {AlarmItem? existing}) async {
    final l = AppLocalizations.of(context);
    final settings = context.read<SettingsProvider>();
    final data = context.read<DataProvider>();

    var hour = existing?.hour ?? TimeOfDay.now().hour;
    var minute = existing?.minute ?? TimeOfDay.now().minute;
    var label = existing?.label ?? '';
    var repeat = List<bool>.from(existing?.repeatDays ?? List.filled(7, false));
    var snooze = existing?.snoozeMinutes ?? settings.snoozeMinutes;
    var vibrate = existing?.vibrate ?? settings.vibrate;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (time == null) return;
    hour = time.hour;
    minute = time.minute;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? l.addAlarm : l.edit),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: label,
                  decoration: InputDecoration(labelText: l.label),
                  onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: (v) => label = v,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: List.generate(7, (i) {
                    final names = l.isId ? _dayNamesId : _dayNamesEn;
                    return FilterChip(
                      label: Text(names[i]),
                      selected: repeat[i],
                      onSelected: (v) => setState(() => repeat[i] = v),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: Text(l.vibrate),
                  value: vibrate,
                  onChanged: (v) => setState(() => vibrate = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(
              onPressed: () async {
                final alarm = AlarmItem(
                  id: existing?.id ?? 0,
                  hour: hour,
                  minute: minute,
                  label: label,
                  repeatDays: repeat,
                  snoozeMinutes: snooze,
                  enabled: existing?.enabled ?? true,
                  vibrate: vibrate,
                );
                try {
                  if (existing == null) {
                    final id = data.addAlarm(alarm);
                    try {
                      await AlarmService.schedule(alarm.copyWith(id: id));
                    } catch (_) {
                      data.removeAlarm(id);
                      rethrow;
                    }
                  } else {
                    if (alarm.enabled) {
                      await AlarmService.schedule(alarm);
                    } else {
                      await AlarmService.cancel(alarm.id);
                    }
                    data.updateAlarm(alarm);
                  }
                } catch (_) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.isId
                      ? 'Alarm gagal dijadwalkan. Izinkan notifikasi dan alarm tepat waktu di pengaturan perangkat.'
                      : 'Could not schedule alarm. Allow notifications and exact alarms in device settings.')));
                  }
                  return;
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = context.watch<DataProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAlarmDialog(context),
        backgroundColor: Colors.white.withOpacity(0.75),
        foregroundColor: const Color(0xFF3D6FD8),
        icon: const Icon(Icons.add_alarm),
        label: Text(l.addAlarm),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(l.tabAlarm,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2B2F36))),
            ),
            if (data.alarms.isEmpty)
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                      child: Text(l.noAlarm,
                          style: TextStyle(color: Colors.grey.shade600))),
                ),
              )
            else
              ...data.alarms.map((alarm) {
                final names = l.isId ? _dayNamesId : _dayNamesEn;
                final daysText = alarm.repeatDays.every((d) => !d)
                    ? (l.isId ? 'Sekali' : 'Once')
                    : alarm.repeatDays
                        .asMap()
                        .entries
                        .where((e) => e.value)
                        .map((e) => names[e.key])
                        .join(' ');
                return Dismissible(
                  key: ValueKey(alarm.id),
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
                  onDismissed: (_) {
                    AlarmService.cancel(alarm.id);
                    data.removeAlarm(alarm.id);
                  },
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                    onTap: () => _showAlarmDialog(context, existing: alarm),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(alarm.timeText,
                                  style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2B2F36),
                                      fontFeatures: [FontFeature.tabularFigures()])),
                              if (alarm.label.isNotEmpty)
                                Text(alarm.label,
                                    style: TextStyle(
                                        fontSize: 13, color: Colors.grey.shade700)),
                              Text(daysText,
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        Switch(
                          value: alarm.enabled,
                          activeColor: const Color(0xFF3D6FD8),
                          onChanged: (v) async {
                            try {
                              if (v) {
                                await AlarmService.schedule(alarm.copyWith(enabled: true));
                              } else {
                                await AlarmService.cancel(alarm.id);
                              }
                              data.toggleAlarm(alarm.id, v);
                            } catch (_) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.isId ? 'Gagal menjadwalkan alarm. Periksa izin notifikasi dan alarm.' : 'Failed to schedule alarm. Check notification and alarm permissions.')));
                            }
                          },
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
