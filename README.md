# C-Nema — UI demo (Prompt 3)

Aplikasi Flutter Android dengan tujuh layar lengkap: Login/Register, Beranda, Detail Film, Tulis Review, Riwayat, Watchlist, dan Akun. Tema Material 3, navigasi, dependency injection, dan state menggunakan GetX. Semua data dan interaksi berjalan lokal di memori.

## Menjalankan

Flutter stable 3.47.2 / Dart 3.13.2 digunakan dalam pengembangan. Siapkan Android SDK dan HP dengan USB Debugging yang diizinkan.

```powershell
flutter pub get
flutter devices
flutter run -d <device-id>
```

Pilih **Jelajahi demo tanpa akun** untuk langsung masuk. Form **Masuk/Daftar** memeriksa format email, panjang kata sandi, dan kecocokan konfirmasi; form tidak membuat atau mengautentikasi akun. Gunakan data contoh, bukan kredensial asli.

## Perilaku demo

- Katalog berisi tujuh film dengan metadata lengkap dan poster gradasi seperti referensi. Semua sinopsis, rating TMDB, dan peringkat popularitas merupakan fixture lokal.
- Trending menampilkan tiga film awal; Populer dan Rating Tinggi mengurutkan katalog demo berdasarkan fixture masing-masing. Pencarian menyaring seluruh katalog.
- Detail dan formulir selalu menerima film yang dipilih melalui argument route GetX. Film yang sudah direview membuka data review lama untuk diedit.
- Rating 1–5 wajib dipilih, tanggal tonton tidak boleh di masa depan, dan ulasan opsional dibatasi 500 karakter. Pemilih tanggal menggunakan lokalisasi Indonesia.
- Simpan/edit/hapus review dan tambah/hapus watchlist hanya mengubah memori sesi. Penghapusan dan logout memakai dialog konfirmasi. Pesan UI menjelaskan bahwa perubahan tidak permanen.
- Satu review per film; menyimpan review menghapus film itu dari watchlist sesi demo.
- Riwayat mendukung filter rating dan genre serta pengurutan tanggal terbaru, terlama, dan rating tertinggi. Ringkasan ulasan ditampilkan satu baris dengan elipsis.
- Akun menghitung total, rata-rata, dan genre favorit dari sumber review yang sama. Beranda menghitung aktivitas berdasarkan tanggal tonton pada bulan berjalan.
- Genre favorit dihitung dari review berating minimal empat. Jika seri, tanggal tonton terbaru menjadi penentu, lalu nama genre alfabetis.
- Data awal berisi tiga review (rating 5, 4, 4; rata-rata 4,3) dan empat watchlist. Review pertama bertanggal 1 bulan berjalan; dua lainnya berasal dari bulan sebelumnya.
- Logout atau proses aplikasi baru mengembalikan data awal. Email demo hanya tersimpan di memori; kata sandi tidak disimpan.
- Tidak ada integrasi TMDB/Supabase, database, autentikasi nyata, atau CRUD permanen.

## Struktur dan perubahan Prompt 3

- `lib/app/app.dart`, `theme/app_theme.dart`: tema bersama dan lokalisasi Indonesia.
- `lib/app/views/`: tujuh layar lengkap beserta shell navigasi bawah. Tab Riwayat/Watchlist/Akun dipertahankan melalui IndexedStack.
- `lib/app/widgets/common.dart`: header, layout responsif, panel, input berlabel emas, dan tombol utama.
- `lib/app/widgets/demo_ui.dart`: poster placeholder, identitas film, bintang, ringkasan, filter, tombol kecil, dialog konfirmasi, dan pemberitahuan demo.
- `lib/app/controllers/demo_session_controller.dart`: sumber data sesi demo dan ringkasan bersama.
- `lib/app/controllers/history_controller.dart`: state filter dan urutan riwayat.
- `lib/app/controllers/review_form_controller.dart`: draft, validasi, pemilihan tanggal, dan pengiriman ke sesi demo.
- `lib/app/controllers/login_controller.dart`, `home_controller.dart`, `shell_controller.dart`: state login demo, kategori/pencarian, navigasi, dan reset logout.
- `lib/app/bindings/`, `lib/app/routes/`: injeksi controller dan binding form review.
- `lib/app/models/movie.dart`, `demo_review.dart`: metadata film dan review demo.
- `lib/app/services/demo_catalog.dart`, `display_format.dart`: fixture dan format tanggal/angka Indonesia.
- `lib/app/repositories/`: kontrak repository dan implementasi katalog lokal tetap terpisah dari UI.
- `pubspec.yaml`, `pubspec.lock`: penambahan `flutter_localizations` dari SDK.
- `test/widget_test.dart`: validasi, navigasi, interaksi, dialog, state bersama, data kosong, dan responsivitas semua layar.
- `test/demo_session_test.dart`: konsistensi ringkasan, penggantian review, reset, filter, dan genre seri.
- `test/ui_preview_test.dart`: pengambilan delapan PNG untuk pemeriksaan visual dengan font Roboto dan ikon dari SDK.

