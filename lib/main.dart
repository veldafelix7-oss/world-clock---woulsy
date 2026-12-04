import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'providers/data_provider.dart';
import 'providers/settings_provider.dart';
import 'services/alarm_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id');

  // Inisialisasi layanan alarm (dibungkus try agar aplikasi tetap jalan
  // walau penjadwalan notifikasi belum diizinkan).
  try {
    await AlarmService.initialize();
  } catch (_) {}

  final settings = SettingsProvider()..load();
  final data = DataProvider()..load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<DataProvider>.value(value: data),
      ],
      child: const WoulsyApp(),
    ),
  );
}
