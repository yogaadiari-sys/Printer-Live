# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: \`main\`
- Branch implementasi M2: \`m2/engine-player-foundation-20270101\`
- Branch dokumentasi: \`project-notes\`
- Status: **M1 selesai; M2 aktif dan terpisah dari main.**

## Status M2 — 2 Januari 2027

Task 1 sedang dibangun ulang dari baseline bersih:

- Baseline kode: \`40c493bc9db722150f525aff672908ae596ce8da\`.
- Referensi tampilan statis yang diterima: Actions Run #53, source \`1c76e81c3cde6fbad6103f2888f7cfb4f9922516\`. Persetujuan ini hanya untuk tampilan statis, bukan gerakan.
- Percobaan Task 1 sebelumnya dan Run #63 ditolak pengguna sebagai pendekatan tambal sulam. Riwayatnya disimpan pada branch arsip \`archive/rejected-m2-task1-attempt-20270102\`, bukan dipakai sebagai baseline.
- Perbaikan lifecycle callback awal engine dari evaluasi Run #58 dipertahankan, bersama tes regresinya. Callback fase awal ditunda sampai sesudah frame pertama agar tidak memicu \`setState\` saat ancestor masih membangun; controller dan Ticker tetap satu.
- Cakupan sekarang hanya geometri permukaan kertas Task 1. Tidak ada implementasi gerak cetak, feed runtime, atau simulasi curl 3D pada tahap ini.

## Peta permukaan kertas

Model baru memakai gambar grid referensi \`15093.webp\` dari Library pengguna, pada ruang koordinat 1536×1536. Garis kontrol yang terukur:

| Y | Batas kiri X | Batas kanan X | Zona |
|---:|---:|---:|---|
| 220 | 290 | 1246 | tepi atas bidang datar |
| 500 | 221 | 1314 | bidang datar |
| 700 | 176 | 1359 | bidang datar |
| 900 | 131 | 1404 | bidang datar |
| 1100 | 86 | 1449 | bidang datar |
| 1220 | 64 | 1471 | awal transisi curl |
| 1300 | 45 | 1489 | awal muka curl |
| 1436 | 70 | 1463 | batas bawah muka curl |

Source model: \`app/lib/engine/printer_paper_surface_geometry.dart\`.

- Tiap titik memakai koordinat material \`u\` dan \`y\`; pemetaan artwork dan kertas menggunakan fungsi yang sama.
- Interpolasi hanya terjadi antara baris ukur bersebelahan; baris kontrol tidak diganti dengan angka perkiraan.
- Zona datar, transisi, dan muka curl dibedakan. Batas ini adalah peta visual 2D, bukan pengukuran radius fisik.
- PNG diagnostik dihasilkan oleh tes Flutter pada \`app/build/visual-previews/task1-geometry/task1-paper-surface-grid.png\`.
- Tahap ini belum memisahkan latar printer dari kertas, belum membuat seam/new-sheet continuation, dan belum menerapkan deformasi artwork atau curl. Itu tidak boleh diklaim selesai sebelum implementasi serta PNG-nya diperiksa.

## Fondasi yang dipertahankan

Baseline bersih mempertahankan fondasi M2: \`PrinterStage\` Canvas, \`PrinterEngineCanvas\`, satu \`SingleTickerPrintController\`/Ticker, \`PrintTimeline\`, \`SyntheticPrintJob\`, \`PrinterArtworkComposer\`, satu Media3 ExoPlayer bridge, dan satu audio manager. Geometri standby serta anchor mekanisme mengikuti mapping v2 yang disetujui. Layout T1–T6 V3, Large+ V2, dan Dedication V2 tidak diubah. \`main\` tidak disentuh.

## GitHub Actions dan APK

- Push M2 memakai workflow \`.github/workflows/dart-core-validation.yml\`: formatter, analyzer, seluruh tes Flutter, pemeriksaan committed source SHA, dan PNG.
- \`VALIDATED_SOURCE_SHA\` harus menjadi source SHA yang benar-benar diuji dan dipakai untuk preview.
- Geometri-first adalah **PNG-only**. Tidak ada APK pada tahap ini.
- APK debug hanya opt-in dengan \`[device-eval]\` ketika pengguna siap menguji gerakan aktual di perangkat. APK dan PNG pada gate itu harus berasal dari source SHA yang sama.
- Jangan menjalankan Actions untuk perubahan dokumentasi saja, eksperimen parsial, atau sebelum seluruh batch source dan tes diaudit.
- Satu batch yang siap harus divalidasi dalam satu run. Jangan mendorong commit format/perbaikan kecil berturut-turut untuk menemukan error yang seharusnya ditemukan sebelum run.

## Yang tetap di luar cakupan

Task 2 Gift Large+, Task 3 Dedication, M3 queue/consumer produksi, M4 video importer, dan integrasi LIVE tidak disentuh. \`commonMsgIdVerified=false\` tetap wajib; Gift LIVE produksi dan auto-print tetap nonaktif.
