import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/alarm_item.dart';

@pragma('vm:entry-point')
void alarmNotificationActionBackground(NotificationResponse response) {
  AlarmService.handleNotificationResponse(response);
}

class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static String _zoneName = 'UTC';

  static Future<bool> requestPermissions() async {
    if (!_initialized) await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final notifications = await android.requestNotificationsPermission();
    final exact = await android.requestExactAlarmsPermission();
    return notifications != false && exact != false;
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    final name = await const MethodChannel('woulsy/timezone').invokeMethod<String>('getLocalTimeZone');
    if (name == null) throw StateError('Unknown device timezone');
    _zoneName = name;
    tz.setLocalLocation(tz.getLocation(name));
    await _plugin.initialize(
      const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: alarmNotificationActionBackground,
    );
    _initialized = true;
  }

  static Future<void> handleNotificationResponse(NotificationResponse response) async {
    if (response.actionId != 'snooze' || response.payload == null) return;
    try {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      final alarm = AlarmItem.fromJson(Map<String, dynamic>.from(data['alarm'] as Map));
      final zoneName = data['zone'] as String? ?? _zoneName;
      if (tz.timeZoneDatabase.locations.isEmpty) tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(zoneName));
      final when = tz.TZDateTime.now(tz.local).add(Duration(minutes: alarm.snoozeMinutes));
      final details = NotificationDetails(android: AndroidNotificationDetails(
        alarm.vibrate ? 'woulsy_alarm_vibrate' : 'woulsy_alarm_silent_vibration',
        'Woulsy Alarm', channelDescription: 'Scheduled alarm notifications',
        importance: Importance.max, priority: Priority.max,
        enableVibration: alarm.vibrate, category: AndroidNotificationCategory.alarm,
        actions: [
          AndroidNotificationAction('snooze', 'Tunda ${alarm.snoozeMinutes} mnt', showsUserInterface: false, cancelNotification: true),
          const AndroidNotificationAction('dismiss', 'Matikan', showsUserInterface: false, cancelNotification: true),
        ],
      ));
      await _plugin.zonedSchedule(
        alarm.id * 16 + 15, 'Woulsy Alarm', alarm.label.isEmpty ? 'Alarm ${alarm.timeText}' : alarm.label,
        when, details, payload: response.payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // The OS already displayed the notification; do not crash its background isolate.
    }
  }

  static NotificationDetails _details(AlarmItem alarm) => NotificationDetails(android: AndroidNotificationDetails(
    alarm.vibrate ? 'woulsy_alarm_vibrate' : 'woulsy_alarm_silent_vibration',
    'Woulsy Alarm', channelDescription: 'Scheduled alarm notifications',
    importance: Importance.max, priority: Priority.max,
    enableVibration: alarm.vibrate, category: AndroidNotificationCategory.alarm,
    actions: [
      AndroidNotificationAction('snooze', 'Tunda ${alarm.snoozeMinutes} mnt', showsUserInterface: false, cancelNotification: true),
      const AndroidNotificationAction('dismiss', 'Matikan', showsUserInterface: false, cancelNotification: true),
    ],
  ));

  static String _payload(AlarmItem alarm) => jsonEncode({'alarm': alarm.toJson(), 'zone': _zoneName});
  static String _title(AlarmItem alarm) => alarm.label.isEmpty ? 'Woulsy Alarm' : alarm.label;

  static Future<void> schedule(AlarmItem alarm) async {
    if (!_initialized) await initialize();
    if (!alarm.enabled) return;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final notifications = await android.requestNotificationsPermission();
      if (notifications == false) throw StateError('Notifikasi belum diizinkan di Android');
      final exact = await android.requestExactAlarmsPermission();
      if (exact == false) throw StateError('Izin alarm tepat waktu belum diberikan di Pengaturan Android');
    }
    await cancel(alarm.id);
    final now = tz.TZDateTime.now(tz.local);
    final details = _details(alarm);
    final payload = _payload(alarm);
    final days = [for (var i = 0; i < 7; i++) if (alarm.repeatDays[i]) i + 1];
    try {
      if (days.isEmpty) {
        var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, alarm.hour, alarm.minute);
        if (!when.isAfter(now)) when = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, alarm.hour, alarm.minute);
        await _plugin.zonedSchedule(alarm.id * 16, _title(alarm), 'Alarm ${alarm.timeText}', when, details,
          payload: payload, androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
      } else {
        for (final day in days) {
          var delta = (day - now.weekday + 7) % 7;
          var when = tz.TZDateTime(tz.local, now.year, now.month, now.day + delta, alarm.hour, alarm.minute);
          if (!when.isAfter(now)) { delta += 7; when = tz.TZDateTime(tz.local, now.year, now.month, now.day + delta, alarm.hour, alarm.minute); }
          await _plugin.zonedSchedule(alarm.id * 16 + day, _title(alarm), 'Alarm ${alarm.timeText}', when, details,
            payload: payload, androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime);
        }
      }
    } catch (error) {
      await cancel(alarm.id);
      rethrow;
    }
  }

  static Future<void> cancel(int id) async {
    if (!_initialized) return;
    // Also clear IDs used by the previous app release.
    for (var i = 0; i <= 7; i++) { await _plugin.cancel(id * 8 + i); }
    for (var i = 0; i <= 15; i++) { await _plugin.cancel(id * 16 + i); }
  }
  static Future<void> cancelAll() async { if (_initialized) await _plugin.cancelAll(); }
}
