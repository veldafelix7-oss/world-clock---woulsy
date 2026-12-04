import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Semua pengaturan pengguna, disimpan permanen di SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  static const _kAnalog = 'analog_clock';
  static const _kHour24 = 'hour_24';
  static const _kShowSeconds = 'show_seconds';
  static const _kTextScale = 'text_scale'; // 0=kecil 1=normal 2=besar
  static const _kLanguage = 'language'; // 'id' / 'en'
  static const _kAnimations = 'animations_on';
  static const _kDefaultCity = 'default_city';
  static const _kSnooze = 'snooze_minutes';
  static const _kVibrate = 'vibrate';
  static const _kAlarmTone = 'alarm_tone';

  bool _analogClock = false;
  bool _hour24 = true;
  bool _showSeconds = true;
  int _textScaleIndex = 1;
  String _language = 'id';
  bool _animationsOn = true;
  String _defaultCity = 'Jakarta';
  int _snoozeMinutes = 10;
  bool _vibrate = true;
  String _alarmTone = 'default';

  bool get analogClock => _analogClock;
  bool get hour24 => _hour24;
  bool get showSeconds => _showSeconds;
  int get textScaleIndex => _textScaleIndex;
  double get textScale => [0.85, 1.0, 1.2][_textScaleIndex];
  String get language => _language;
  Locale get locale => Locale(_language);
  bool get animationsOn => _animationsOn;
  String get defaultCity => _defaultCity;
  int get snoozeMinutes => _snoozeMinutes;
  bool get vibrate => _vibrate;
  String get alarmTone => _alarmTone;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _analogClock = p.getBool(_kAnalog) ?? false;
    _hour24 = p.getBool(_kHour24) ?? true;
    _showSeconds = p.getBool(_kShowSeconds) ?? true;
    _textScaleIndex = p.getInt(_kTextScale) ?? 1;
    _language = p.getString(_kLanguage) ?? 'id';
    _animationsOn = p.getBool(_kAnimations) ?? true;
    _defaultCity = p.getString(_kDefaultCity) ?? 'Jakarta';
    _snoozeMinutes = p.getInt(_kSnooze) ?? 10;
    _vibrate = p.getBool(_kVibrate) ?? true;
    _alarmTone = p.getString(_kAlarmTone) ?? 'default';
    notifyListeners();
  }

  Future<void> _save(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool) {
      await p.setBool(key, value);
    } else if (value is int) {
      await p.setInt(key, value);
    } else if (value is String) {
      await p.setString(key, value);
    } else if (value is double) {
      await p.setDouble(key, value);
    }
  }

  set analogClock(bool v) { _analogClock = v; _save(_kAnalog, v); notifyListeners(); }
  set hour24(bool v) { _hour24 = v; _save(_kHour24, v); notifyListeners(); }
  set showSeconds(bool v) { _showSeconds = v; _save(_kShowSeconds, v); notifyListeners(); }
  set textScaleIndex(int v) { _textScaleIndex = v.clamp(0, 2); _save(_kTextScale, _textScaleIndex); notifyListeners(); }
  set language(String v) { _language = v; _save(_kLanguage, v); notifyListeners(); }
  set animationsOn(bool v) { _animationsOn = v; _save(_kAnimations, v); notifyListeners(); }
  set defaultCity(String v) { _defaultCity = v; _save(_kDefaultCity, v); notifyListeners(); }
  set snoozeMinutes(int v) { _snoozeMinutes = v; _save(_kSnooze, v); notifyListeners(); }
  set vibrate(bool v) { _vibrate = v; _save(_kVibrate, v); notifyListeners(); }
  set alarmTone(String v) { _alarmTone = v; _save(_kAlarmTone, v); notifyListeners(); }
}
