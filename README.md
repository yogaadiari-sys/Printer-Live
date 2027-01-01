# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: `main`
- Branch implementasi M2: `m2/engine-player-foundation-20270101`
- Branch dokumentasi: `project-notes`
- Status: **M1 SELESAI; M2 AKTIF pada branch kerja terpisah dan belum digabung ke main.**

## Status repository terbaru — 1 Januari 2027

- HEAD saat sinkronisasi: `main` `08448cdfbe3bdcc7636264b155c75ff66bf8fbf5`; M2 `4e194975da19f0121ee57caecc2101a1d86c20e6`; dokumentasi `project-notes` diperiksa terpisah. Selalu periksa ulang HEAD sebelum bekerja.
- `main` tetap baseline aplikasi M1. Implementasi M2 berada di branch `m2/engine-player-foundation-20270101`, 18 commit di depan dan tidak tertinggal dari `main`; M2 belum digabung.
- M1 sudah selesai. Core LIVE/PrintJob, aturan kapasitas, segmentasi, pengaturan Free, dan gate produksi tetap di `main`. `commonMsgIdVerified=false` wajib dipertahankan; Gift LIVE produksi dan auto-print belum aktif.
- Fondasi M2 yang sudah tersimpan mencakup bundle aset runtime 32 file, panggung printer statis, timeline dengan satu Ticker, SyntheticPrintJob, satu bridge Media3 ExoPlayer, satu SoundPool/audio manager, fixture H.264 debug-only, serta Roboto Variable dan Roboto Serif Variable dengan lisensi.
- **Kemajuan engine terbaru:** `PrinterEngineCanvas` kini menghubungkan `SingleTickerPrintController` yang sudah ada ke satu `PrinterStage` Canvas. Pergantian job/profile menggunakan kembali controller/Ticker yang sama. Tidak dibuat engine, renderer, controller, ticker, player, atau audio manager kedua.
- `PrinterStageFrame` menerima posisi mekanisme dan raster artwork siap gambar, dengan clip reveal/glow opsional. Resolver pose produksi belum dibuat; komposisi artwork/avatar/frame/teks, reveal kartu, profil gerak, dan alur cetak end-to-end masih harus diselesaikan. Semua parameter gerak harus dirancang dari nol dan mendapat persetujuan eksplisit sebelum diterapkan.
- Actions Run #47 (ID `53161288988`) berhasil: formatter, Flutter analyzer, dan tes Flutter lulus. Build APK dan upload artifact dilewati karena `BUILD_APK=false`; run menghasilkan 0 artifact. Belum ada APK atau uji pada HP.
- Roboto dan Roboto Serif sudah tersedia, tetapi bobot dan axis final belum dikunci.

## Kebijakan GitHub Actions dan APK

- Push pada `main` atau branch M2 tetap menjalankan workflow validasi secara otomatis. Secara default, langkah build APK dilewati.
- Sakelar berada di bagian atas `.github/workflows/dart-core-validation.yml`: `BUILD_APK: 'false'`. Untuk satu checkpoint yang membutuhkan APK, ubah menjadi `'true'` pada branch yang sedang dikerjakan lalu push perubahan tersebut. Workflow push yang sama akan menjalankan validasi, membangun APK debug, dan mengunggah artifact `pfp-printer-debug-<run_number>`.
- Setelah APK dibuat, kembalikan sakelar ke `'false'` agar push berikutnya tidak ikut membangun APK. Artifact disimpan 7 hari; periksa artifact aktual sebelum membagikan APK. Tidak ada workflow manual terpisah.
- Jalankan build hanya ketika APK diperlukan untuk evaluasi perangkat, diminta pengguna, atau menjadi deliverable tahap tersebut. Dokumentasi saja tidak memerlukan workflow aplikasi.

## Core yang sudah tersedia



