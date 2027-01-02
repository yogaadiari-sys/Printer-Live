# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Run #71 lulus CI tetapi hasil visual ditolak. Task 1 geometri Tahap 1 belum selesai/diterima; Tahap 2 dan gerakan mencetak belum dimulai.

## Sumber kebenaran dan branch

- main: source aplikasi M1. Pembaruan README ini dokumentasi saja; source M1 tidak berubah.
- project-notes: seluruh spesifikasi, keputusan, status, dan instruksi kerja.
- Branch Run #71 m2/task1-grid-canvas2d-clean-20270102 tetap dibekukan pada HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d. Jangan menambal atau melanjutkan.
- Baseline pemulihan d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 sudah diaudit; helper grid 15×11 dengan 165 titik sesuai referensi.
- Branch baseline bersih m2/task1-paper-surface-rebuild-20270102 menunjuk ke d43810d dan tidak boleh menerima commit eksperimen.
- Branch eksperimen B m2/task1-approach-b-artwork-mesh-20270102 dibuat langsung dari d43810d. Source branch ini belum diubah.
- Baseline pembanding sebelum helper grid: 40c493bc9db722150f525aff672908ae596ce8da.

Untuk chat baru, ikuti START_HERE dan CURRENT_STATE di branch project-notes:
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md
https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md

## Perilaku feed/kartu yang benar

Setelah seluruh slot satu lembar selesai dicetak, printhead/rakitan kembali standby lalu satu feed berlangsung. **Kartu terakhir yang dicetak tetap terlihat dan berhenti di muka curl dalam kotak oranye**, dengan batas atas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakangnya masuk ke balik body, tertutup progresif, lalu menghilang. Jangan membuat seluruh lembar atau kartu terakhir ikut hilang.

## Pendekatan B yang sedang diuji

Pendekatan B memetakan satu raster artwork transparan dengan satu 2.5D textured mesh di dalam Canvas 2D, sementara background resmi tetap utuh dan statis. Ini eksperimen, bukan metode final yang sudah diterima. Pendekatan ini tidak memerlukan clean plate dan tidak boleh mengedit atau membuat ulang gambar statis.

Jika B gagal, branch B dipertahankan sebagai rekam jejak dan pendekatan berikutnya dibuat dari SHA baseline d43810d, bukan dari branch gagal. Detail lengkap ada di TASK1_APPROACH_EXPERIMENTS.md dan TASK1_RECOVERY_PLAN.md.

## Dua tahap geometri

1. Tahap 1: grid, mapping permukaan/curl, raster artwork diagnostik, kontinuitas, perspektif, dan occlusion. PNG berasal dari painter runtime aktual.
2. Tahap 2: integrasi artwork statis Run #53 tanpa menggambar ulang desain; hanya setelah Tahap 1 diterima.

Gerakan mencetak baru dimulai setelah kedua tahap diterima. Kedua tahap PNG-only, BUILD_APK=false, tanpa [device-eval].

## Performa dan batas proyek

- Satu Canvas renderer, satu controller/timebase/Ticker, satu jalur render; cache image/raster sebelum animasi.
- Tidak menambah engine 3D, physics penuh, renderer/controller/Ticker kedua, atau bitmap baru setiap frame.
- Jangan klaim performa APK ringan/lancar sebelum pengukuran nyata pada perangkat sasaran.
- Pertahankan komposisi statis Run #53, layout T1–T6 V3, Gift Large+ V2, Dedication V2, background resmi, dan mekanisme/anchor v2.
- commonMsgIdVerified=false; Gift LIVE produksi dan auto-print tetap fail-closed.
- Task 2/3, M3, M4 bukan cakupan aktif.

## Dokumen proyek

- START_HERE: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md
- CURRENT_STATE: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md
- TASK1_RECOVERY_PLAN: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md
- TASK1_APPROACH_EXPERIMENTS: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_APPROACH_EXPERIMENTS.md
- SPEC: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md
- DECISION_LOG: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md
- TASK1_PAPER_GEOMETRY: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md
- M2_MOTION_DESIGN: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md
- MECHANISM_MAPPING: https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md
