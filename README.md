# C-Nema - English UI and Release Preparation (Prompt 8)

## Prompt 8 - UI cleanup, English and release status

Seluruh label aplikasi, navigasi, formulir, dialog, validasi, empty/loading/error state, pesan Auth dan notifikasi diubah ke English. Locale aplikasi dan kontrol Material memakai en-US. Tanggal memakai nama hari/bulan English, angka rating memakai titik desimal, serta hitungan movie/star memakai singular/plural. Judul film dan teks review pengguna tidak diterjemahkan. Metadata baru TMDB diminta langsung dengan language=en-US; judul asli dan label fallback English dipakai ketika metadata kosong. Snapshot lama di database tetap dipertahankan.

UI diringkas: tagline/paragraf login, keterangan penyimpanan sementara yang sudah salah, petunjuk config/development di Home, catatan metadata berulang di Detail, dan paragraf aturan form yang sudah ditangani validasi dihapus. Notice bersama hanya menampilkan feedback/loading/error yang aktif. Atribusi TMDB di Account dan informasi persistensi pada dialog logout dipertahankan. Header form membedakan Write Review dan Edit Review. Tidak ada tombol/fungsi fungsional yang dihapus; warna, kartu, font, radius dan navigasi tetap mengikuti referensi.

Versi Android 1.0.0+2, nama C-Nema, applicationId/namespace com.example.c_nema tidak diganti. Konfigurasi signing release lokal disiapkan di android/app/build.gradle.kts: key pertama dibuat saat build release dengan random password, key berikutnya dipakai kembali, kondisi backup parsial gagal dengan jelas, dan release tidak memakai debug signing. Key dan properties privat diabaikan Git. Pembuatan key pertama dan verifikasi tanda tangan release belum diuji karena build release belum melewati akses SDK.

STATUS APK RELEASE: BELUM BERHASIL DIBANGUN. Percobaan build terhalang akses file C:/src/flutter/bin/cache/lockfile di lingkungan agen. Tidak ada dist/C-Nema-release.apk dan ukuran release belum tersedia. APK debug tidak diganti nama menjadi release. Helper tools/build_release.cmd dan [petunjuk release](docs/RELEASE.md) sudah disiapkan untuk menjalankan build dari terminal normal yang memiliki akses SDK, lalu menyalin hasil hanya jika build berhasil. dist/BUILD_STATUS.txt mencatat hambatan tersebut. Tidak ada uninstall atau clear-data di HP; pembaruan debug English memakai signing debug yang sama. APK release dengan key baru tidak boleh dipaksakan menimpa instalasi debug dengan menghapus data.

Hasil pengujian akhir: flutter analyze tanpa temuan; suite lengkap dengan CAPTURE_UI=true meluluskan 93 tes dan melewati 2 probe opt-in. Ini mencakup 92 tes aplikasi ditambah 1 capture delapan layar. Smoke test TMDB asli dijalankan terpisah dan lulus. Layout 320x568/412x915, keyboard, judul panjang, poster kosong/gagal dan teks 200% lulus. Build/debug English terakhir berhasil diupdate dan diluncurkan pada Samsung SM-A207F. Keempat hash SHA-256 Rujukan tidak berubah; config dan signing dikecualikan Git, config privat tidak terlacak, dan pemindaian source/test/tools/docs/SQL tidak menemukan nilai kredensial aktual. APK release, ukuran file, key release pertama dan runtime release tetap belum terverifikasi karena hambatan SDK.

Pengujian yang ditambahkan: test/english_ui_test.dart (locale/Material controls, label navigasi, filter, format, judul panjang, poster kosong, review pengguna yang tetap utuh, dan teks besar). Tes sebelumnya yang memakai teks Indonesia disesuaikan; tes TMDB kini memeriksa en-US untuk kelima endpoint dan fallback metadata yang kosong. Delapan capture UI dibandingkan dengan kedua PNG Rujukan: tema ungu gelap/emas, panel ungu, putih/lavender, poster dan bottom navigation dipertahankan, dengan teks English dan pengurangan paragraf.

Tidak ada perubahan schema/migration/trigger/grants/RLS, kredensial, logika CRUD/statistik, Git branch/reset/rebase/push atau folder Rujukan. Tes SQL/RLS otomatis dan audit database sebelum distribusi final tetap BELUM TERVERIFIKASI; tidak diminta SQL Editor manual ulang untuk tahap ini. Tes mock tidak diklaim sebagai pengujian ulang policy/trigger di server. Pengujian CRUD nyata English dan runtime release juga belum dikonfirmasi.

