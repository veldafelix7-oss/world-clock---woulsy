import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences shared by the clock, alarm, and customization screens.
class SettingsProvider extends ChangeNotifier {
  static const _kAnalog = 'analog_clock';
  static const _kHour24 = 'hour_24';
  static const _kShowSeconds = 'show_seconds';
  static const _kTextScale = 'text_scale';
  static const _kLanguage = 'language';
  static const _kAnimations = 'animations_on';
  static const _kDefaultCity = 'default_city';
  static const _kSnooze = 'snooze_minutes';
  static const _kVibrate = 'vibrate';
  static const _kAlarmTone = 'alarm_tone';
  static const _kThemeMode = 'theme_mode';
  static const _kAccent = 'clock_accent';
  static const _kClockSize = 'clock_size';
  static const _kClockFont = 'clock_font';
  static const _kClockOpacity = 'clock_opacity';
  static const _kPreset = 'clock_preset';
  static const _kHomeSections = 'home_sections';
  static const _kCustomClockPresets = 'custom_clock_presets';

  bool _analogClock = false, _hour24 = true, _showSeconds = true;
  int _textScaleIndex = 1, _snoozeMinutes = 10, _clockSize = 1;
  String _language = 'id', _defaultCity = 'Jakarta', _alarmTone = 'default';
  String _themeMode = 'light', _clockPreset = 'classic';
  int _clockAccent = 0xFF3D6FD8;
  int _clockFontIndex = 0;
  double _clockGlassOpacity = 0.55;
  bool _animationsOn = true, _vibrate = true;
  List<String> _homeSections = ['greeting', 'clock', 'world'];
  List<Map<String, dynamic>> _customClockPresets = [];

  bool get analogClock => _analogClock;
  bool get hour24 => _hour24;
  bool get showSeconds => _showSeconds;
  int get textScaleIndex => _textScaleIndex;
  double get textScale => [0.85, 1.0, 1.2][_textScaleIndex.clamp(0, 2)];
  String get language => _language;
  Locale get locale => Locale(_language);
  bool get animationsOn => _animationsOn;
  String get defaultCity => _defaultCity;
  int get snoozeMinutes => _snoozeMinutes;
  bool get vibrate => _vibrate;
  String get alarmTone => _alarmTone;
  String get themeMode => _themeMode;
  ThemeMode get flutterThemeMode => switch (_themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
  Color get clockAccent => Color(_clockAccent);
  int get clockSize => _clockSize;
  int get clockFontIndex => _clockFontIndex;
  double get clockGlassOpacity => _clockGlassOpacity;
  String get clockPreset => _clockPreset;
  List<String> get homeSections => List.unmodifiable(_homeSections);
  List<Map<String, dynamic>> get customClockPresets => _customClockPresets.map((p) => Map<String, dynamic>.from(p)).toList();

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _analogClock = p.getBool(_kAnalog) ?? false;
    _hour24 = p.getBool(_kHour24) ?? true;
    _showSeconds = p.getBool(_kShowSeconds) ?? true;
    _textScaleIndex = (p.getInt(_kTextScale) ?? 1).clamp(0, 2);
    _language = p.getString(_kLanguage) ?? 'id';
    _animationsOn = p.getBool(_kAnimations) ?? true;
    _defaultCity = p.getString(_kDefaultCity) ?? 'Jakarta';
    _snoozeMinutes = p.getInt(_kSnooze) ?? 10;
    _vibrate = p.getBool(_kVibrate) ?? true;
    _alarmTone = p.getString(_kAlarmTone) ?? 'default';
    _themeMode = p.getString(_kThemeMode) ?? 'light';
    _clockAccent = p.getInt(_kAccent) ?? 0xFF3D6FD8;
    _clockSize = (p.getInt(_kClockSize) ?? 1).clamp(0, 2);
    _clockFontIndex = (p.getInt(_kClockFont) ?? 0).clamp(0, 3);
    _clockGlassOpacity = (p.getInt(_kClockOpacity) ?? 55).clamp(20, 90) / 100;
    _clockPreset = p.getString(_kPreset) ?? 'classic';
    _homeSections = p.getStringList(_kHomeSections) ?? ['greeting', 'clock', 'world'];
    try {
      _customClockPresets = (jsonDecode(p.getString(_kCustomClockPresets) ?? '[]') as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) { _customClockPresets = []; }
    notifyListeners();
  }

  Future<void> _save(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool) await p.setBool(key, value);
    if (value is int) await p.setInt(key, value);
    if (value is String) await p.setString(key, value);
    if (value is List<String>) await p.setStringList(key, value);
  }

  void _changed(String key, Object value) { _save(key, value); notifyListeners(); }
  set analogClock(bool v) { _analogClock = v; _changed(_kAnalog, v); }
  set hour24(bool v) { _hour24 = v; _changed(_kHour24, v); }
  set showSeconds(bool v) { _showSeconds = v; _changed(_kShowSeconds, v); }
  set textScaleIndex(int v) { _textScaleIndex = v.clamp(0, 2); _changed(_kTextScale, _textScaleIndex); }
  set language(String v) { _language = v; _changed(_kLanguage, v); }
  set animationsOn(bool v) { _animationsOn = v; _changed(_kAnimations, v); }
  set defaultCity(String v) { _defaultCity = v; _changed(_kDefaultCity, v); }
  set snoozeMinutes(int v) { _snoozeMinutes = v; _changed(_kSnooze, v); }
  set vibrate(bool v) { _vibrate = v; _changed(_kVibrate, v); }
  set alarmTone(String v) { _alarmTone = v; _changed(_kAlarmTone, v); }
  set themeMode(String v) { _themeMode = v; _changed(_kThemeMode, v); }
  set clockAccent(Color v) { _clockAccent = v.value; _changed(_kAccent, _clockAccent); }
  set clockSize(int v) { _clockSize = v.clamp(0, 2); _changed(_kClockSize, _clockSize); }
  set clockFontIndex(int v) { _clockFontIndex = v.clamp(0, 3); _changed(_kClockFont, _clockFontIndex); }
  set clockGlassOpacity(double v) { _clockGlassOpacity = v.clamp(0.2, 0.9); _changed(_kClockOpacity, (_clockGlassOpacity * 100).round()); }
  set clockPreset(String v) { _clockPreset = v; _changed(_kPreset, v); }
  set homeSections(List<String> v) { _homeSections = List.of(v); _changed(_kHomeSections, _homeSections); }

  Future<void> saveClockPreset(String name) async {
    _customClockPresets.add({'name': name, 'analog': _analogClock, 'hour24': _hour24,
      'seconds': _showSeconds, 'accent': _clockAccent, 'size': _clockSize, 'font': _clockFontIndex, 'opacity': (_clockGlassOpacity * 100).round()});
    final p = await SharedPreferences.getInstance();
    await p.setString(_kCustomClockPresets, jsonEncode(_customClockPresets));
    notifyListeners();
  }

  void applyClockPreset(Map<String, dynamic> preset) {
    analogClock = preset['analog'] as bool? ?? false;
    hour24 = preset['hour24'] as bool? ?? true;
    showSeconds = preset['seconds'] as bool? ?? true;
    clockAccent = Color(preset['accent'] as int? ?? 0xFF3D6FD8);
    clockSize = preset['size'] as int? ?? 1;
    clockFontIndex = preset['font'] as int? ?? 0;
    clockGlassOpacity = (preset['opacity'] as int? ?? 55) / 100;
    clockPreset = preset['name'] as String? ?? 'custom';
  }
}
