import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/city_time.dart';

/// Jam analog dengan jarum yang bergerak real-time (repaint tiap 200 ms
/// agar jarum detik bergerak halus/sweep).
class AnalogClock extends StatefulWidget {
  final double size;
  final CityTime? city;
  const AnalogClock({super.key, this.size = 220, this.city});

  @override
  State<AnalogClock> createState() => _AnalogClockState();
}

class _AnalogClockState extends State<AnalogClock> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _AnalogClockPainter(widget.city?.localNow() ?? _now),
      ),
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  final DateTime now;
  _AnalogClockPainter(this.now);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Wajah jam
    final facePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, facePaint);

    final ringPaint = Paint()
      ..color = const Color(0xFF3D6FD8).withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.03;
    canvas.drawCircle(center, radius - ringPaint.strokeWidth / 2, ringPaint);

    // Tanda jam (12 titik besar + 60 titik kecil)
    for (var i = 0; i < 60; i++) {
      final isHour = i % 5 == 0;
      final angle = i * 6 * math.pi / 180;
      final inner = radius * (isHour ? 0.78 : 0.86);
      final outer = radius * 0.92;
      final p = Paint()
        ..color = isHour ? const Color(0xFF2B2F36) : Colors.grey.shade400
        ..strokeWidth = isHour ? radius * 0.02 : radius * 0.008
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        p,
      );
    }

    final hourAngle =
        ((now.hour % 12) + now.minute / 60) * 30 * math.pi / 180 - math.pi / 2;
    final minuteAngle = (now.minute + now.second / 60) * 6 * math.pi / 180 - math.pi / 2;
    final secondAngle = (now.second + now.millisecond / 1000) * 6 * math.pi / 180 - math.pi / 2;

    void hand(double angle, double length, double width, Color color) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        center - Offset(math.cos(angle) * radius * 0.12, math.sin(angle) * radius * 0.12),
        center + Offset(math.cos(angle) * length, math.sin(angle) * length),
        p,
      );
    }

    hand(hourAngle, radius * 0.45, radius * 0.045, const Color(0xFF2B2F36));
    hand(minuteAngle, radius * 0.68, radius * 0.032, const Color(0xFF2B2F36));
    hand(secondAngle, radius * 0.78, radius * 0.012, const Color(0xFF5B8DEF));

    canvas.drawCircle(center, radius * 0.05, Paint()..color = const Color(0xFF5B8DEF));
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) => true;
}
