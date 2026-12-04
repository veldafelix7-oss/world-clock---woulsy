import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alarm_item.dart';
import '../models/city_time.dart';

/// Data aplikasi: daftar kota & alarm, disimpan sebagai JSON di SharedPreferences.
class DataProvider extends ChangeNotifier {
  static const _kCities = 'cities_json';
  static const _kAlarms = 'alarms_json';

  /// Daftar kota bawaan yang bisa dipilih pengguna.
  static const List<CityTime> cityPresets = [
    CityTime(name: 'Jakarta', country: 'Indonesia', utcOffsetHours: 7),
    CityTime(name: 'Tokyo', country: 'Jepang', utcOffsetHours: 9),
    CityTime(name: 'Seoul', country: 'Korea Selatan', utcOffsetHours: 9),
    CityTime(name: 'Singapore', country: 'Singapura', utcOffsetHours: 8),
    CityTime(name: 'Bangkok', country: 'Thailand', utcOffsetHours: 7),
    CityTime(name: 'Dubai', country: 'UAE', utcOffsetHours: 4),
    CityTime(name: 'London', country: 'Inggris', utcOffsetHours: 0),
    CityTime(name: 'Paris', country: 'Prancis', utcOffsetHours: 1),
    CityTime(name: 'New York', country: 'Amerika Serikat', utcOffsetHours: -5),
    CityTime(name: 'Los Angeles', country: 'Amerika Serikat', utcOffsetHours: -8),
    CityTime(name: 'Sydney', country: 'Australia', utcOffsetHours: 10),
    CityTime(name: 'Nganjuk', country: 'Indonesia', utcOffsetHours: 7),
  ];

  List<CityTime> _cities = const [
    CityTime(name: 'Jakarta', country: 'Indonesia', utcOffsetHours: 7),
  ];
  List<AlarmItem> _alarms = [];

  List<CityTime> get cities => List.unmodifiable(_cities);
  List<AlarmItem> get alarms => List.unmodifiable(_alarms);

  CityTime? get defaultCity {
    for (final c in _cities) {
      if (c.name == 'Jakarta') return c;
    }
    return _cities.isEmpty ? null : _cities.first;
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final citiesJson = p.getString(_kCities);
    if (citiesJson != null) {
      _cities = (jsonDecode(citiesJson) as List)
          .map((e) => CityTime.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    final alarmsJson = p.getString(_kAlarms);
    if (alarmsJson != null) {
      _alarms = (jsonDecode(alarmsJson) as List)
          .map((e) => AlarmItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _saveCities() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kCities, jsonEncode(_cities.map((c) => c.toJson()).toList()));
  }

  Future<void> _saveAlarms() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kAlarms, jsonEncode(_alarms.map((a) => a.toJson()).toList()));
  }

  bool addCity(CityTime city) {
    if (_cities.any((c) => c.name == city.name)) return false;
    _cities = [..._cities, city];
    _saveCities();
    notifyListeners();
    return true;
  }

  void removeCity(String name) {
    _cities = _cities.where((c) => c.name != name).toList();
    _saveCities();
    notifyListeners();
  }

  void reorderCities(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _cities.removeAt(oldIndex);
    _cities.insert(newIndex, item);
    _saveCities();
    notifyListeners();
  }

  int addAlarm(AlarmItem alarm) {
    var id = DateTime.now().millisecondsSinceEpoch % 100000000;
    while (_alarms.any((a) => a.id == id)) { id = (id + 1) % 100000000; }
    final newAlarm = AlarmItem(
      id: id,
      hour: alarm.hour,
      minute: alarm.minute,
      label: alarm.label,
      repeatDays: alarm.repeatDays,
      enabled: alarm.enabled,
      snoozeMinutes: alarm.snoozeMinutes,
      vibrate: alarm.vibrate,
    );
    _alarms = [..._alarms, newAlarm];
    _saveAlarms();
    notifyListeners();
    return id;
  }

  void toggleAlarm(int id, bool enabled) {
    _alarms = _alarms
        .map((a) => a.id == id ? a.copyWith(enabled: enabled) : a)
        .toList();
    _saveAlarms();
    notifyListeners();
  }

  void updateAlarm(AlarmItem updated) {
    _alarms = _alarms.map((a) => a.id == updated.id ? updated : a).toList();
    _saveAlarms();
    notifyListeners();
  }

  void removeAlarm(int id) {
    _alarms = _alarms.where((a) => a.id != id).toList();
    _saveAlarms();
    notifyListeners();
  }
}
