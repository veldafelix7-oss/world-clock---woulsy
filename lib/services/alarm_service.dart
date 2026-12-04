import 'package:flutter/services.dart';
import '../models/alarm_item.dart';

/// Alarm scheduling is handled by Android AlarmManager so release builds do
/// not rely on notification-plugin JSON caches that can fail on some phones.
class AlarmService {
  static const MethodChannel _channel = MethodChannel('woulsy/alarm');

  static Future<void> initialize() async {}

  static Future<bool> requestPermissions() async =>
      await _channel.invokeMethod<bool>('requestPermissions') ?? false;

  static Future<void> schedule(AlarmItem alarm) async {
    if (!alarm.enabled) return;
    await _channel.invokeMethod<void>('schedule', {
      'id': alarm.id,
      'hour': alarm.hour,
      'minute': alarm.minute,
      'label': alarm.label,
      'repeatDays': alarm.repeatDays,
      'snoozeMinutes': alarm.snoozeMinutes,
      'vibrate': alarm.vibrate,
      'enabled': alarm.enabled,
    });
  }

  static Future<void> cancel(int id) async {
    await _channel.invokeMethod<void>('cancel', {'id': id});
  }

  static Future<void> cancelAll() async {
    await _channel.invokeMethod<void>('cancelAll');
  }
}
