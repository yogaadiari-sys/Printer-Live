# START_HERE — PFP Printer Android

## Sumber kebenaran

- Repository resmi: `https://github.com/yogaadiari-sys/Printer-Live`.
- `main`: source aplikasi M1. Jangan mengubah source aplikasi M1 atau menggabungkan implementasi M2 ke sana.
- `project-notes`: semua catatan proyek dan keputusan.
- Branch Run #71 yang harus dibekukan: `m2/task1-grid-canvas2d-clean-20270102`, HEAD terakhir `826884467a72cf627e6c5b4b949d2344aea39a4d`.
- Checkpoint pemulihan pre-Run #71: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. Ini berisi helper grid/tes Run #66 dan **bukan** baseline kosong. Audit sebelum reuse.
- Baseline pembanding sebelum helper grid: `40c493bc9db722150f525aff672908ae596ce8da`.
- Rencana pemulihan kanonis: [TASK1_RECOVERY_PLAN.md](TASK1_RECOVERY_PLAN.md).

## Urutan wajib untuk setiap chat baru

1. Periksa live branch list dan HEAD untuk `main`, `project-notes`, branch Run #71, checkpoint `d43810d`, serta branch arsip. Jangan menganggap SHA dokumentasi masih terbaru tanpa memeriksa GitHub.
2. Baca `README.md` pada `main`.
3. Baca `START_HERE.md`, `CURRENT_STATE.md`, dan `TASK1_RECOVERY_PLAN.md` pada `project-notes`.
4. Baca `TASK1_PAPER_GEOMETRY.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md`.
5. Baca `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, dan `MECHANISM_MAPPING_v2.json` bila menyentuh mekanisme.
6. Audit source, asset, test, workflow, Actions, dan artifact aktual sebelum mengubah apa pun. Catatan status bukan bukti bahwa fitur sudah terintegrasi.

## Status yang tidak boleh disalahartikan

- M1 selesai. M2 Task 1 Free/Gift Small sedang dikerjakan, tetapi Tahap 1 geometri **belum selesai dan belum diterima**.
- GitHub Actions Run #71 PASS secara teknis, tetapi hasil visualnya **ditolak/tidak diterima**. Lihat `CURRENT_STATE.md` dan `TASK1_RECOVERY_PLAN.md`.
- Branch `m2/task1-grid-canvas2d-clean-20270102` pada HEAD `8268844` berisi implementasi Run #71. Jangan menambal atau melanjutkannya.
- Branch pemulihan baru belum dibuat. Setelah audit read-only, rencana adalah membuat `m2/task1-paper-surface-rebuild-20270102` dari checkpoint `d43810d`, hanya jika audit helper grid membuktikan data terukurnya benar.
- `d43810d` sudah mengandung helper grid 15×11 dan tes diagnostik Run #66. Bila pengukuran helper tidak cocok dengan grid acuan, gunakan `40c493b` sebagai titik dasar pembanding dan rekonstruksi data yang benar.
- Branch `archive/rejected-m2-task1-attempt-20270102` dan `m2/engine-player-foundation-20270101` adalah percobaan terpisah yang lebih lama; jangan port solusi/geometry darinya.
- Run #71 tidak membangun APK; belum ada bukti performa pada HP.

## Batas scope dan metode yang sudah dipilih

- Task 1 geometri hanya dua tahap besar: (1) rekonstruksi grid dan permukaan kertas; (2) integrasi artwork statis Run #53 tanpa menggambar ulang.
- Metode implementasi terpilih: satu 2.5D textured mesh pada satu Flutter Canvas 2D, dengan deformasi titik mesh berdasarkan koordinat material. Bukan translasi seragam, bukan engine 3D, dan bukan physics penuh.
- Kertas harus terus masuk ke belakang printer dan tertutup body sampai hilang. Tidak boleh berbalik keluar di ujung grid.
- Pertahankan satu renderer, satu controller/timebase/Ticker. Cache texture; jangan decode/generate bitmap atau membuat alokasi mahal setiap frame.
- Layer environment/paper/front-lip dan occlusion harus benar-benar menyatu secara visual; clean plate harus berasal dari aset nyata dan diperiksa, bukan mengandalkan meja sintetis dari Run #71.
- Tahap geometri PNG-only. Jangan membangun APK atau mengaktifkan `[device-eval]`. Jangan klaim performa sebelum pengukuran di perangkat.
- Kerjakan satu batch koheren → audit statis lengkap → satu commit → satu Actions run. Tidak ada rangkaian micro-commit/Actions untuk memperbaiki kesalahan preflight.

## Keputusan produk yang tetap berlaku

- Jangan mengubah background resmi, template/layout yang diterima, artwork statis Run #53, serta geometri standby/anchor mekanisme v2.
- Kertas dan artwork bergerak bersama menuju belakang printer saat feed.
- Pengguna tidak perlu menentukan detail teknis implementasi; tentukan sendiri berdasarkan spesifikasi dan aset. Minta persetujuan hanya saat bukti PNG aktual siap dinilai.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.
- Perbarui `CURRENT_STATE.md` setelah source atau validasi mengubah status. Perubahan dokumentasi saja tidak membutuhkan GitHub Actions.
