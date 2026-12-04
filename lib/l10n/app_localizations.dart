import 'package:flutter/widgets.dart';

/// Localization sederhana tanpa codegen: Indonesia (default) + English.
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const supportedLocales = <Locale>[Locale('id'), Locale('en')];

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  bool get isId => locale.languageCode == 'id';

  String t(String id, String en) => isId ? id : en;

  String get appName => 'Woulsy';
  String get tabHome => t('Jam', 'Clock');
  String get tabAlarm => t('Alarm', 'Alarm');
  String get tabStopwatch => t('Stopwatch', 'Stopwatch');
  String get tabSettings => t('Pengaturan', 'Settings');

  String get goodMorning => t('Selamat pagi', 'Good morning');
  String get goodAfternoon => t('Selamat siang', 'Good afternoon');
  String get goodEvening => t('Selamat sore', 'Good evening');
  String get goodNight => t('Selamat malam', 'Good night');

  String get worldTime => t('Waktu Dunia', 'World Time');
  String get addCity => t('Tambah Kota', 'Add City');
  String get emptyCities => t('Belum ada kota. Tambahkan sekarang!', 'No cities yet. Add one now!');
  String get faster => t('jam lebih cepat', 'hours ahead');
  String get slower => t('jam lebih lambat', 'hours behind');
  String get sameTime => t('Waktu sama', 'Same time');
  String get yesterday => t('kemarin', 'yesterday');
  String get tomorrow => t('besok', 'tomorrow');

  String get addAlarm => t('Tambah Alarm', 'Add Alarm');
  String get label => t('Label', 'Label');
  String get repeat => t('Ulangi', 'Repeat');
  String get sound => t('Suara', 'Sound');
  String get snooze => t('Snooze', 'Snooze');
  String get snoozeAlarm => t('Snooze alarm', 'Snooze alarm');
  String get dismiss => t('Hentikan', 'Dismiss');
  String get noAlarm => t('Belum ada alarm', 'No alarms yet');

  String get start => t('Mulai', 'Start');
  String get pause => t('Jeda', 'Pause');
  String get lap => t('Lap', 'Lap');
  String get reset => t('Reset', 'Reset');
  String get laps => t('Catatan Lap', 'Laps');

  String get appearance => t('Tampilan', 'Appearance');
  String get clockFace => t('Bentuk jam utama', 'Main clock face');
  String get digital => t('Digital', 'Digital');
  String get analog => t('Analog', 'Analog');
  String get timeFormat => t('Format waktu', 'Time format');
  String get hour12 => t('12 jam', '12-hour');
  String get hour24 => t('24 jam', '24-hour');
  String get showSeconds => t('Tampilkan detik', 'Show seconds');
  String get textSize => t('Ukuran teks', 'Text size');
  String get small => t('Kecil', 'Small');
  String get normal => t('Normal', 'Normal');
  String get large => t('Besar', 'Large');
  String get language => t('Bahasa', 'Language');
  String get alarmSound => t('Alarm & Suara', 'Alarm & Sound');
  String get alarmTone => t('Nada alarm', 'Alarm tone');
  String get volume => t('Volume', 'Volume');
  String get vibrate => t('Getar', 'Vibrate');
  String get defaultSnooze => t('Snooze default', 'Default snooze');
  String get minutes => t('menit', 'min');
  String get general => t('Umum', 'General');
  String get defaultCity => t('Kota default beranda', 'Default home city');
  String get animations => t('Animasi aplikasi', 'App animations');
  String get about => t('Tentang', 'About');
  String get aboutBody => t('Woulsy v1.0 — jam dunia, alarm & stopwatch dengan desain glass.', 'Woulsy v1.0 — world clock, alarm & stopwatch with a glass design.');
  String get on => t('Nyala', 'On');
  String get off => t('Mati', 'Off');
  String get save => t('Simpan', 'Save');
  String get cancel => t('Batal', 'Cancel');
  String get delete => t('Hapus', 'Delete');
  String get edit => t('Ubah', 'Edit');
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['id', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
