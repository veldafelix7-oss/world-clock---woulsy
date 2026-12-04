# Woulsy — Desain Aplikasi Jam (World Clock)

> Versi desain: v3 — **FINAL / SELESAI** ✅
> Detail lengkap per-layar, animasi, ikon aplikasi, dan batasan sistem sudah dimasukkan.

---

## 1. Konsep & Identitas
- **Nama:** Woulsy — aplikasi jam dunia + alarm + stopwatch.
- **Gaya:** *Glassmorphism* putih–abu-abu: kartu kaca buram (frosted glass, blur) di atas latar gradasi light gray, teks grafit gelap, satu aksen warna (biru lembut).
- **Bahasa:** Indonesia + English (dipilih di Pengaturan).
- **Tema gelap:** menyusul di versi berikutnya (v1 = light saja).

## 2. Navigasi — 4 Tab (Bottom Bar kaca)
| # | Tab | Ikon |
|---|-----|------|
| 1 | Jam (Beranda) | Jam dunia |
| 2 | Alarm | Bel |
| 3 | Stopwatch | Stopwatch |
| 4 | Pengaturan | Roda gigi |

Bottom bar zelf bergaya kaca (blur + sedikit transparan), tab aktif = gelembung kaca + teks aksen.

## 3. Detail Tiap Layar

### 3.1 BERANDA / JAM (layar utama)
Dari atas ke bawah:
1. **Header kecil:** sapaan ("Selamat pagi" + tanggal lengkap) + ikon search kota.
2. **Kartu kaca besar — JAM UTAMA:**
   - Bentuk bisa diatur di Pengaturan: **Digital besar** (HH:MM:SS + AM/PM) atau **Analog** (jarum jam–menit–detik berjalan real-time).
   - Di bawahnya: nama kota default + zona waktu + tanggal.
3. **Quick actions (deretan chip kaca):** shortcut cepat — "+ Alarm", "+ Kota", "Stopwatch".
4. **Daftar "Waktu Dunia" (kartu kaca per kota):** nama kota, negara, jam lokal (update tiap detik), selisih vs waktu lokal ("+6 jam lebih cepat" / "kemarin" / "besok" bila beda hari).
5. **BAGIAN BAWAH beranda:**
   - Tombol **FAB kaca melayang "+ Tambah Kota"** (pojok kanan bawah, animasi saat disentuh).
   - Kartu bisa **digeser (swipe) ke kiri/kanan untuk hapus** dengan animasi smooth, atau **ditahan (long-press) untuk pindah urutan** (drag & drop).
   - State kosong: ilustrasi jam kaca + teks "Belum ada kota, tambah sekarang" + tombol tambah.
6. **Widget opsional:** widget home screen (jam digital / analog live) — diputuskan saat tahap widget.

### 3.2 ALARM
1. Daftar kartu kaca per alarm: jam besar, label, chips hari aktif (Sen Sel Rab...), toggle aktif/nonaktif (animasi switch).
2. **+ Tambah Alarm:** time picker bergaya kaca, label teks, pilihan hari ulang, suara alarm, durasi snooze (5/10/15 mnt), getar on/off.
3. Geser kartu alarm untuk hapus (animasi smooth), klik untuk edit.
4. **Layar alarm menyala (full screen):** jam besar berdenyut (pulse), nama label, tombol besar **Snooze** (kiri) dan **Hentikan** (kanan), getar + suara.

### 3.3 STOPWATCH
1. Kartu kaca tengah: angka stopwatch besar (update tiap 10 ms, format HH:MM:SS.dd).
2. Tombol: **Mulai / Jeda** (utama, besar), **Lap**, **Reset**.
3. Daftar lap di bawah: nomor lap, waktu lap, waktu total — animasi muncul saat lap baru.

### 3.4 PENGATURAN (isi lengkap)
Grup kartu kaca:
- **Tampilan:**
  - Bentuk jam utama: Digital / Analog
  - Format waktu: 12 jam / 24 jam
  - Tampilkan detik: on/off
  - Ukuran teks: Kecil / Normal / Besar
- **Bahasa:** Indonesia / English
- **Alarm & Suara:**
  - Nada alarm default (beberapa pilihan)
  - Nada notifikasi stopwatch
  - Volume suara, Getar on/off
  - Snooze default: 5/10/15 menit
- **Umum:**
  - Kota default beranda
  - Animasi aplikasi: **ON/OFF** (kalau off, semua animasi jadi instan — untuk hemat baterai/aksesibilitas)
  - Tentang: Woulsy v1.0 + nama repo

## 4. Katalog Animasi (semua smooth, bisa dimatikan di Pengaturan)
| Interaksi | Animasi |
|-----------|---------|
| Pindah tab | fade + slide vertikal 250 ms, indikator gelembung bergerak smooth |
| Klik/tap tombol apa pun | ripple + scale-down 0.96 lalu kembali (spring) |
| Geser kartu hapus | kartu meluncur keluar + ikon tempat sampah muncul, bisa dibatalkan |
| Tambah kartu baru | pop-in (scale 0.8→1 + fade) |
| Pindah urutan (drag) | kartu terangkat (shadow + scale 1.03) mengikuti jari |
| Ganti angka jam digital | flip/fade singkat tiap detik |
| Jarum analog | bergerak halus real-time (terutama jarum detik) |
| Alarm menyala | latar belakang pulse lembut berulang |
| Toggle on/off | knob meluncur dengan spring |
| Buka/tutup layar alarm | slide-up dari bawah + fade |

