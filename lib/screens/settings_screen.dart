import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/data_provider.dart';
import '../providers/settings_provider.dart';
import '../services/alarm_service.dart';
import '../widgets/analog_clock.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final l = AppLocalizations.of(context);
    final id = l.isId;
    Widget tile(IconData icon, String title, String subtitle, VoidCallback tap) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(onTap: tap, child: Row(children: [
        Icon(icon, color: s.clockAccent, size: 26), const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 3), Text(subtitle, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
        ])), const Icon(Icons.chevron_right),
      ])),
    );
    return Scaffold(backgroundColor: Colors.transparent, body: SafeArea(child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 14), child: Text(l.tabSettings, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))),
        tile(Icons.watch_later_outlined, id ? 'Jam & Tampilan' : 'Clock & Appearance', id ? 'Bentuk, warna, ukuran, preset' : 'Face, color, size and presets', () => _push(context, const ClockCustomizerScreen())),
        tile(Icons.dashboard_customize_outlined, id ? 'Beranda aplikasi' : 'App home screen', id ? 'Atur elemen beranda Woulsy' : 'Choose what appears on Woulsy home', () => _push(context, const AppHomeCustomizerScreen())),
        tile(Icons.phone_android, id ? 'Layar utama & layar kunci HP' : 'Phone home & lock screen', id ? 'Widget jam Android dan batasan layar kunci' : 'Android clock widget and lock-screen limits', () => _push(context, const PhoneDisplayInfoScreen())),
        const SizedBox(height: 10),
        _SectionTitle(id ? 'Tampilan aplikasi' : 'App appearance'),
        _ChoiceCard(title: id ? 'Tema' : 'Theme', value: s.themeMode, values: const ['system', 'light', 'dark'], labels: id ? const ['Ikuti tema HP', 'Terang', 'Gelap'] : const ['System', 'Light', 'Dark'], onChanged: (v) => s.themeMode = v),
        _SectionTitle(id ? 'Bahasa' : 'Language'),
        _ChoiceCard(title: id ? 'Bahasa aplikasi' : 'App language', value: s.language, values: const ['id', 'en'], labels: const ['Bahasa Indonesia', 'English'], onChanged: (v) => s.language = v),
        _SectionTitle(id ? 'Alarm' : 'Alarms'),
        GlassCard(child: Column(children: [
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Getar' : 'Vibrate'), value: s.vibrate, onChanged: (v) => s.vibrate = v),
          const Divider(height: 1),
          _ChoiceCard(title: id ? 'Tunda alarm (snooze)' : 'Snooze duration', value: '${s.snoozeMinutes}', values: const ['5', '10', '15', '20'], labels: const ['5 menit', '10 menit', '15 menit', '20 menit'], onChanged: (v) => s.snoozeMinutes = int.parse(v), compact: true),
          const Divider(height: 1),
          ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.security, color: s.clockAccent), title: Text(id ? 'Periksa izin alarm' : 'Check alarm permissions'), subtitle: Text(id ? 'Notifikasi dan alarm tepat waktu' : 'Notifications and exact alarms'), onTap: () async {
            try {
              final ok = await AlarmService.requestPermissions();
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? (id ? 'Permintaan izin selesai. Jika alarm masih gagal, periksa akses alarm di Pengaturan Android.' : 'Permission request complete. If alarms still fail, check exact-alarm access in Android Settings.') : (id ? 'Izin belum lengkap.' : 'Permissions are incomplete.'))));
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${id ? 'Izin gagal' : 'Permission failed'}: $e')));
            }
          }),
        ])),
        _SectionTitle(id ? 'Umum' : 'General'),
        Consumer<DataProvider>(builder: (context, data, _) => _ChoiceCard(title: id ? 'Kota default beranda' : 'Default home city', value: data.cities.any((c) => c.name == s.defaultCity) ? s.defaultCity : (data.cities.firstOrNull?.name ?? 'Jakarta'), values: data.cities.map((c) => c.name).toList(), labels: data.cities.map((c) => c.name).toList(), onChanged: (v) => s.defaultCity = v)),
        GlassCard(child: SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Animasi halus' : 'Smooth animations'), subtitle: Text(id ? 'Matikan untuk navigasi instan' : 'Turn off for instant navigation'), value: s.animationsOn, onChanged: (v) => s.animationsOn = v)),
        const SizedBox(height: 12),
        GlassCard(child: Text(id ? 'Woulsy • Jam dunia, alarm, dan stopwatch' : 'Woulsy • World clock, alarms, and stopwatch', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor))),
      ],
    )));
  }

  void _push(BuildContext context, Widget page) {
    final animate = context.read<SettingsProvider>().animationsOn;
    Navigator.of(context).push(PageRouteBuilder(pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration(milliseconds: animate ? 380 : 0),
      transitionsBuilder: (_, animation, __, child) => animate
        ? FadeTransition(opacity: animation, child: SlideTransition(position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child))
        : child));
  }
}

