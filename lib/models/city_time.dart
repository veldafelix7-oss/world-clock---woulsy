import 'package:timezone/timezone.dart' as tz;

/// Model satu kota pada daftar waktu dunia.
/// v1 memakai offset UTC manual (jam standar, tanpa DST).
class CityTime {
  final String name;
  final String country;
  final double utcOffsetHours; // contoh: Jakarta = 7.0, London = 0.0

  const CityTime({
    required this.name,
    required this.country,
    required this.utcOffsetHours,
  });

  /// Waktu sekarang di kota ini (dihitung dari UTC + offset).
  DateTime localNow() {
    const zones = {
      'Jakarta': 'Asia/Jakarta', 'Nganjuk': 'Asia/Jakarta',
      'Tokyo': 'Asia/Tokyo', 'Seoul': 'Asia/Seoul',
      'Singapore': 'Asia/Singapore', 'Bangkok': 'Asia/Bangkok',
      'Dubai': 'Asia/Dubai', 'London': 'Europe/London',
      'Paris': 'Europe/Paris', 'New York': 'America/New_York',
      'Los Angeles': 'America/Los_Angeles', 'Sydney': 'Australia/Sydney',
    };
    final zone = zones[name];
    if (zone != null) return tz.TZDateTime.now(tz.getLocation(zone));
    return DateTime.now().toUtc().add(Duration(minutes: (utcOffsetHours * 60).round()));
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'utcOffsetHours': utcOffsetHours,
      };

  factory CityTime.fromJson(Map<String, dynamic> json) => CityTime(
        name: json['name'] as String,
        country: json['country'] as String,
        utcOffsetHours: (json['utcOffsetHours'] as num).toDouble(),
      );

  CityTime copyWith({String? name, String? country, double? utcOffsetHours}) =>
      CityTime(
        name: name ?? this.name,
        country: country ?? this.country,
        utcOffsetHours: utcOffsetHours ?? this.utcOffsetHours,
      );

  @override
  String toString() => '$name, $country (UTC${utcOffsetHours >= 0 ? '+' : ''}$utcOffsetHours)';
}
