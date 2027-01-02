# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status utama

- Repository resmi: `yogaadiari-sys/Printer-Live`.
- `main`: aplikasi M1. Source aplikasi tidak diubah oleh pekerjaan Task 1 terbaru.
- Branch implementasi aktif: `m2/task1-grid-canvas2d-clean-20270102`.
- Branch dokumentasi: `project-notes`.
- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- Fokus aktif adalah **Tahap 1 geometri kertas**. Tahap 1 belum selesai dan belum disetujui pengguna. Tahap 2 belum dimulai. Gerakan mencetak belum dimulai.

## HEAD, baseline, dan bukti Git

- Baseline bersih Task 1: `40c493bc9db722150f525aff672908ae596ce8da`.
- Branch aktif terakhir diverifikasi pada HEAD `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Branch aktif memiliki 2 commit di atas baseline dan 0 commit di belakangnya.
- Commit source yang memicu validasi Run #66: `a53783f10af16a04c4eee4422dd1ede7a38a6238`.
- Setelah validasi sukses, workflow menyinkronkan formatting/build inputs melalui commit otomatis `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Perbandingan baseline ke HEAD menunjukkan perubahan hanya pada empat file: workflow validasi, grid helper, dan dua file tes grid. Tidak ada integrasi ke `PrinterStage`, runtime asset archive, atau konfigurasi asset Flutter.
- Branch lama `m2/engine-player-foundation-20270101` adalah percobaan terdahulu. Jangan melanjutkan, cherry-pick, atau menyalin model geometri dari branch tersebut. Branch itu disimpan sebagai riwayat.

## Validasi terakhir — GitHub Actions Run #66