class _SectionTitle extends StatelessWidget {
  final String text; const _SectionTitle(this.text);
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)));
}

class _ChoiceCard extends StatelessWidget {
  final String title, value;
  final List<String> values, labels;
  final ValueChanged<String> onChanged;
  final bool compact;
  const _ChoiceCard({required this.title, required this.value, required this.values, required this.labels, required this.onChanged, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final index = values.indexOf(value);
    final selectedLabel = labels.isEmpty ? value : labels[index < 0 ? 0 : index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        onTap: values.isEmpty ? null : () {
          showModalBottomSheet<void>(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (sheetContext) => Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    decoration: BoxDecoration(
                      color: (dark ? const Color(0xFF20242C) : const Color(0xFFF8F8FC)).withOpacity(.94),
                      border: Border.all(color: Colors.white.withOpacity(.65)),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const SizedBox(height: 10),
                        Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(.4), borderRadius: BorderRadius.circular(4))),
                        Padding(padding: const EdgeInsets.all(16), child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
                        ...List.generate(values.length, (i) => ListTile(
                          title: Text(labels[i]),
                          trailing: values[i] == value ? Icon(Icons.check_circle, color: settings.clockAccent) : null,
                          onTap: () { onChanged(values[i]); Navigator.pop(sheetContext); },
                        )),
                        const SizedBox(height: 8),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 4 : 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
            const SizedBox(height: 4),
            Row(children: [Expanded(child: Text(selectedLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))), Icon(Icons.expand_more, color: Theme.of(context).hintColor)]),
          ]),
        ),
      ),
    );
  }
}

