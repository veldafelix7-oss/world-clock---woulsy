import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  final Stopwatch _sw = Stopwatch();
  Timer? _timer;
  final List<Duration> _laps = [];

  bool get _running => _sw.isRunning;

  void _toggle() {
    setState(() {
      if (_sw.isRunning) {
        _sw.stop();
        _timer?.cancel();
      } else {
        _sw.start();
        _timer = Timer.periodic(const Duration(milliseconds: 30), (_) => setState(() {}));
      }
    });
  }

  void _lap() {
    if (!_sw.isRunning) return;
    setState(() => _laps.insert(0, _sw.elapsed));
  }

  void _reset() {
    setState(() {
      _sw.stop();
      _sw.reset();
      _timer?.cancel();
      _laps.clear();
    });
  }

  String _fmt(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    final cs = ((d.inMilliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$h:$m:$s.$cs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scale = context.watch<SettingsProvider>().textScale;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(l.tabStopwatch,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).textTheme.bodyMedium?.color)),
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  _fmt(_sw.elapsed),
                  style: TextStyle(
                    fontSize: 48 * scale,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _GlassButton(
                  label: _running ? l.pause : l.start,
                  icon: _running ? Icons.pause : Icons.play_arrow,
                  onTap: _toggle,
                  primary: true,
                ),
                _GlassButton(label: l.lap, icon: Icons.flag_outlined, onTap: _lap),
                _GlassButton(label: l.reset, icon: Icons.refresh, onTap: _reset),
              ],
            ),
            if (_laps.isNotEmpty) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(l.laps,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyMedium?.color)),
              ),
              ..._laps.asMap().entries.map((e) => GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Lap ${_laps.length - e.key}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyMedium?.color)),
                        Text(_fmt(e.value),
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                                fontFeatures: [FontFeature.tabularFigures()])),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  const _GlassButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
          decoration: BoxDecoration(
            color: primary
                ? const Color(0xFF5B8DEF).withOpacity(0.9)
                : Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.7)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: primary ? Colors.white : Theme.of(context).colorScheme.primary, size: 20),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primary ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color)),
            ],
          ),
        ),
      ),
    );
  }
}
