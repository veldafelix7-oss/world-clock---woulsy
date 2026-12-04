/// Model satu alarm.
class AlarmItem {
  final int id;
  final int hour; // 0-23
  final int minute; // 0-59
  final String label;
  final List<bool> repeatDays; // length 7, index 0 = Senin ... 6 = Minggu
  final bool enabled;
  final int snoozeMinutes; // 5 / 10 / 15
  final bool vibrate;

  AlarmItem({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    List<bool>? repeatDays,
    this.enabled = true,
    this.snoozeMinutes = 10,
    this.vibrate = true,
  }) : repeatDays = repeatDays ?? List<bool>.filled(7, false);

  String get timeText {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  AlarmItem copyWith({
    int? id,
    int? hour,
    int? minute,
    String? label,
    List<bool>? repeatDays,
    bool? enabled,
    int? snoozeMinutes,
    bool? vibrate,
  }) =>
      AlarmItem(
        id: id ?? this.id,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        label: label ?? this.label,
        repeatDays: repeatDays ?? this.repeatDays,
        enabled: enabled ?? this.enabled,
        snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
        vibrate: vibrate ?? this.vibrate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'repeatDays': repeatDays,
        'enabled': enabled,
        'snoozeMinutes': snoozeMinutes,
        'vibrate': vibrate,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> json) => AlarmItem(
        id: json['id'] as int,
        hour: json['hour'] as int,
        minute: json['minute'] as int,
        label: json['label'] as String,
        repeatDays: (json['repeatDays'] as List).map((e) => e as bool).toList(),
        enabled: json['enabled'] as bool,
        snoozeMinutes: json['snoozeMinutes'] as int,
        vibrate: json['vibrate'] as bool,
      );
}