class ClockCustomizerScreen extends StatelessWidget {
  const ClockCustomizerScreen({super.key});
  static const colors = [Color(0xFF3D6FD8), Color(0xFF00A896), Color(0xFF8A5CF6), Color(0xFFE56B6F), Color(0xFF222831), Color(0xFFFF9F1C), Color(0xFF0077B6), Color(0xFFB56576)];
  static const presets = [
    {'name':'Classic', 'id':'Klasik', 'analog':false, 'hour24':true, 'seconds':true, 'accent':0xFF3D6FD8, 'size':1, 'font':0, 'opacity':55},
    {'name':'Minimal', 'id':'Minimalis', 'analog':false, 'hour24':true, 'seconds':false, 'accent':0xFF222831, 'size':2, 'font':0, 'opacity':38},
    {'name':'Analog Blue', 'id':'Analog Biru', 'analog':true, 'hour24':true, 'seconds':true, 'accent':0xFF3D6FD8, 'size':1, 'font':0, 'opacity':58},
    {'name':'Mint Glass', 'id':'Mint Glass', 'analog':false, 'hour24':false, 'seconds':true, 'accent':0xFF00A896, 'size':1, 'font':1, 'opacity':60},
    {'name':'Violet Night', 'id':'Malam Ungu', 'analog':true, 'hour24':false, 'seconds':false, 'accent':0xFF8A5CF6, 'size':2, 'font':0, 'opacity':70},
    {'name':'Sunrise', 'id':'Matahari Terbit', 'analog':false, 'hour24':true, 'seconds':true, 'accent':0xFFFF9F1C, 'size':0, 'font':3, 'opacity':48},
    {'name':'Ocean Deep', 'id':'Samudra', 'analog':true, 'hour24':true, 'seconds':false, 'accent':0xFF0077B6, 'size':2, 'font':0, 'opacity':68},
    {'name':'Rose Gold', 'id':'Rose Gold', 'analog':false, 'hour24':false, 'seconds':false, 'accent':0xFFB56576, 'size':1, 'font':1, 'opacity':52},
    {'name':'Coral Pop', 'id':'Coral', 'analog':true, 'hour24':false, 'seconds':true, 'accent':0xFFE56B6F, 'size':0, 'font':2, 'opacity':60},
    {'name':'Mono Pro', 'id':'Mono Pro', 'analog':false, 'hour24':true, 'seconds':true, 'accent':0xFF222831, 'size':2, 'font':2, 'opacity':42},
    {'name':'Skyline', 'id':'Langit', 'analog':false, 'hour24':true, 'seconds':false, 'accent':0xFF0077B6, 'size':1, 'font':3, 'opacity':58},
    {'name':'Lavender', 'id':'Lavender', 'analog':true, 'hour24':true, 'seconds':true, 'accent':0xFF8A5CF6, 'size':1, 'font':1, 'opacity':64},
  ];
  static const _fonts = ['Roboto', 'Serif', 'Monospace', 'Condensed'];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>(); final id = s.language == 'id';
    final size = [0.84, 1.0, 1.14][s.clockSize];
    return DefaultTabController(length: 3, child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(id ? 'Editor Jam' : 'Clock Studio'),
        backgroundColor: Colors.transparent,
        bottom: TabBar(tabs: [Tab(text: id ? 'Tampilan' : 'Face'), Tab(text: id ? 'Gaya' : 'Style'), Tab(text: id ? 'Detail' : 'Details')]),
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 8), child: GlassCard(
          glassOpacity: s.clockGlassOpacity, tintColor: s.clockAccent,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: SizedBox(height: 146, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(id ? 'PREVIEW LANGSUNG' : 'LIVE PREVIEW', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor, letterSpacing: 1.7)),
            const SizedBox(height: 9),
            if (s.analogClock)
              AnalogClock(size: 96 * size, accent: s.clockAccent, smooth: s.animationsOn, dark: Theme.of(context).brightness == Brightness.dark)
            else
              _LiveDigitalTime(scale: size),
            const SizedBox(height: 6),
            Text(s.defaultCity, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          ])),
        )),
        Expanded(child: TabBarView(children: [
          ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            _SectionTitle(id ? 'Bentuk jam utama' : 'Clock face'),
            SegmentedButton<bool>(segments: [
              ButtonSegment(value: false, label: Text(id ? 'Digital' : 'Digital'), icon: const Icon(Icons.schedule)),
              ButtonSegment(value: true, label: Text(id ? 'Analog' : 'Analog'), icon: const Icon(Icons.access_time)),
            ], selected: {s.analogClock}, onSelectionChanged: (v) => s.analogClock = v.first),
            _SectionTitle(id ? 'Ukuran jam' : 'Clock size'),
            GlassCard(child: Column(children: [
              Row(children: [Expanded(child: Text(id ? 'Kecil' : 'Compact')), Text(id ? 'Normal' : 'Regular'), const SizedBox(width: 22), Text(id ? 'Besar' : 'Large')]),
              Slider(value: s.clockSize.toDouble(), min: 0, max: 2, divisions: 2, activeColor: s.clockAccent, onChanged: (v) => s.clockSize = v.round()),
            ])),
            _SectionTitle(id ? 'Font angka digital' : 'Digital typeface'),
            _ChoiceCard(title: id ? 'Gaya font' : 'Font style', value: '${s.clockFontIndex}', values: const ['0','1','2','3'], labels: id ? const ['Modern', 'Serif', 'Monospace', 'Ramping'] : const ['Modern', 'Serif', 'Monospace', 'Condensed'], onChanged: (v) => s.clockFontIndex = int.parse(v)),
            _SectionTitle(id ? 'Format waktu' : 'Time format'),
            GlassCard(child: Column(children: [
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Format 24 jam' : '24-hour format'), value: s.hour24, onChanged: (v) => s.hour24 = v),
              const Divider(height: 1),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Tampilkan detik' : 'Show seconds'), value: s.showSeconds, onChanged: (v) => s.showSeconds = v),
            ])),
          ]),
          ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            _SectionTitle(id ? 'Preset desain (12)' : 'Design presets (12)'),
            Wrap(spacing: 8, runSpacing: 8, children: presets.map((p) => ActionChip(
              avatar: Icon(Icons.palette_outlined, size: 18, color: Color(p['accent'] as int)),
              label: Text(id ? p['id'] as String : p['name'] as String),
              onPressed: () => s.applyClockPreset(p),
            )).toList()),
            if (s.customClockPresets.isNotEmpty) ...[
              _SectionTitle(id ? 'Preset tersimpan' : 'Saved presets'),
              Wrap(spacing: 8, runSpacing: 8, children: s.customClockPresets.map((p) => ActionChip(label: Text('${p['name']}'), onPressed: () => s.applyClockPreset(p))).toList()),
            ],
            _SectionTitle(id ? 'Warna aksen' : 'Accent color'),
            GlassCard(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: colors.map((c) {
                  return GestureDetector(
                    onTap: () => s.clockAccent = c,
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: s.animationsOn ? 240 : 0),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: s.clockAccent.value == c.value ? Theme.of(context).colorScheme.onSurface : Colors.white,
                          width: s.clockAccent.value == c.value ? 3 : 1,
                        ),
                        boxShadow: [BoxShadow(color: c.withOpacity(.25), blurRadius: 9)],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            _SectionTitle(id ? 'Transparansi kaca preview' : 'Glass preview transparency'),
            GlassCard(child: Column(children: [
              Row(children: [Expanded(child: Text(id ? 'Kaca' : 'Glass')), Text('${(s.clockGlassOpacity * 100).round()}%')]),
              Slider(value: s.clockGlassOpacity, min: .3, max: .85, activeColor: s.clockAccent, onChanged: (v) => s.clockGlassOpacity = v),
            ])),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => _savePreset(context, id), icon: const Icon(Icons.bookmark_add_outlined), label: Text(id ? 'Simpan gaya ini sebagai preset' : 'Save this look as a preset')),
          ]),
          ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
            _SectionTitle(id ? 'Informasi jam' : 'Clock information'),
            GlassCard(child: Column(children: [
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Animasi jarum detik halus' : 'Smooth second-hand animation'), subtitle: Text(id ? 'Gerakan lebih halus, sedikit lebih sering diperbarui' : 'Smoother motion with more frequent updates'), value: s.animationsOn, onChanged: (v) => s.animationsOn = v),
              const Divider(height: 1),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Sapaan dan tanggal di beranda' : 'Greeting and date on home'), value: s.homeSections.contains('greeting'), onChanged: (v) { final sections = List<String>.from(s.homeSections)..remove('greeting'); if (v) sections.insert(0, 'greeting'); s.homeSections = sections; }),
              const Divider(height: 1),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(id ? 'Daftar waktu dunia di beranda' : 'World clocks on home'), value: s.homeSections.contains('world'), onChanged: (v) { final sections = List<String>.from(s.homeSections)..remove('world'); if (v) sections.add('world'); s.homeSections = sections; }),
            ])),
            _SectionTitle(id ? 'Preset kustom' : 'Custom presets'),
            GlassCard(child: Text(id ? 'Simpan konfigurasi jam yang sedang dipreview sebagai preset. Preset tersimpan bisa dipakai lagi kapan saja di tab Gaya.' : 'Save the current clock configuration as a preset. Reuse it any time from the Style tab.')),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => _savePreset(context, id), icon: const Icon(Icons.bookmark_add_outlined), label: Text(id ? 'Simpan preset baru' : 'Save new preset')),
          ]),
        ])),
      ]),
    ));
  }

  Future<void> _savePreset(BuildContext context, bool id) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(id ? 'Nama preset' : 'Preset name'), content: TextField(controller: ctrl, autofocus: true),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(id ? 'Batal' : 'Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('OK'))],
    ));
    if (name != null && name.isNotEmpty && context.mounted) await context.read<SettingsProvider>().saveClockPreset(name);
    ctrl.dispose();
  }
}

