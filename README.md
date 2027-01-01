# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: `main`
- Branch implementasi M2: `m2/engine-player-foundation-20270101`
- Branch dokumentasi: `project-notes`
- Status: **M1 SELESAI; M2 AKTIF di branch terpisah dan belum digabung ke main.**

## Status repository — 2 Januari 2027

- `main` tetap berisi baseline source aplikasi M1; source M1 tidak diubah oleh pekerjaan M2.
- Pekerjaan M2 aktif berada di `m2/engine-player-foundation-20270101`. Source/test tree yang divalidasi Run #53 tersimpan pada `2b2c87e4eb12b31543f365f11bbec9661e2f3532`; commit berikutnya hanya menyinkronkan README dan tidak mengubah source aplikasi.
- `project-notes` adalah sumber status dan keputusan proyek. Setiap chat wajib membaca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch tersebut, lalu memeriksa HEAD aktual.
- Fondasi M2 yang sudah ada: bundle 32 aset runtime, `PrinterStage` Canvas, satu `PrintTimeline`/Ticker, `SyntheticPrintJob`, `PrinterEngineCanvas` dengan satu controller/timebase/Ticker, komposer `PrinterArtworkComposer`, satu bridge Media3 ExoPlayer, satu audio manager, font Roboto Variable dan Roboto Serif Variable, beserta tes terkait.
- Komposer menyiapkan raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Run #53 juga merender 15 preview adegan printer+kertas berukuran 1536×1624 dan satu contact sheet 1536×2707. Preview berisi data contoh yang ditandai, bukan data LIVE.
- **Actions Run #53** (ID `53171363760`, SHA pemicu `1c76e81c3cde6fbad6103f2888f7cfb4f9922516`) selesai SUCCESS: formatter, Flutter analyzer, dan seluruh **23 tes Flutter lulus**. Workflow menyimpan hasil format pada source/test tree `2b2c87e4eb12b31543f365f11bbec9661e2f3532`.
- Artifact visual Run #53: `pfp-m2-visual-previews-53`, artifact ID `18413843545`, ukuran 18.637.772 byte, berisi 15 PNG full-resolution, contact sheet, dan README. [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).
- Run #51 dan #52 sebelumnya gagal pada analyzer akibat kesalahan pada tes preview yang belum diaudit dengan teliti. Keduanya adalah kesalahan proses yang sudah diperbaiki sebelum Run #53; jangan mengulang run tersebut atau menganggapnya hasil validasi akhir.
- `BUILD_APK=false`; langkah build APK dilewati. **Tidak ada APK atau pengujian perangkat dari Run #53.**
- **Komposisi statis Run #53 telah DITERIMA pengguna pada 2 Januari 2027.** Penerimaan ini hanya untuk komposisi statis; gerakan, audio, dan performa perangkat belum dinilai.
- Arahan gerak M2 dibagi menjadi tiga task: Free/Gift Small, Gift Large+, dan Dedication. Untuk Task 1, lima scan foto sudah dikonfirmasi sebagai lintasan horizontal kiri-ke-kanan yang turun bertahap; nama ditulis dengan gerak sedikit tersendat; bingkai dicetak terakhir; return printhead ke standby wajib termasuk Task 1. Kertas/kartu bergerak bersama menuju curl, lalu kartu berhenti di kotak oranye muka curl (batas atas sekitar Y=1300) dengan kontur/perspektif realistis. Performa ringan adalah syarat mutlak. Setiap Actions run yang mengerjakan gerakan Task 1 wajib menghasilkan APK debug installable untuk uji HP. Rincian dan fakta kode tersimpan di [M2_MOTION_DESIGN.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md). Rancangan lengkap dan teknik final belum disetujui; jangan coding atau mengunci parameter sebelum persetujuan eksplisit pengguna.

## Aturan deliverable dan GitHub Actions

- Penilaian visual wajib memiliki PNG preview hasil render aktual pada run yang sama. Preview harus memperlihatkan konteks printer, kertas, dan artwork yang sedang dinilai.
- Penilaian gerakan/audio pada perangkat wajib memiliki APK debug installable dari run yang sama. **Khusus Task 1, setiap Actions run yang mengerjakan implementasi, perbaikan, atau validasi geraknya harus menghasilkan APK**, bukan test-only run. Jika visual ikut dinilai, run yang sama juga wajib menghasilkan PNG preview.
- Tes, formatter, analyzer, dan status CI lulus tidak menggantikan penilaian visual/perangkat dan tidak berarti desain diterima.
- Workflow M2 sudah memiliki langkah ekspor/unggah preview PNG. Sakelar APK tetap `BUILD_APK: 'false'`; aktifkan hanya saat tahap benar-benar membutuhkan APK uji perangkat, lalu kembalikan ke false setelahnya.
- Audit seluruh source, tes, import, dependency, workflow, dan output sebelum push. Gabungkan perubahan yang saling bergantung menjadi satu batch dan satu run yang memang diperlukan. Jangan gunakan Actions sebagai alat coba-coba atau formatter interaktif.
- Perubahan README saja dan perubahan pada branch `project-notes` tidak memerlukan workflow aplikasi.

