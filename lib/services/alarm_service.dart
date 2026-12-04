import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/alarm_item.dart';

class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    final name = await const MethodChannel('woulsy/timezone').invokeMethod<String>('getLocalTimeZone');
    if (name == null) throw StateError('Unknown device timezone');
    tz.setLocalLocation(tz.getLocation(name));
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _initialized = true;
  }

  static Future<void> schedule(AlarmItem alarm) async {
    if (!_initialized) await initialize();
    if (!alarm.enabled) return;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final notifications = await android.requestNotificationsPermission();
      if (notifications == false) throw StateError('Notification permission denied');
      final exact = await android.requestExactAlarmsPermission();
      if (exact == false) throw StateError('Exact alarm permission denied');
    }
    await cancel(alarm.id);
    final now = tz.TZDateTime.now(tz.local);
    final details = NotificationDetails(android: AndroidNotificationDetails(
      alarm.vibrate ? 'woulsy_alarm_vibrate' : 'woulsy_alarm_silent_vibration',
      'Woulsy Alarm',
      channelDescription: 'Scheduled alarm notifications',
      importance: Importance.max, priority: Priority.max,
      enableVibration: alarm.vibrate,
      category: AndroidNotificationCategory.alarm,
    ));
    final days = <int>[];
    for (var i = 0; i < 7; i++) {
      if (alarm.repeatDays[i]) days.add(i + 1);
    }
    try {
      if (days.isEmpty) {
        var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, alarm.hour, alarm.minute);
        if (!when.isAfter(now)) when = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, alarm.hour, alarm.minute);
        await _plugin.zonedSchedule(alarm.id * 8, 'Woulsy Alarm', alarm.label.isEmpty ? 'Alarm ${alarm.timeText}' : alarm.label, when, details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
      } else {
        for (final day in days) {
          var delta = (day - now.weekday + 7) % 7;
          var when = tz.TZDateTime(tz.local, now.year, now.month, now.day + delta, alarm.hour, alarm.minute);
          if (!when.isAfter(now)) {
            delta += 7;
            when = tz.TZDateTime(tz.local, now.year, now.month, now.day + delta, alarm.hour, alarm.minute);
          }
          await _plugin.zonedSchedule(alarm.id * 8 + day, 'Woulsy Alarm', alarm.label.isEmpty ? 'Alarm ${alarm.timeText}' : alarm.label, when, details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime);
        }
      }
    } catch (_) {
      await cancel(alarm.id);
      rethrow;
    }
  }

  static Future<void> cancel(int id) async {
    if (!_initialized) return;
    for (var i = 0; i <= 7; i++) { await _plugin.cancel(id * 8 + i); }
  }
  static Future<void> cancelAll() async {
    if (_initialized) await _plugin.cancelAll();
  }
}