class AppHomeCustomizerScreen extends StatelessWidget {
  const AppHomeCustomizerScreen({super.key});
  @override Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>(); final id = s.language == 'id';
    final options = {'greeting': id ? 'Sapaan dan tanggal' : 'Greeting and date', 'clock': id ? 'Jam utama' : 'Main clock', 'world': id ? 'Daftar waktu dunia' : 'World clocks'};
    return Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(title: Text(id ? 'Edit beranda aplikasi' : 'Edit app home'), backgroundColor: Colors.transparent), body: ListView(padding: const EdgeInsets.all(16), children: [
      GlassCard(child: Text(id ? 'Pilih bagian yang ingin ditampilkan. Urutan tampil dapat diatur dengan menyeret.' : 'Choose what to show. Drag items to change their order.')),
      const SizedBox(height: 12),
      ReorderableListView(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), onReorder: (oldIndex, newIndex) { final items = List<String>.from(s.homeSections); if (newIndex > oldIndex) newIndex--; final item = items.removeAt(oldIndex); items.insert(newIndex, item); s.homeSections = items; }, children: s.homeSections.map((key) => GlassCard(key: ValueKey(key), child: Row(children: [const Icon(Icons.drag_handle), const SizedBox(width: 12), Expanded(child: Text(options[key] ?? key)), Switch(value: true, onChanged: (v) { final list = List<String>.from(s.homeSections)..remove(key); s.homeSections = list; })]))).toList()),
      const SizedBox(height: 8),
      ...options.entries.where((e) => !s.homeSections.contains(e.key)).map((e) => GlassCard(child: SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(e.value), value: false, onChanged: (v) => s.homeSections = [...s.homeSections, e.key]))),
      if (!s.homeSections.contains('clock')) Padding(padding: const EdgeInsets.only(top: 12), child: Text(id ? 'Catatan: jam utama disembunyikan dari beranda aplikasi saja.' : 'Note: this only hides the main clock on the app home screen.', textAlign: TextAlign.center)),
    ]));
  }
}