- Satu konektor TikTok LIVE PirateTok 0.2.1 melalui adapter internal.
- Normalisasi Gift, Follow, Share, Like, Comment, dan Join.
- Satu `LiveSessionManager`, satu store SQLite, dan satu `GiftEventCoordinator`.
- SQLite schema version 4 dengan satu model `PrintJob` untuk Gift dan Free Activity.
- Free Join/Follow/Share/Comment memiliki klaim per penonton/per kategori/per sesi; Like memakai milestone setiap 100 total Like.
- Lima sakelar Free terpisah di UI Pengaturan, semuanya default OFF.
- Kapasitas antrean tersimpan: maksimum total 1.000 job, maksimum Free 800 job, dan cadangan Gift 200 job. Validasi memastikan Free + cadangan Gift tidak melebihi batas total.
- Klaim/progress Free dan penyimpanan PrintJob Free dilakukan dalam transaksi SQLite yang sama. Job yang ditolak karena kapasitas tidak dibuat; klaim/progress yang sudah diterima tetap dikonsumsi.
- Logika segmentasi PrintJob Free/Small ke T1–T6 serta Large+ standalone sudah tersedia. Pemilihan pasangan layout 50:50 dilakukan sekali ketika lembar baru dibuka dan dikunci selama lembar itu aktif.

**Batas penting:** segmenter belum dijalankan oleh consumer produksi. Belum ada scheduler/dispatcher atau kontrol printer. `commonMsgIdVerified=false` tetap dipertahankan, sehingga event Gift LIVE masih fail-closed dan tidak boleh membuat PrintJob produksi. Tidak ada auto-print.

## Keputusan visual yang tetap dijaga

- Free/Small T1–T6 revisi v3, Large+/Dedication v2, latar statis resmi, dan mekanisme v4 telah disetujui. Jangan mengubah geometri tanpa instruksi.
- Latar/kertas/curl statis. Empat komponen mekanik dinamis adalah crossbar, slider kiri, slider kanan, dan printhead.
- Peta mekanik yang berlaku: `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`; jangan menggunakan peta v1.
- Video pendamping akan diimpor dan dikelola pengguna melalui Pengaturan M4, bukan dibundel permanen. Slot: default + Small/Large/Very Large/Super. Video tier berubah saat Gift PrintJob benar-benar aktif, bukan saat event diterima/masuk antrean. Default loop saat idle/Free; audio video dibisukan.
- Standar impor yang disetujui: MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 FPS, target sekitar 2 Mbps; AAC-LC opsional; video non-16:9 ditampilkan dengan contain; file tidak kompatibel ditolak tanpa transcode otomatis.
- Suara printer harus natural dan sinkron dengan timeline gerakan. Dikerjakan bersama animasi M2; SoundPool hanya kandidat untuk efek pendek. Belum ada aset video/audio final.

## Fokus tahap berikutnya

**M2 — lanjutkan komposisi artwork kartu pada jalur Canvas yang sudah terhubung.** Gunakan WebP ornament, JSON layout, koordinat V3/V2 yang disetujui, avatar dinamis, frame/ring, dan teks dinamis. Siapkan satu raster komposisi per PrintJob sebelum animasi; jangan decode, parsing JSON, atau menyusun ulang artwork setiap frame.

Setelah komposisi statis, rancang gerakan runtime dari nol dan konsultasikan rancangan lengkap kepada pengguna. Jangan menetapkan atau menerapkan lintasan, urutan fase, kecepatan, akselerasi, durasi, jeda, travel, atau batas gerak sebelum ada persetujuan eksplisit. Implementasikan resolver gerak dan reveal sesudah persetujuan tersebut, dengan satu renderer dan timebase/Ticker yang sama.

Lihat `CURRENT_STATE.md` dan bagian terbaru `DECISION_LOG.md` pada branch `project-notes` untuk checkpoint, hasil validasi, dan langkah lanjutan. Jangan mengulang audit M1, pengadaan font, atau fondasi M2 yang sudah tersimpan. Tidak perlu menunggu video/audio final, queue M3, atau UI importer M4. Satu SyntheticPrintJob tetap menjadi alat uji M2.

## Aturan kesinambungan

- `CURRENT_STATE.md` di branch `project-notes` adalah snapshot status aktif.
- Sebelum bekerja, baca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch `project-notes`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Efisiensi GitHub Actions adalah syarat mutlak. Audit dan gabungkan tes sebelum satu workflow; dokumentasi saja tidak boleh memicu Actions.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