## Core M1 yang sudah tersedia

- Satu konektor TikTok LIVE PirateTok 0.2.1 melalui adapter internal.
- Normalisasi Gift, Follow, Share, Like, Comment, dan Join.
- Satu `LiveSessionManager`, satu store SQLite, dan satu `GiftEventCoordinator`.
- SQLite schema version 4 dengan satu model `PrintJob` untuk Gift dan Free Activity.
- Free Join/Follow/Share/Comment memiliki klaim per penonton/per kategori/per sesi; Like memakai milestone setiap 100 total Like.
- Lima sakelar Free terpisah di UI Pengaturan, semuanya default OFF.
- Kapasitas antrean tersimpan: maksimum total 1.000 job, maksimum Free 800 job, dan cadangan Gift 200 job.
- Segmentasi logis PrintJob Free/Small ke T1–T6 dan Large+ standalone tersedia. Pemilihan layout sheet 50:50 dilakukan sekali saat lembar baru dibuka dan dikunci selama lembar itu aktif.

**Batas penting:** segmenter belum dijalankan oleh consumer produksi. Belum ada scheduler/dispatcher atau kontrol printer. `commonMsgIdVerified=false` wajib dipertahankan; Gift LIVE produksi tetap fail-closed dan auto-print tidak aktif.

## Keputusan visual dan mekanik yang tetap dijaga

- Free/Small T1–T6 V3, Large+ V2, Dedication V2, gambar latar resmi sebagai posisi awal, serta mekanisme v4 telah disetujui. Jangan mengubah geometri tanpa instruksi.
- Lingkungan printer, meja, dan rel tetap statis. Saat fase feed, kertas serta artwork yang sudah tercetak bergerak bersama menuju curl; empat komponen mekanik dinamis tetap crossbar, slider kiri, slider kanan, dan printhead.
- Peta mekanik yang berlaku: `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`; jangan menggunakan peta v1.
- Geometri, anchor, dan sambungan mekanik yang sudah disetujui tetap dipertahankan. Itu tidak menetapkan gerakan runtime.
- Semua lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, dan reveal runtime harus dirancang dari nol, dibahas, lalu disetujui pengguna sebelum coding. Jangan memakai angka atau lintasan dari APK/run/akun lama atau GIF studi sebagai parameter runtime.
- Video pendamping akan diimpor/dikelola pengguna melalui Pengaturan M4, bukan dibundel permanen. Saat M2, gunakan fixture sementara hanya untuk pengujian player dan keluarkan dari APK rilis.
- Suara printer harus natural dan sinkron dengan timeline gerakan. Sumber audio final belum tersedia; pemilihannya dilakukan bersama pekerjaan gerakan setelah fase nyata dirancang.

## Fokus pekerjaan berikutnya

1. Buka sesi khusus untuk rancangan Task 1 saja; jangan ulangi klarifikasi lima scan yang sudah dikonfirmasi.
2. Rancang gerakan foto, nama, bingkai, return printhead, feed kertas/kartu, dan posisi akhir curl sampai detailnya disetujui. Jangan mulai coding sebelum approval eksplisit Task 1.
3. Setiap run yang mengerjakan gerakan Task 1 wajib menghasilkan APK debug installable; sertakan PNG pada run yang sama bila visual turut dinilai. Task 2/3 tetap menunggu giliran dan tidak perlu dibuka pada sesi Task 1.

Jangan mengulang audit M1, pengadaan aset/font, fondasi engine M2, perbaikan Run #50, atau generator preview yang sudah terbukti pada Run #53 tanpa bukti perubahan yang memerlukannya. M2 tetap menggunakan satu jalur renderer/controller/Ticker/player/audio manager dan satu SyntheticPrintJob untuk pengujian; jangan masuk ke M3 (queue/consumer produksi) atau M4 (UI importer video) lebih awal.

## Aturan kesinambungan

- `CURRENT_STATE.md` di branch `project-notes` adalah snapshot status aktif.
- Sebelum bekerja, baca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch `project-notes`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