class PhoneDisplayInfoScreen extends StatelessWidget {
  const PhoneDisplayInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final id = context.watch<SettingsProvider>().language == 'id';
    final accent = Theme.of(context).colorScheme.primary;
    Widget infoCard(IconData icon, String title, String body) => GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 42, color: accent),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        const SizedBox(height: 8),
        Text(body),
      ]),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(id ? 'Layar HP' : 'Phone screens'), backgroundColor: Colors.transparent),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        infoCard(Icons.widgets_outlined,
          id ? 'Widget layar utama Android' : 'Android home-screen widget',
          id ? 'Ikon aplikasi Android bersifat statis dan tidak dapat menggerakkan jarum jam. Gunakan widget jam Woulsy di layar utama: tekan lama area kosong layar utama > Widget > Woulsy.'
             : 'Android launcher icons are static and cannot animate clock hands. Add the Woulsy clock widget: long-press an empty area on your home screen > Widgets > Woulsy.'),
        const SizedBox(height: 12),
        infoCard(Icons.lock_outline,
          id ? 'Layar kunci sistem' : 'System lock screen',
          id ? 'Android tidak mengizinkan aplikasi biasa mengganti layar kunci ketika HP terkunci. Namun, saat alarm berbunyi, Woulsy dapat menampilkan layar alarm di atas lock screen jika akses layar penuh diizinkan. PIN/sandi tetap milik Android dan tidak dilewati. Widget jam tersedia di layar utama.'
             : 'Regular Android apps cannot replace the secure lock screen. Woulsy can show an alarm screen over the lock screen when an alarm rings if full-screen access is allowed; the system PIN/password remains in place. The live clock widget is available on the home screen.'),
      ]),
    );
  }
}

class _LiveDigitalTime extends StatefulWidget {
  final double scale;
  const _LiveDigitalTime({required this.scale});
  @override State<_LiveDigitalTime> createState() => _LiveDigitalTimeState();
}
class _LiveDigitalTimeState extends State<_LiveDigitalTime> {
  Timer? _timer;
  @override void initState() { super.initState(); _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); }); }
  @override void dispose() { _timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>(); final now = DateTime.now();
    var hour = now.hour; final suffix = hour >= 12 ? ' PM' : ' AM';
    if (!s.hour24) { hour %= 12; if (hour == 0) hour = 12; }
    final time = '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}${s.showSeconds ? ':${now.second.toString().padLeft(2, '0')}' : ''}${s.hour24 ? '' : suffix}';
    const fonts = ['Roboto', 'serif', 'monospace', 'sans-serif-condensed'];
    return Text(time, style: TextStyle(fontSize: 50 * widget.scale, fontWeight: FontWeight.w800, fontFamily: fonts[s.clockFontIndex], color: s.clockAccent, fontFeatures: const [FontFeature.tabularFigures()]));
  }
}