## Pengujian dan pratinjau visual

```powershell
flutter analyze
flutter test
flutter test --dart-define=CAPTURE_UI=true
```

Suite normal berisi 16 pengujian aktif dan satu pengambilan pratinjau yang dilewati. Dengan `CAPTURE_UI=true`, seluruh 17 pengujian dijalankan dan menghasilkan delapan PNG pada `build/ui_preview/` (tujuh layar serta mode registrasi). Pratinjau memakai ukuran logis 360×760, font Roboto, dan ikon Material dari cache SDK; tidak menambahkan font atau gambar dari internet.

Pengujian layout mencakup 320×568, 412×915, teks 200%, keyboard, serta semua halaman. Navigasi kembali diuji melalui tombol Material di layar dengan lokalisasi Indonesia.

## Perbandingan dengan referensi

Kedua PNG dalam `Rujukan/` menjadi acuan utama: latar ungu gelap, panel ungu, aksen emas, teks putih/lavender, poster gradasi, tombol membulat, header, dan bottom navigation teks dengan pill ungu.

Perbedaan yang disengaja:

- Angka pada referensi tidak seluruhnya konsisten. UI memakai hitungan nyata dari fixture sesi: tiga review dan empat watchlist; ringkasan bulanan mengikuti tanggal tonton.
- Penanda mode demo, konfirmasi penghapusan/logout, tombol akses tanpa akun, dan penghitung karakter ditambahkan agar perilaku sementara jelas.
- Riwayat memiliki filter genre/urutan tambahan dan ringkasan ulasan sesuai kebutuhan Prompt 3, sehingga baris sedikit lebih tinggi.
- Registrasi menambahkan konfirmasi kata sandi. Pemilih tanggal, fokus, validasi, dan tombol kembali menggunakan kontrol Material.
- Tipografi Roboto, ukuran layar, status bar sistem, pembungkusan teks, dan area aman perangkat dapat membuat hasil berbeda beberapa piksel dari mockup. Bingkai HP, jam statis, dan menu tiga titik dekoratif pada referensi tidak digambar sebagai UI palsu.

Folder `Rujukan/` tidak diubah; checksum SHA-256 keempat file diverifikasi sebelum dan sesudah pekerjaan. Tidak ada perubahan konfigurasi Git atau push.

APK debug tersedia setelah build di `build/app/outputs/flutter-apk/app-debug.apk`. Pemeriksaan visual dilakukan pada PNG hasil render aplikasi; pengujian perangkat dilakukan dengan build, instalasi, dan peluncuran pada Samsung SM-A207F ketika terhubung, bukan inspeksi manual seluruh layar HP.

Hasil akhir Prompt 3 (13 November 2026): `flutter analyze` tanpa temuan; `flutter test --dart-define=CAPTURE_UI=true` meluluskan seluruh 17 pengujian; delapan PNG diperiksa secara visual; `flutter run -d R9CMB0948BJ --debug --no-resident` berhasil membangun, memasang, dan meluncurkan versi final pada Samsung SM-A207F (Android 11). Seluruh empat file Rujukan mempertahankan checksum awal. Pekerjaan berhenti pada UI demo Prompt 3.