Perubahan utama Prompt 8: views/controllers/repositories/services/model fallback terkait teks English; app.dart (locale); display_format.dart; tmdb_service.dart; demo_catalog.dart (metadata preview English); widgets/demo_ui.dart; test/* yang mengandung ekspektasi teks; test/english_ui_test.dart; android/app/build.gradle.kts; pubspec.yaml; .gitignore; tools/build_release.cmd; docs/RELEASE.md; README.md. File config lokal tidak diubah.

Bagian Prompt 7 dan sebelumnya di bawah adalah catatan historis.


## Kebijakan verifikasi database

- Ulangi verifikasi database hanya saat schema, migration, trigger, grants atau RLS yang relevan berubah. Jika tidak berubah, gunakan bukti verifikasi sebelumnya; jangan meminta SQL Editor ulang pada setiap tahap.
- Prioritaskan tes kode aplikasi yang berubah. Tes HTTP mock tidak membuktikan RLS server.
- Jalankan tes database dengan Supabase CLI di lingkungan lokal/test yang terisolasi. Jangan menjalankan pengujian destruktif di produksi dan jangan memakai service_role untuk mensimulasikan pengguna.
- Sebelum rilis final, wajib lakukan pemeriksaan menyeluruh kembali.
- Pengujian yang belum dieksekusi atau gagal harus dilaporkan belum terverifikasi, bukan lulus.

## Prompt 7 - Watchlist dan statistik

Pengujian HP Prompt 6 telah dikonfirmasi pengguna: CRUD review, persistensi setelah buka ulang/login, dua akun dan kegagalan jaringan berhasil. Prompt 7 menggunakan bukti schema/grants/RLS/trigger sebelumnya karena tidak mengubah SQL database. Tidak ada migration baru atau pengujian SQL produksi pada tahap ini; tidak ada klaim bahwa suite SQL dijalankan ulang. Catatan pgTAP lama berasal dari laporan pengguna; baris finish 1..51 saja tidak menggantikan hasil semua assertion. Audit menyeluruh tetap dijadwalkan sebelum rilis final.

Watchlist akun kini dimuat/disimpan/dihapus melalui REST SDK dengan JWT sesi aktif. Query read/delete memakai filter user_id dan delete juga memakai row ID. Insert menyimpan snapshot TMDB (judul, poster_path, genre, tahun), tidak memakai upsert. Unique constraint yang sudah ada menjadi otoritas untuk duplikat antardevice. Tombol berulang dikunci selama mutasi; cache hanya berubah dan pesan sukses hanya muncul setelah respons berhasil. Penghapusan dari Detail maupun Watchlist meminta konfirmasi; dialog lama diabaikan bila akun berganti.

Cache pengguna dan respons tertunda diisolasi per generasi akun. Saat restore/login, seluruh halaman review dan watchlist dimuat (200 row/request), sehingga statistik tidak terbatas halaman pertama. Logout membersihkan cache tanpa menghapus data server. Demo tanpa konfigurasi tetap terpisah di memori.

Setelah create/update review berhasil, Flutter hanya membaca ulang watchlist untuk menampilkan hasil trigger transaksi database. Tidak ada DELETE watchlist tambahan dari alur review. Jika review sukses tetapi pembacaan ulang watchlist gagal, review tetap dinyatakan tersimpan dan error sinkronisasi Watchlist ditampilkan bersama retry. Read lama tidak boleh memunculkan kembali film yang sudah dihapus trigger.

Statistik:
- Total film direview = jumlah semua review pengguna.
- Rata-rata rating pribadi = jumlah rating / jumlah review, skala 1-5; UI menampilkan tanda kosong bila belum ada review.
- Genre favorit = frekuensi genre snapshot review dengan rating >=4; seri memakai tanggal tonton terbaru lalu nama genre alfabetis. Genre kosong/duplikat dalam satu film diabaikan. Metadata TMDB yang berubah tidak mengubah genre snapshot review tersimpan.
- Review bulan berjalan mengikuti watched_date dan tahun/bulan hari ini, sesuai aturan sebelumnya.
- Total watchlist memakai seluruh daftar milik pengguna. Home/History/Watchlist/Account/Detail memakai cache reaktif yang sama.

Perubahan file Prompt 7:
- lib/app/repositories/personal_data_repository.dart: REST watchlist, pagination, respons/error aman.
- lib/app/controllers/demo_session_controller.dart: state watchlist remote, isolasi akun, mutasi, sinkronisasi trigger dan statistik snapshot.
- lib/app/controllers/auth_controller.dart: hook memuat kedua kumpulan data ketika identitas akun berubah; alur Auth tidak diubah.
- lib/app/views/watchlist_view.dart, movie_detail_view.dart, account_view.dart: aksi, konfirmasi, status, statistik dan penjelasan penyimpanan.
- lib/app/widgets/demo_ui.dart: status watchlist/retry, dialog scrollable untuk teks besar.
- test/watchlist_test_support.dart, watchlist_test.dart, watchlist_widget_test.dart: backend fake, mock REST, statistik dan alur UI.
- test/review_crud_test.dart, widget_test.dart: fixture repository dan konfirmasi hapus yang kini diwajibkan.
- tools/test_database.ps1: runner Supabase CLI lokal dengan fingerprint SQL; README.md: kebijakan dan hasil tahap ini.

Runner database membuat workspace baru di build/database-tests, menyalin hanya migration/tes SQL, menginisialisasi proyek lokal tanpa link/credential produksi, menjalankan start, db reset --local, lalu test db --local. Output start ditahan agar kredensial lokal tidak tercetak. Stack test dihentikan di finally. Fingerprint sukses hanya ditulis setelah pgTAP berhasil; SQL yang tidak berubah bisa memakai hasil sukses lokal terakhir. Opsi -Force dipakai untuk audit rilis final. Cara ini mengikuti [pengujian database Supabase CLI](https://supabase.com/docs/guides/local-development/cli/testing-and-linting).

Status runner: sintaks PowerShell sudah diperiksa (0 parse error), tetapi eksekusi end-to-end BELUM TERVERIFIKASI. CLI Supabase dan Docker tidak ditemukan di PATH, dan kebijakan eksekusi PowerShell saat ini menolak menjalankan skrip. Kebijakan sistem tidak diubah. Tidak ada koneksi produksi atau keberhasilan SQL baru yang diklaim. Runner ini baru dijalankan ketika SQL berubah atau audit rilis, bukan pada setiap tahap kode aplikasi.

Hasil pengujian Prompt 7: flutter analyze tanpa temuan; flutter test meluluskan 88 tes (3 opt-in dilewati), termasuk 16 tes unit/REST Watchlist/statistik dan 2 tes UI remote baru. Pengujian UI mencakup teks 100%/200% pada 320x568, plus suite lama 412x915; dialog konfirmasi kini scrollable dan suite tidak melaporkan overflow. Build dengan konfigurasi TMDB dan Supabase lokal berhasil dibangun, dipasang dan dijalankan di Samsung SM-A207F. Integrasi TMDB dan Auth tetap tercakup tes regresi. Hash keempat file Rujukan tetap sama dan pemindaian tidak menemukan kredensial konfigurasi lokal di source/test/SQL/tools/dokumentasi.

Pengujian Watchlist nyata pada HP (tambah/hapus, restart/logout-login, dua akun, jaringan mati, serta trigger server setelah review) belum dikonfirmasi pada tahap ini; tes backend fake bukan bukti eksekusi trigger SQL produksi. Tidak perlu menjalankan SQL Editor ulang untuk perubahan kode Prompt 7 ini. Pemeriksaan SQL menyeluruh sebelum rilis final tetap diperlukan dengan lingkungan pengujian aman.

Batasan tetap: tidak ada fitur sosial/rating komunitas, perubahan TMDB/Auth provider, perubahan Rujukan, Git push/reset/rebase, atau Prompt 8. Bagian Prompt 6 dan sebelumnya di bawah merupakan riwayat implementasi.


## Prompt 6 - CRUD Review Supabase (14 November 2026)

Registrasi, login, restore sesi, email Account, logout, dan login ulang Prompt 5 sudah dikonfirmasi berhasil oleh pemilik akun pada Samsung SM-A207F.

Review pengguna Supabase kini dimuat dari REST API SDK dengan JWT sesi aktif. Create memakai insert (bukan upsert), update hanya mengubah rating/tanggal/ulasan, delete meminta konfirmasi dan memeriksa jumlah row yang benar-benar terhapus. Semua query read/update/delete memiliki filter user_id, selain RLS server. Metadata TMDB disimpan sebagai snapshot. Ulasan kosong diperbolehkan; rating 1-5, batas 500 Unicode code points, dan tanggal tidak di masa depan diperiksa sebelum request serta oleh constraint database.

Cache view yang digunakan Home/History/Account dikosongkan saat logout atau identitas berganti. Hasil request lama diabaikan setelah pergantian akun; read lama tidak boleh menimpa hasil mutasi. Form dan dialog hapus juga diikat pada generasi akun saat dibuka. Tidak ada pembaruan optimistis atau pesan sukses sebelum respons server. Timeout dapat berarti hasil server belum diketahui: pengguna diminta memuat ulang History sebelum mencoba ulang. Unique constraint tetap menjadi otoritas pencegah duplikat.

History membaca seluruh halaman (200 row/request), mendukung muat ulang, loading/error/retry/empty, serta filter lama. Urutan Terbaru memakai created_at, bukan tanggal tonton. Statistik berasal dari cache review remote yang sama dan berubah setelah CRUD berhasil. Snapshot tersimpan memulihkan informasi film/poster di History tanpa bergantung pada katalog TMDB saat itu.

Watchlist tetap sementara. Tidak ada request CRUD watchlist dari Flutter pada tahap ini. Penghapusan otomatis pada watchlist database hanya dikerjakan trigger reviews_remove_watchlist, dalam transaksi insert/update review.

Verifikasi database terbaru berdasarkan hasil SQL Editor yang dikirim pemilik proyek pada tahap ini: kolom reviews/watchlist sesuai, UUID dan auth.users FK tersedia, unique(user_id,movie_id), rating 1-5, ulasan <=500, watched_date <= tanggal Asia/Jakarta, indeks tersedia, ENABLE/FORCE RLS pada kedua tabel, delapan policy *_select_own/*_insert_own/*_update_own/*_delete_own, grants CRUD untuk authenticated tanpa grants anon, dan trigger AFTER INSERT OR UPDATE tersedia. Migration tidak diterapkan ulang. Pengujian isolasi/trigger pgTAP 51 kasus sebelumnya lulus pada Prompt 5; hasil rerun pada Prompt 6 masih menunggu pemilik proyek. Pemeriksaan REST read-only terbaru mengonfirmasi kedua tabel menolak akses anonim; ini tidak menggantikan pgTAP.

File implementasi tahap ini:
- lib/app/repositories/personal_data_repository.dart
- lib/app/controllers/demo_session_controller.dart (cache tampilan/demo dan routing operasi review remote)
- lib/app/controllers/auth_controller.dart (mulai load review saat identitas diterima)
- lib/app/controllers/review_form_controller.dart
- lib/app/controllers/history_controller.dart
- lib/app/bindings/app_binding.dart
- lib/app/models/database_records.dart (komentar)
- lib/app/views/write_review_view.dart, review_history_view.dart, movie_detail_view.dart, account_view.dart
- lib/app/widgets/demo_ui.dart
- test/review_crud_test.dart (15 kasus CRUD, mock HTTP, race akun, pagination, validasi, jaringan, UI)
- test/auth_controller_test.dart (fixture cache autentikasi, tanpa write demo pada akun nyata)
- README.md

Pengujian langsung di HP harus mencakup create/read/update/delete, Batal konfirmasi hapus, restart proses, logout/login, dua akun, rating belum dipilih, tanggal masa depan, ulasan kosong/terlalu panjang, film duplikat, dan jaringan mati saat save. Untuk tes trigger gunakan suite SQL yang sudah tersedia: fixture watchlist dibuat lewat SQL dalam transaksi rollback; Flutter tidak menulis watchlist online.

Hasil otomatis Prompt 6: flutter analyze tanpa temuan; suite lengkap 70 pengujian lulus, 3 opt-in dilewati; pemeriksaan read-only Supabase dan smoke test TMDB asli masing-masing lulus terpisah. Suite CRUD terdiri dari 15 pengujian. Layout 320x568, 412x915, teks 200%, serta form online 320x568 tidak melaporkan overflow. Build berhasil dipasang dan diluncurkan pada Samsung SM-A207F; pengujian CRUD akun nyata, persistensi setelah restart/login, dua akun, jaringan mati pada HP, dan rerun pgTAP masih menunggu hasil pengguna. Hash SHA-256 keempat file Rujukan tetap sama; kredensial tidak ditemukan di source/test/SQL/dokumentasi dan kedua konfigurasi lokal tetap diabaikan Git.

Jalankan dengan kedua konfigurasi lokal yang sudah tersedia:

```powershell
flutter analyze
flutter test
flutter run -d R9CMB0948BJ --debug --no-resident --dart-define-from-file=config/tmdb.json --dart-define-from-file=config/supabase.json
```

Konfigurasi lokal tetap diabaikan Git. Tidak ada kebutuhan migration tambahan, service_role, secret key, atau perubahan provider autentikasi. Bagian Prompt 5/4 di bawah merupakan catatan historis sebelum CRUD review diaktifkan. Prompt 7 tidak dikerjakan.


Aplikasi Flutter Android dengan tujuh layar lengkap: Login/Register, Beranda, Detail Film, Tulis Review, Riwayat, Watchlist, dan Akun. Tema Material 3, navigasi, dependency injection, dan state menggunakan GetX. TMDB menyediakan katalog asli ketika dikonfigurasi. Akun menggunakan Supabase Auth ketika dikonfigurasi; review dan watchlist tetap sementara dalam memori, belum tersambung ke database.

## Menjalankan

Flutter stable 3.47.2 / Dart 3.13.2 digunakan dalam pengembangan. Siapkan Android SDK dan HP dengan USB Debugging yang diizinkan.

```powershell
flutter pub get
flutter devices
flutter run -d <device-id> --dart-define-from-file=config/tmdb.json --dart-define-from-file=config/supabase.json
```

Dengan Supabase aktif, form **Masuk/Daftar** menggunakan akun nyata dan akses tanpa login dihapus. Tanpa konfigurasi Supabase, **Jelajahi demo tanpa akun** serta seluruh perilaku demo lama tetap tersedia. TMDB dan Supabase dapat dikonfigurasi terpisah; file TMDB sebelumnya tidak diubah.

## Konfigurasi dan autentikasi Supabase

- `config/supabase.json` menyimpan Project URL serta Publishable Key secara lokal dan diabaikan Git. `config/supabase.example.json` adalah contoh publik dengan nilai kosong. File konfigurasi tidak menjadi Flutter assets.
- Isi variabel `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY`; jangan memakai service-role, secret key, atau JWT administrator. Validasi bootstrap hanya menerima URL HTTPS dan format client publishable key.
- `main.dart` tetap memanggil `CNemaApp`. Perubahannya hanya memastikan Flutter binding siap, memanggil service bootstrap yang menjalankan `Supabase.initialize(debug: false)`, lalu menginjeksi hasilnya ke binding GetX. Tidak ada contoh aplikasi Supabase pengganti.
- Kedua file build digabung melalui dua flag `--dart-define-from-file`; jangan menyalin kredensial ke source, test, log, atau dokumentasi. Publishable key memang untuk aplikasi klien; keamanan data tetap bergantung pada RLS. Nilai konfigurasi build dapat diekstraksi dari APK.
- Jika konfigurasi kosong/tidak lengkap, mode demo tersedia dengan instruksi yang jelas. Jika konfigurasi valid tetapi inisialisasi gagal, mode Supabase tetap tertutup: aplikasi meminta konfigurasi/koneksi diperiksa, tanpa membuka akses anonim sebagai jalan pintas.
- SDK mengelola penyimpanan sesi dan refresh token. Sesi valid dipulihkan saat startup; sesi kedaluwarsa dicoba diperbarui sebelum membuka Home. Error stream ditangani agar tidak menjadi exception tanpa penanganan.
- Registrasi mendukung konfirmasi email: ketika server belum mengembalikan sesi, pengguna tetap di Login, mendapat instruksi verifikasi dan tombol kirim ulang. Login, daftar, resend, dan logout memiliki status loading serta pesan aman tanpa isi respons privat.
- Error `over_email_send_rate_limit` ditampilkan sebagai batas pengiriman email; `over_request_rate_limit` sebagai batas permintaan autentikasi. Keduanya tidak lagi digabung menjadi pesan umum. Jika masih memakai pengirim email bawaan, Supabase membatasi pengiriman menjadi 2 email/jam untuk seluruh proyek; periksa Auth Logs untuk memastikan penyebab, tunggu kuota pulih atau konfigurasi SMTP sendiri melalui dashboard. Jangan mengulang signup/resend berulang kali. Lihat [batas resmi Supabase Auth](https://supabase.com/docs/guides/auth/rate-limits). Perubahan pesan ini diuji dengan respons HTTP 429 mock tanpa mengirim email nyata.
- Logout mengakhiri sesi perangkat ini. Proteksi GetX berlaku untuk Home, Detail, dan Form Review. Pergantian akun membuang route/form akun lama.
- Dalam mode Supabase, review/watchlist mulai kosong dan hanya disimpan di memori selama sesi. Refresh untuk pengguna yang sama mempertahankan data sementara; logout atau pergantian user membersihkannya. Tidak ada data contoh yang dimasukkan ke database atau dicampurkan antar-akun.

### Langkah dashboard untuk pengujian di HP

1. Pada **Authentication → Providers → Email**, pastikan provider email aktif. Proyek yang diperiksa meminta verifikasi email.
2. Pada **Authentication → URL Configuration → Redirect URLs**, tambahkan `io.cnema.app://login-callback/`. Intent filter Android dan penerima PKCE sudah tersedia di aplikasi.
3. Jalankan build dengan kedua file konfigurasi. Daftar menggunakan email yang bisa Anda akses, buka email verifikasi pada HP yang sama, lalu masuk. Jika callback belum dikonfigurasi, selesaikan verifikasi di browser lalu kembali masuk secara manual.
4. Pastikan email muncul di Akun. Tutup aplikasi sepenuhnya dan buka lagi untuk memeriksa pemulihan sesi; lalu logout dan pastikan halaman utama tidak dapat dibuka tanpa login.
5. Uji akun kedua: review/watchlist sementara akun pertama harus tidak muncul. Pengujian akun nyata ini dilakukan sendiri oleh pemilik proyek; kata sandi tidak perlu dikirim melalui chat atau disimpan di repo.

## Database: migration diterapkan dan tes RLS selesai

Migration diterapkan secara manual oleh pemilik proyek. Pada 14 November 2026, screenshot database memperlihatkan kedua tabel, RLS aktif/dipaksakan, delapan policy kepemilikan, constraint, dan trigger. Hasil `finish()` pada suite pgTAP yang dijalankan pemilik proyek menampilkan satu baris `1..51` tanpa diagnostik kegagalan: 51 pengujian selesai. Hasil ini berasal dari eksekusi manual pemilik proyek; agen tidak memiliki koneksi administrator database dan tidak menerapkan DDL sendiri.

1. `supabase/migrations/202611130001_auth_data_foundation.sql` telah dijalankan. **Jangan jalankan ulang pada proyek ini.** File tetap disimpan untuk pemeriksaan dan penyiapan schema baru.
2. Jalankan `supabase/verify_schema.sql` setelah migration. Periksa kolom, constraint, indeks, RLS, grants, policy, dan trigger.
3. Aktifkan pgTAP bila diperlukan, lalu jalankan `supabase/tests/database/rls_isolation_test.sql` sebagai role database pengujian yang sesuai (misalnya melalui psql/runner Supabase). Pastikan semua hasil TAP `ok`. Fixture dua user, review, serta watchlist berada dalam transaksi yang diakhiri `ROLLBACK`.

Migration mencakup UUID `gen_random_uuid()`, FK `auth.users` dengan cascade, default `auth.uid()` dan timestamp, unique `(user_id,movie_id)`, JSONB array genre, rating 1–5, ulasan maksimal 500 karakter PostgreSQL, dan penolakan tanggal masa depan untuk INSERT/UPDATE. Batas tanggal memakai hari **Asia/Jakarta** secara eksplisit agar tidak berubah karena timezone sesi API. Indeks mendukung daftar per pengguna dan urutan tanggal.

RLS diaktifkan dan dipaksakan pada kedua tabel. Policy SELECT/INSERT/UPDATE/DELETE membatasi owner melalui `auth.uid()`; policy UPDATE memiliki USING sekaligus WITH CHECK. Grants tabel untuk PUBLIC/anon dicabut. Fungsi trigger memakai SECURITY INVOKER, search path kosong, nama tabel lengkap, serta tidak dapat dipanggil sebagai RPC oleh klien. Penyimpanan/edit review dan penghapusan watchlist pengguna/film yang sama berjalan dalam transaksi DML yang sama.

Tes SQL mencakup CRUD milik sendiri, larangan membaca/mengubah/menghapus data user lain, larangan menyisipkan/memindahkan owner ke user lain, akses anon, unique/validasi, keberhasilan trigger, kegagalan review yang mempertahankan watchlist, dan film yang sama milik user lain yang harus tetap ada. **51 tes tersebut telah dijalankan pemilik proyek dan hasil akhirnya tidak melaporkan kegagalan.** Data fixture diakhiri `ROLLBACK`. Tes Dart bukan pengganti verifikasi RLS server.

Model `database_records.dart` serta repository `personal_data_repository.dart` hanya menyiapkan bentuk row dan koneksi Supabase SDK. `onlineCrudEnabled` tetap false dan tidak ada operasi CRUD database dari aplikasi pada Prompt 5.

## Perubahan dan pengujian Prompt 5

- `main.dart`, `app.dart`, binding, dan route: bootstrap terpusat, injeksi Auth, dan middleware proteksi.
- `services/supabase_config.dart`, `supabase_bootstrap.dart`: konfigurasi lokal, pemeriksaan jenis key, inisialisasi SDK, serta fallback/fail-closed.
- `repositories/auth_repository.dart`, `supabase_auth_repository.dart`, `controllers/auth_controller.dart`: login, daftar, logout, resend, pemulihan sesi, dan stream Auth.
- Controller/view Login dan Akun: integrasi form asli, email pengguna, loading/error/verifikasi, dan logout. FormKey dimiliki masing-masing view agar redirect tidak menimbulkan konflik form.
- `demo_session_controller.dart`: pemisahan sesi akun; `database_records.dart`/`personal_data_repository.dart`: persiapan tahap database berikutnya, tanpa CRUD online.
- Manifest Android: callback email PKCE; `pubspec.yaml`/lock: `supabase_flutter` stable; `.gitignore`: konfigurasi lokal.
- `android/gradle.properties`: menonaktifkan incremental cache Kotlin dan menggunakan compiler in-process untuk plugin Android yang sumbernya di drive C: sedangkan proyek di D:.
- SQL migration, verification, serta pgTAP; pengujian Auth controller/widget dan adapter SDK memakai HTTP mock, model/config, serta probe read-only opt-in.

```powershell
flutter analyze
flutter test
flutter test --dart-define=CAPTURE_UI=true
flutter test --dart-define=RUN_SUPABASE_CHECK=true test/supabase_connection_test.dart
```

Suite dengan pratinjau meluluskan 54 tes (dua probe jaringan dilewati); suite standar memakai mock sehingga tidak bergantung pada akun atau jaringan. Probe Supabase read-only dijalankan terpisah dan lulus, tanpa membuat akun atau menulis data. Kasus Auth meliputi restore, konfirmasi email, loading/duplikasi submit, error aman, stream error, isolasi A/B, refresh pengguna sama, response startup lama, route guard, logout, serta layout 320×568 dan teks 200%. Seluruh tes TMDB sebelumnya tetap disertakan.

Build Prompt 5 dengan kedua konfigurasi berhasil dibangun, dipasang, dan diluncurkan pada Samsung SM-A207F (Android 11). Build pertama mengalami masalah cache incremental Kotlin lintas drive; konfigurasi Gradle proyek di atas mengatasinya. `flutter analyze` tanpa temuan, dan checksum seluruh file Rujukan tetap sama. Registrasi/login/verifikasi/logout serta pemulihan sesi nyata pada HP masih menunggu konfirmasi pengujian pemilik akun; tes mock bukan bukti bahwa alur email nyata tersebut sudah selesai dijalankan. Migration dan 51 tes pgTAP sudah dijalankan manual berdasarkan bukti screenshot tanggal 14 November 2026. Tidak ada kredensial asli pada source/test/SQL/dokumentasi, tidak ada CRUD review/watchlist online, serta tidak ada push/rebase/perubahan branch. Pengembangan tetap dibatasi pada Prompt 5.

## Perilaku demo

- Dengan token, Trending, Populer, Rating Tinggi, pencarian, dan detail memakai endpoint TMDB masing-masing. Tanpa token, katalog tujuh film lokal dan poster gradasi tetap tersedia beserta instruksi konfigurasi.
- Pencarian TMDB memakai debounce 400 ms. Respons pencarian atau kategori lama diabaikan; tombol Muat lebih banyak mempertahankan hasil dan menghindari ID duplikat. Loading, hasil kosong, error, dan retry tersedia.
- Detail dan formulir selalu menerima film yang dipilih melalui argument route GetX. Film yang sudah direview membuka data review lama untuk diedit.
- Rating 1–5 wajib dipilih, tanggal tonton tidak boleh di masa depan, dan ulasan opsional dibatasi 500 karakter. Pemilih tanggal menggunakan lokalisasi Indonesia.
- Simpan/edit/hapus review dan tambah/hapus watchlist hanya mengubah memori sesi. Penghapusan dan logout memakai dialog konfirmasi. Pesan UI menjelaskan bahwa perubahan tidak permanen.
- Satu review per film; menyimpan review menghapus film itu dari watchlist sesi demo.
- Riwayat mendukung filter rating dan genre serta pengurutan tanggal terbaru, terlama, dan rating tertinggi. Ringkasan ulasan ditampilkan satu baris dengan elipsis.
- Akun menghitung total, rata-rata, dan genre favorit dari sumber review yang sama. Beranda menghitung aktivitas berdasarkan tanggal tonton pada bulan berjalan.
- Genre favorit dihitung dari review berating minimal empat. Jika seri, tanggal tonton terbaru menjadi penentu, lalu nama genre alfabetis.
- Hanya dalam mode tanpa Supabase, data awal berisi tiga review (rating 5, 4, 4; rata-rata 4,3) dan empat watchlist. Dalam mode Supabase, sesi data sementara dimulai kosong.
- Mode demo kembali ke fixture awal saat logout/proses baru. Mode Supabase memulihkan akun melalui SDK tetapi tidak memulihkan review/watchlist sementara; kata sandi tidak disimpan oleh aplikasi.
- Tidak ada CRUD review/watchlist online atau penerapan database otomatis pada tahap ini.

## Konfigurasi TMDB lokal

`config/tmdb.example.json` adalah contoh tanpa token. Jika file lokal belum ada, salin contoh ini, lalu isi `TMDB_READ_ACCESS_TOKEN` dengan **API Read Access Token** milikmu (nilai token saja, tanpa awalan Bearer). Jangan menimpa konfigurasi lokal yang sudah terisi.

```powershell
if (!(Test-Path config/tmdb.json)) {
  Copy-Item config/tmdb.example.json config/tmdb.json
}
flutter run -d R9CMB0948BJ --debug --no-resident --dart-define-from-file=config/tmdb.json
```

`config/tmdb.json` diabaikan `.gitignore`, tidak dimasukkan ke Flutter assets, dan tidak dicetak oleh aplikasi. Service memakai header Authorization Bearer, tidak menaruh token pada query URL, serta mengganti error HTTP/network dengan pesan aman tanpa mencetak header atau isi respons. Hindari log verbose atau membagikan artefak build yang berisi kredensial.

`--dart-define-from-file` adalah konfigurasi build, bukan penyimpanan rahasia yang aman: token di APK tetap dapat diekstraksi. Mekanisme ini sesuai tahap aplikasi klien saat ini; backend perantara belum dibuat.

Tanpa token, jalankan `flutter run` untuk mode katalog demo. Token tidak valid menghasilkan pesan akses ditolak dan tombol retry; aplikasi tidak diam-diam mengganti kegagalan API dengan data palsu.

## Endpoint dan fallback metadata

- `GET /3/trending/movie/week`
- `GET /3/movie/popular`
- `GET /3/movie/top_rated`
- `GET /3/search/movie?query=...`
- `GET /3/movie/{movie_id}`
- `GET /3/configuration` untuk alamat CDN HTTPS dan ukuran poster; konfigurasi dicache selama proses aplikasi.

Daftar dan detail memprioritaskan `language=id-ID`. Detail meminta `en-US` jika judul, sinopsis, atau genre terjemahan kosong, lalu hanya mengisi bagian yang hilang. Judul asli dipakai jika perlu; metadata yang tetap kosong diberi label tahun/genre/durasi/sinopsis belum tersedia. Rating TMDB tetap 0–10, rating review pribadi 1–5.

Poster mengikuti konfigurasi gambar TMDB. Jika konfigurasi sementara gagal, gunakan fallback CDN terdokumentasi `https://image.tmdb.org/t/p/w500/`; path kosong atau unduhan gagal menampilkan gradasi yang sama dengan UI sebelumnya. Lihat [autentikasi aplikasi TMDB](https://developer.themoviedb.org/docs/authentication-application) dan [konfigurasi gambar TMDB](https://developer.themoviedb.org/docs/image-basics).

## Arsitektur dan perubahan Prompt 4

- `services/tmdb_config.dart`, `tmdb_service.dart`, `tmdb_image_configuration.dart`: konfigurasi build, HTTP terinjeksi dengan timeout, error tersanitasi, fallback bahasa, dan URL poster.
- `repositories/movie_repository.dart`, `tmdb_movie_repository.dart`, `demo_movie_repository.dart`: kontrak katalog paginasi/detail dan dua sumber data terpisah. Tidak ada koneksi jaringan dari repository demo.
- `models/movie.dart`, `movie_page.dart`: parsing JSON, metadata opsional, poster, dan status pagination. `DemoReview` tetap menggunakan struktur sebelumnya.
- `controllers/home_controller.dart`, `movie_detail_controller.dart`: debounce, penanda generasi permintaan, retry, pagination, dan pengambilan detail berdasarkan ID pilihan.
- `controllers/demo_session_controller.dart`: snapshot metadata sementara untuk film yang direview/ditambahkan ke watchlist. Data tidak bergantung pada isi halaman katalog yang sedang terbuka.
- ID tujuh film fixture diganti dari 1–7 menjadi ID TMDB film yang sama agar tidak bertabrakan dengan katalog asli. Tidak ada migrasi penyimpanan karena sesi demo tidak persisten.
- Binding, route, Home, Detail, poster bersama, dan atribusi Akun diperbarui tanpa mengganti tema atau struktur navigasi. Manifest Android mencantumkan izin INTERNET.
- `pubspec.yaml`/lock menambahkan package `http`; `.gitignore` melindungi file konfigurasi lokal.
- Pengujian baru: `tmdb_service_test.dart`, `tmdb_controller_test.dart`, `tmdb_widget_test.dart`, fixture `tmdb_test_support.dart`, dan smoke test opt-in `tmdb_live_test.dart`. Pengujian Prompt 3 disesuaikan ke ID TMDB resmi.

## Verifikasi Prompt 4

```powershell
flutter analyze
flutter test
flutter test --dart-define=CAPTURE_UI=true
flutter test --dart-define=RUN_TMDB_SMOKE=true test/tmdb_live_test.dart
```

Suite standar sepenuhnya offline memakai HTTP mock, tanpa token asli: parsing JSON, URL poster, lima endpoint, fallback bahasa, timeout/network/HTTP 401/403/404/429/503, data rusak, ID detail tidak cocok, debounce 400 ms, respons lama, pagination/deduplikasi/retry, unduhan poster gagal, seluruh navigasi, serta review/watchlist demo. Ukuran 320×568, 412×915, keyboard, dan teks 200% diuji.

Smoke test opt-in membaca file lokal langsung di memori, tanpa mencetak token. Pengujian ini tidak termasuk suite standar dan memerlukan koneksi TMDB. Uji langsung tahap ini berhasil untuk kelima endpoint utama, detail Interstellar, dan halaman kedua trending. `flutter analyze` tanpa temuan; pengujian dengan pratinjau meluluskan 38 tes dan melewati smoke test, yang sudah dijalankan terpisah dan lulus.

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

Suite normal Prompt 4 berisi 37 pengujian aktif dan dua pengujian opt-in yang dilewati (pratinjau serta smoke test langsung). Dengan `CAPTURE_UI=true`, 38 pengujian dijalankan dan menghasilkan delapan PNG pada `build/ui_preview/` (tujuh layar serta mode registrasi), sementara smoke test tetap dilewati. Pratinjau memakai mode katalog demo, ukuran logis 360×760, font Roboto, dan ikon Material dari cache SDK; tidak memerlukan gambar dari internet.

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

Riwayat Prompt 3 (13 November 2026): 17 pengujian UI/demo lulus dan aplikasi berhasil dipasang pada Samsung SM-A207F.

Hasil akhir Prompt 4: analisis tanpa temuan, 38 pengujian dengan pratinjau lulus, serta smoke test TMDB asli lulus terpisah. Build dengan `--dart-define-from-file=config/tmdb.json` berhasil dibangun, dipasang, dan diluncurkan pada Samsung SM-A207F (Android 11). Pemeriksaan memastikan token asli tidak terdapat dalam source/test/dokumentasi, file lokal tidak terlacak Git dan diabaikan, serta checksum keempat file Rujukan tetap sama. Tidak ada perubahan branch, push, database, autentikasi nyata, atau integrasi Supabase. Pekerjaan berhenti pada Prompt 4.
