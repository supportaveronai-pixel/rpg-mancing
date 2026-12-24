# 🎣 RPG Mancing

Game RPG bertema memancing untuk Android & Web, dibangun dengan Flutter.

## Fitur (v0.1)

- **Main sebagai Guest** — tanpa daftar/login; Guest ID acak (`G-xxxxxx`) dan progres tersimpan otomatis di perangkat.
- **Ganti nama** — 1× gratis; berikutnya lewat **Request Nama** (diajukan ke admin; ada tombol demo persetujuan admin di Profil).
- **5 lokasi memancing** terbuka bertahap sesuai level: Kolam Desa (Lv1), Sungai Jernih (Lv3), Danau Tenang (Lv6), Pantai Karang (Lv10), Laut Dalam (Lv15).
- **30 spesies ikan** dengan rarity Common → Rare → Epic → Legendary → Mythic; berat acak (kg), harga jual & XP berbeda; ada syarat level minimum.
- **Minigame memancing** — lempar kail → tunggu gigitan → tekan TARIK → tarik ikan dengan menekan di zona hijau (3 nyawa/ikan bisa lolos).
- **Pancingan (rod)** 5 tingkat dengan stat Kekuatan/Kecepatan/Keberuntungan yang memengaruhi waktu tunggu, ukuran zona, dan peluang rarity.
- **Umpan** 5 jenis (Cacing, Roti, Udang Segar, Umpan Kilau, Umpan Naga) — habis terpakai tiap lemparan; menaikkan peluang ikan langka. Bisa juga memancing tanpa umpan.
- **Level & XP Pemancing** — naik level memberi bonus koin; membuka lokasi, ikan, dan pancingan baru.
- **Toko** — beli & pasang pancingan, beli umpan (1× atau 5×).
- **Buku Ikan (Dex)** — koleksi semua spesies: jumlah tangkapan & berat terbesar; yang belum tertangkap ditampilkan `???`.
- **Profil** — statistik Level, Total Tangkapan, Tangkapan Terbesar, Guest ID, ganti nama/request nama.

## Menjalankan

```bash
flutter pub get
flutter run                 # debug (Android disambungkan / browser)
flutter test                # unit test logika game
flutter build apk --release # APK Android
flutter build web --release # Web
```

## Struktur

```
lib/
  main.dart                 # tema & MaterialApp
  models.dart               # Rarity, FishSpecies, Location, Rod, Bait, DexEntry, RenameRequest
  data.dart                 # katalog ikan (30), lokasi (5), pancingan (5), umpan (5)
  state.dart                # GameState (ChangeNotifier) + simpan/muat shared_preferences
  screens/home_screen.dart  # tab Mancing (pilih lokasi)
  screens/fishing_screen.dart # minigame lempar → tarik → hasil
  screens/dex_screen.dart   # Buku Ikan
  screens/shop_screen.dart  # Toko pancingan & umpan
  screens/profile_screen.dart # Profil, ganti nama gratis & request nama
  widgets/player_header.dart  # kartu header pemain (nama, level, XP, koin)
```

## Rencana berikutnya

- [ ] Akun cloud (guest bisa di-upgrade jadi akun) + sinkronisasi progres
- [ ] Request nama via bot Telegram admin (notifikasi & persetujuan nyata)
- [ ] Quest harian & achievement
- [ ] Boss ikan per lokasi + event musiman
- [ ] Cuaca & waktu (ikan aktif pada jam tertentu)
- [ ] Sound effect & musik latar
- [ ] Leaderboard tangkapan terbesar