- Run: [Dart core validation #66](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53226829983).
- Run ID: `53226829983`; trigger SHA: `a53783f10af16a04c4eee4422dd1ede7a38a6238`.
- Status: **SUCCESS**, selesai 2 Januari 2027.
- Formatter, Flutter dependency resolution, Flutter analyzer, seluruh Flutter tests, dan ekspor/upload PNG diagnostik berhasil.
- Langkah root Dart dan package PirateTok dilewati karena perubahan berada pada jalur aplikasi Flutter M2.
- Build APK dan upload APK dilewati karena workflow menetapkan `BUILD_APK=false`.
- Artifact visual: `pfp-m2-visual-previews-66`, ID `18436422321`, masa simpan 7 hari. [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53226829983).
- Makna hasil: kode yang ada lulus pemeriksaan statis/tes dan proses ekspor preview. Hasil itu **bukan** bukti visual telah diterima, aplikasi telah diuji di HP, atau Tahap 1 selesai.

## Implementasi grid yang benar-benar ada

File baru: `app/lib/engine/printer_paper_surface_grid.dart`.

- Artboard 1536×1536.
- 15 baris × 11 kolom = 165 control points.
- 14 × 10 = 140 sel; 2 segitiga per sel = 840 triangle indices.
- Menyediakan koordinat X terukur per baris, bilinear material-coordinate lookup, outline path, triangle mesh, dan painter diagnostik.
- `buildVertices(feedOffsetY)` saat ini hanya menambahkan offset Y seragam ke seluruh node. Ini **belum** mendeformasi permukaan menjadi transisi/curl dan belum membangun underside yang masuk ke belakang printer.
- Tes grid memverifikasi struktur/pemetaan; tes preview mengekspor PNG diagnostik. Keduanya lulus di Run #66.

## Yang belum terintegrasi / belum selesai

- `app/lib/engine/printer_stage.dart` belum berubah dari baseline: `PrinterStageImages` tetap menggunakan satu bitmap background gabungan yang sudah memuat kertas. Painter belum menggambar mesh paper surface.
- `app/lib/engine/runtime_asset_archive.dart` belum ditambah loader asset layer tambahan.
- `app/pubspec.yaml` masih hanya mendaftarkan runtime ZIP dan font; paket layer terpisah belum didaftarkan.
- Layer environment-without-paper, paper texture, dan front-lip/occlusion mask belum dikomit atau dipakai runtime. Kandidat paket layer dan preview komposisi statis sempat dibuat di lingkungan kerja lokal, tetapi belum menjadi bagian repository dan belum diuji sebagai render feed dinamis.
- Belum ada preview dari `PrinterStage` aktual pada beberapa posisi feed yang membuktikan sambungan segmen, tekstur, perspektif, curl, underside, atau occlusion.
- Grid mesh yang ada masih tahap implementasi diagnostik. Jangan menyebutnya renderer kertas atau geometri final yang disetujui.

## Dua tahap geometri yang disepakati

1. **Tahap 1 — Rekonstruksi grid dan pembentukan permukaan kertas.** Kerjakan grid sesuai gambar acuan pengguna, perspektif, pemisahan layer, koordinat material, mesh Canvas 2D, kontinuitas sambungan kertas, transisi, muka curl, underside yang masuk ke belakang printer, serta occlusion. Buktikan dengan PNG aktual.
2. **Tahap 2 — Integrasi artwork Run #53 dan verifikasi.** Pertahankan artwork apa adanya, gunakan mapping material/mesh yang sama pada kertas dan raster artwork, verifikasi proporsi, tekstur, seam, feed/curl, underside, serta occlusion melalui PNG.

Semua pemeriksaan mesh, split layer, sambungan, transisi, curl, underside, dan PNG merupakan bagian dari dua tahap ini, bukan subtask baru. Tahap 2 baru dimulai setelah Tahap 1 disetujui. Gerakan mencetak baru dimulai setelah kedua tahap diterima pengguna.

## Referensi dan keputusan yang tidak boleh dibuka ulang

- Grid acuan: Library `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp`, WEBP RGB 1536×1536. Ambil ulang melalui Library jika tidak tersedia di sesi chat baru; jangan mengganti dengan mesh generik atau grid seragam.
- Komposisi statis Run #53 diterima pengguna. Itu referensi artwork/komposisi statis saja, bukan gerakan atau deformasi feed/curl.
- Pertahankan background resmi, Free/Small T1–T6 V3, Gift Large+ V2, Dedication V2, artwork, mekanisme v2, anchor, sambungan, dan posisi standby.
- Feed harus membawa kertas serta artwork yang sudah tercetak bersama-sama masuk ke belakang printer dan tertutup bodi secara bertahap. Jangan membalik kertas keluar ke depan.
- Bibir curl boleh menutupi bagian kartu secara progresif bila kontur dan perspektifnya benar; kartu tidak boleh tampak terpotong secara acak, melayang, menembus, atau berubah proporsi secara tidak wajar.
- Gunakan satu Flutter Canvas 2D; jangan menambah renderer 3D, physics engine, controller/Ticker, atau jalur render paralel.
- Dua tahap geometri PNG-only. APK baru dibuat ketika gerakan aktual siap dinilai di perangkat.
- Run #58 APK/PNG ditolak pengguna dan tidak boleh dipakai sebagai target visual atau kalibrasi. Run #64 merupakan kegagalan analyzer pada branch percobaan lama; Run #66 adalah validasi branch bersih saat ini.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap fail-closed. Task 2/3, M3, dan M4 di luar cakupan aktif.

## Langkah berikutnya

Lanjutkan satu batch implementasi Tahap 1 pada branch `m2/task1-grid-canvas2d-clean-20270102`: audit source baseline dan helper grid yang sudah ada, integrasikan pemisahan layer serta mesh ke painter Canvas 2D yang benar-benar merender kertas, lalu hasilkan dan inspeksi PNG diagnostik pada beberapa posisi feed. Perbaiki dalam satu rangkaian koheren dan minta penilaian visual pengguna setelah bukti aktual tersedia. Jangan memulai Tahap 2, gerakan mencetak, APK, atau mengubah `main` sebelum gate yang sesuai.
