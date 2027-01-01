# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: `main`
- Branch implementasi M2: `m2/engine-player-foundation-20270101`
- Branch dokumentasi: `project-notes`
- Status: **M1 SELESAI; M2 AKTIF pada branch kerja terpisah dan belum digabung ke main.**

## Status repository terbaru — 1 Januari 2027

- `main` tetap baseline aplikasi M1 pada snapshot `953b2aeb3d39ddf4deb386b5b65958fe7594072d`. Implementasi M2 berada di branch `m2/engine-player-foundation-20270101` pada snapshot `ccf5c3f6137c189b0d9a7c51916e37564ef6b243`; M2 belum digabung ke `main`. Periksa ulang seluruh HEAD dan hubungan branch sebelum bekerja.
- Branch dokumentasi `project-notes` adalah sumber status dan keputusan proyek. Baca `START_HERE.md`, `CURRENT_STATE.md`, `SPEC.md`, dan `DECISION_LOG.md` dari branch itu di awal setiap chat.
- M1 selesai. Core LIVE/PrintJob, aturan kapasitas, segmentasi, pengaturan Free, dan gate produksi tetap di `main`. `commonMsgIdVerified=false` wajib dipertahankan; Gift LIVE produksi dan auto-print belum aktif.
- Fondasi M2 mencakup bundle aset runtime 32 file, panggung printer, timeline dan satu Ticker, SyntheticPrintJob, satu bridge Media3 ExoPlayer, satu pengelola audio, fixture H.264 debug-only, serta Roboto Variable dan Roboto Serif Variable berlisensi.
- `PrinterEngineCanvas` menghubungkan satu `SingleTickerPrintController`/timebase/Ticker dengan satu `PrinterStage` Canvas. Komposer `PrinterArtworkComposer` sudah ada dan menyiapkan raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Ini komposisi statis yang disiapkan sebelum animasi; reveal dan gerak runtime produksi belum dibuat.
- **Run #50 (ID `53167372074`, SHA `ccf5c3f6137c189b0d9a7c51916e37564ef6b243`) FAILURE:** formatter PASS, Flutter analyzer PASS, tes 19 PASS / 3 FAIL. Dua fixture nama contoh tidak muat dalam dua baris pada minimum layout 66 px (Free/Small) dan 68 px (Large+), sehingga komposer menolak dengan benar. Satu tes integrasi Canvas timeout setelah 10 menit; penyebab belum diketahui. Build/upload dilewati, 0 artifact; tidak ada PNG preview atau APK.
- Karena Run #50 tidak menghasilkan preview, komposisi belum diterima secara visual. Bobot/axis font final juga belum dikunci.
- Semua lintasan, fase, speed, acceleration, durasi, jeda, travel, dan batas gerak harus dirancang dari nol dan memperoleh persetujuan eksplisit pengguna sebelum implementasi.

## Aturan deliverable penilaian dan GitHub Actions

- **Penilaian visual → preview PNG wajib dari run yang sama.** Preview harus merupakan render aktual dari source/aset/layout yang diuji. Untuk penempatan artwork, tampilkan printer utuh beserta kertas dan artwork di posisi sebenarnya; raster transparan saja bukan preview memadai. Sertakan variasi relevan dari batch.
- **Penilaian gerakan atau audio pada perangkat → APK debug wajib dari run yang sama.** APK harus installable dan memiliki jalur uji untuk gerak/audio yang dinilai. GIF/MP4 rekaman gerak aktual hanya bukti tambahan, bukan pengganti APK.
- Bila visual dan gerakan/audio sama-sama dinilai, run yang sama wajib menghasilkan PNG preview dan APK. Semua artifact berasal dari SHA source yang sama, diunggah, diperiksa, dan diberikan melalui tautan unduhan langsung.
- Tes, formatter, analyzer, atau status CI sukses tidak menggantikan preview/APK dan tidak berarti pengguna telah menerima kualitas visual/gerakan/audio.
- Workflow M2 saat snapshot ini memakai `BUILD_APK: 'false'` dan belum mempunyai langkah ekspor PNG preview. Siapkan serta audit generator preview di workflow sebelum run penilaian visual berikutnya. Jangan menjalankan test-only run bila batch itu memang memerlukan preview.
- Bila APK dibutuhkan, ubah `BUILD_APK` menjadi `'true'` pada branch kerja lalu push agar validasi dan build/upload terjadi pada workflow yang sama. Setelah selesai, kembalikan ke `'false'`. Artifact APK retensi 7 hari.
- Hemat Actions: gabungkan perubahan saling terkait dalam satu batch/run; jangan build APK untuk setiap edit kecil. Dokumentasi saja tidak memerlukan workflow aplikasi.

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

## Fokus pekerjaan berikutnya

1. Audit penyebab tiga kegagalan Run #50. Ganti fixture displayName yang tidak realistis dengan isi yang muat pada dua baris tanpa menurunkan ukuran minimum font; pertahankan tes negatif yang memastikan teks yang mustahil muat ditolak tanpa overlap.
2. Diagnosis timeout tes integrasi Canvas melalui lifecycle widget/Ticker, operasi async komposer, dan test harness. Jangan menambah timeout atau mengubah pump secara spekulatif.
3. Siapkan ekspor preview PNG aktual ke workflow/run gabungan: latar printer/kertas resmi + PrinterStage + artwork komposisi aktual. Sertakan variasi Free/Small T1–T6, Large+ 04–09, dan Dedication 10–12 yang relevan, dengan data fixture yang ditandai. Ini preview statis, bukan animasi mekanisme.
4. Satukan perbaikan test dan generator/ekspor preview dalam satu batch, audit penuh, lalu satu run. Run penilaian komposisi harus mengunggah preview PNG yang bisa diunduh. APK tidak dibutuhkan untuk penilaian komposisi statis saja.
5. Setelah komposisi diterima secara visual, rancang gerak runtime dari nol dan konsultasikan untuk persetujuan eksplisit sebelum implementasi. Bila gerakan/audio perlu dinilai di HP, run yang sama wajib menghasilkan APK debug installable; sertakan PNG preview pula bila visual turut dinilai.

Lihat `CURRENT_STATE.md` dan bagian terbaru `DECISION_LOG.md` pada branch `project-notes` untuk checkpoint, hasil validasi, dan langkah lanjutan. Jangan mengulang audit M1, pengadaan font, atau fondasi M2 yang sudah tersimpan. Tidak perlu menunggu video/audio final, queue M3, atau UI importer M4. Satu SyntheticPrintJob tetap menjadi alat uji M2.

## Aturan kesinambungan

- Template prompt lengkap untuk chat baru/terputus tersedia di `START_HERE.md`; gunakan aturan dan prompt terbaru dari branch `project-notes`, bukan status lama yang tersimpan di chat.

- `CURRENT_STATE.md` di branch `project-notes` adalah snapshot status aktif.
- Sebelum bekerja, baca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch `project-notes`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Efisiensi GitHub Actions adalah syarat mutlak. Audit dan gabungkan tes sebelum satu workflow; dokumentasi saja tidak boleh memicu Actions.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
