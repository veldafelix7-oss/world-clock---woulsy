# Woulsy 🕰️

Aplikasi jam dunia + alarm + stopwatch dengan desain **glass putih–abu-abu**.

- 4 tab: **Jam · Alarm · Stopwatch · Pengaturan**
- Jam utama digital / analog (jarum bergerak), bisa diatur
- Bahasa Indonesia + English
- Animasi smooth (bisa dimatikan), kartu bisa digeser untuk hapus
- Logo: jam analog (adaptive icon)
- Alarm full-screen walau aplikasi ditutup

## Struktur
```
lib/
├── main.dart                  # entry point
├── app.dart                   # tema glass + bottom nav 4 tab
├── l10n/app_localizations.dart# teks ID & EN
├── models/                    # CityTime, AlarmItem
├── providers/                 # SettingsProvider, DataProvider (SharedPreferences)
├── services/alarm_service.dart# jadwal alarm via notifikasi full-screen
├── screens/                   # home, alarm, stopwatch, settings
└── widgets/                   # GlassCard, GlassBottomNav, AnalogClock
android/                       # manifest + izin (notifikasi, exact alarm, full-screen)
DESIGN.md                      # desain lengkap (UI + fitur + sistem)
```

## Cara menjalankan (butuh Flutter SDK di komputer/Codespaces)
```bash
flutter pub get
flutter run          # debug di HP via USB / emulator
flutter build apk --release   # untuk file APK
```

> Catatan: folder `android/` sudah berisi source & manifest. Jika gradle wrapper
> belum ada, jalankan sekali `flutter create --project-name woulsy .` atau buka
> proyek di Android Studio agar wrapper dibuat otomatis.