## 5. Logo / Ikon Aplikasi
- **Ikon launcher: jam ANALOG (jarum), bukan digital** — sesuai permintaan.
- Format **Adaptive Icon** Android (foreground + background), bentuk bisa bulat/squircle sesuai launcher HP.
- Desain: latar kaca putih-abu-abu, cincin jam tipis, jarum jam & menit (posisi klasik 10:10), aksen biru pada jarum detik.
- ⚠️ **Catatan penting (batasan sistem):** ikon launcher di Android adalah gambar statis — jarumnya **tidak bisa bergerak hidup** di ikon itu sendiri. Cara agar pengguna lihat jam analog yang benar-benar berjalan di layar HP: **widget home screen Woulsy** (akan dibuat di tahap widget) yang menampilkan jam analog live.

## 6. Jam di Lock Screen (layar saat HP mati → dinyalakan)
- **Jujur:** jam besar di lock screen adalah milik **sistem Android/HP-nya**, aplikasi biasa **tidak bisa menggantinya** — butuh akses khusus (Accessibility Service / aplikasi lock screen) yang dibatasi keras oleh Google Play.
- **Solusi Woulsy:**
  1. **Widget home screen** dengan jam analog/digital live (pengganti jam bawaan di layar utama HP).
  2. Beberapa HP Android terbaru (Android 15+) mengizinkan widget kecil di lock screen — akan dicoba di tahap widget bila didukung.

## 7. Teknologi
- **Flutter** (1 codebase, target utama Android).
- Paket: `flutter_localizations` (ID+EN), `provider`/`riverpod`, `shared_preferences`, `sqflite`, `flutter_local_notifications` (alarm full-screen), `timezone` (world clock), `flutter_local_notifications` + `android_alarm_manager_plus` untuk alarm presisi.
- Struktur: `lib/screens` (jam, alarm, stopwatch, pengaturan), `lib/widgets` (kartu kaca, bottom bar, tombol), `lib/models`, `lib/services`, `lib/providers`, `assets/` (ikon, suara).

## 8. SISTEM (arsitektur di balik layar)
- **Bahasa & framework:** Flutter (Dart), satu codebase, target utama Android.
- **Struktur kode:**
  - `lib/main.dart` — titik masuk aplikasi
  - `lib/screens/` — 4 layar: jam (beranda), alarm, stopwatch, pengaturan
  - `lib/widgets/` — komponen kaca yang dipakai ulang (kartu kaca, bottom bar, tombol, toggle)
  - `lib/models/` — struktur data: Kota, Alarm, Lap
  - `lib/services/` — jam dunia (paket `timezone`), alarm (paket `android_alarm_manager_plus` + `flutter_local_notifications`), suara/getar
  - `lib/providers/` — state management (Provider/Riverpod)
  - `assets/` — ikon aplikasi, suara alarm
- **Penyimpanan data lokal (offline, di HP):**
  - `shared_preferences` — pengaturan pengguna (bahasa, tema jam, animasi, dsb.)
  - `sqflite` — daftar kota, alarm, dan lap stopwatch
- **Alarm & notifikasi:**
  - Alarm presisi walau aplikasi ditutup: `android_alarm_manager_plus` + notifikasi full-screen (`flutter_local_notifications`)
  - Layar alarm menyala otomatis saat waktunya tiba
- **Izin (permission) yang diminta aplikasi ke Android:**
  1. **Notifikasi** — untuk menampilkan alarm & notifikasi
  2. **Alarm tepat waktu (Schedule exact alarm)** — agar alarm tidak telat walau HP doze
  3. **Jalan di latar belakang** — agar stopwatch & jam dunia tetap jalan saat aplikasi ditutup
  4. (Opsional nanti) **Widget** — tidak butuh izin khusus
- **Bahasa:** `flutter_localizations`, file teks di `lib/l10n/` untuk Indonesia & English.
- **Ikon aplikasi:** adaptive icon jam analog, file di `android/app/src/main/res/mipmap-*`.
- **Widget home screen:** jam digital/analog live (dibuat setelah 4 layar utama jalan).

## 9. Keputusan terkunci
1. ✅ 4 tab: Jam · Alarm · Stopwatch · Pengaturan
2. ✅ Jam utama digital/analog bisa diatur di Pengaturan
3. ✅ Light theme dulu, dark menyusul
4. ✅ Bahasa Indonesia + English
5. ✅ Semua interaksi (klik & geser) pakai animasi smooth, bisa dimatikan
6. ✅ Logo = jam analog (jarum), adaptive icon
7. ✅ Lock screen sistem tidak bisa diganti app — solusi = widget live clock

---
**STATUS DESAIN: SELESAI.** Siap masuk tahap implementasi kode Flutter.
