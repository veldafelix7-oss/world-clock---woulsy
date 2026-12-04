import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/alarm_item.dart';

/// Layanan alarm: menjadwalkan notifikasi full-screen agar alarm tetap
/// menyala walau aplikasi ditutup (butuh izin SCHEDULE_EXACT_ALARM & POST_NOTIFICATIONS).
class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: android),
    );
    _initialized = true;
  }

  static Future<void> schedule(AlarmItem alarm) async {
    if (!_initialized || !alarm.enabled) return;
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      alarm.hour,
      alarm.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    try {
      await _plugin.zonedSchedule(
        alarm.id,
        'Woulsy Alarm',
        alarm.label.isEmpty ? 'Alarm ${alarm.timeText}' : alarm.label,
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'woulsy_alarm',
            'Woulsy Alarm',
            channelDescription: 'Alarm Woulsy full screen',
            importance: Importance.max,
            priority: Priority.max,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Jangan crash kalau penjadwalan gagal (mis. tanpa izin exact alarm).
    }
  }

  static Future<void> cancel(int id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
