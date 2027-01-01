# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi: `main`
- Branch dokumentasi: `project-notes`
- Status: **M1 SELESAI pada 1 Januari 2027; audit awal M2 selesai, implementasi source M2 berikutnya.**

## Status terbaru

Fondasi Flutter/Android sudah berhasil divalidasi pada GitHub Actions [run #41](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53125584286).

- Commit yang diuji: `bbc654a9554a3b81b471c097cf1078c225d26b9a`.
- Commit `main` setelah sinkronisasi otomatis scaffold Android dan formatting: `9a0324e7d5fd4f84fbb92a06e52444bad531fd3f`.
- 96 tes package utama, 8 tes PirateTok, dan 4 tes Flutter lulus.
- Formatter dan seluruh analyzer lulus.
- `flutter build apk --debug` sukses.
- Workflow menyimpan scaffold Android dan `app/pubspec.lock` ke `main`.
- Workflow tidak mengunggah APK sebagai artifact. Build tersebut membuktikan kompilasi, bukan pengujian pada HP.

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

**M2 — satu batch mesin cetak dan multimedia setelah audit awal.** Audit source/aset, checksum artwork, koordinat V3, mapping mekanisme v2, dependency dan kondisi tes telah selesai. Implementasi berikutnya harus mempertahankan satu Canvas renderer/timebase/ticker, satu player native Media3, satu audio manager, tanpa queue/consumer M3 atau UI impor M4. Lihat CURRENT_STATE/DECISION_LOG pada branch project-notes untuk temuan terperinci.

M2 membangun satu Canvas renderer, satu controller/timebase, satu ticker, satu player video, dan satu audio manager. Uji menggunakan satu PrintJob contoh dan fixture video sementara yang tidak ikut APK rilis; tidak menunggu queue M3 atau UI impor M4. Suara printer natural dipilih dan disinkronkan setelah fase gerakan nyata tersedia. Jangan membuat queue/consumer produksi (M3), importer video pengguna (M4), engine paralel, atau auto-print.

M1 selesai pada 1 Januari 2027. Pengguna video sendiri melalui Pengaturan M4; standar impor sudah disetujui dan file video/audio final tidak menjadi syarat mulai M2.

## Aturan kesinambungan

- `CURRENT_STATE.md` di branch `project-notes` adalah snapshot status aktif.
- Sebelum bekerja, baca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch `project-notes`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Efisiensi GitHub Actions adalah syarat mutlak. Audit dan gabungkan tes sebelum satu workflow; dokumentasi saja tidak boleh memicu Actions.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
