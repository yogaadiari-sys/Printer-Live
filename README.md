# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Checkpoint 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Pendekatan C (paper-surface-first) aktif; Tahap 1 belum diterima dan Tahap 2 belum dimulai.

## Sumber kebenaran dan branch

- `main`: source aplikasi M1; README ini adalah status proyek, bukan perubahan source M1.
- `project-notes`: spesifikasi, keputusan, status dan panduan handoff.
- Baseline bersih immutable: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, branch `m2/task1-paper-surface-rebuild-20270102`.
- Pendekatan B `m2/task1-approach-b-artwork-mesh-20270102` dihentikan pada `dd8b0d2`; jangan dilanjutkan/port.
- Pendekatan C aktif: `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`.
- Run #71 `m2/task1-grid-canvas2d-clean-20270102`, HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d`, ditolak visual dan dibekukan.

Baca sebelum melanjutkan chat:
- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md)
- [TASK1_APPROACH_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_APPROACH_EXPERIMENTS.md)
- [TASK1_RECOVERY_PLAN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md)
- [TASK1_PAPER_GEOMETRY](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)

## Validasi Run #76–#78

Run #76 membuktikan mapping idle awal, bukan penerimaan Tahap 1. Unwrapped texture masih membawa shadow curl.

- Run #77 gagal analyzer dan diperbaiki dalam source commit final.
- Run #78: formatter/analyzer lulus; 32 tests pass, 1 idle reconstruction fail. MAE aktual `25.504168175245514` versus target <1.5.
- Artifact Run #78 tidak diunggah karena tes gagal; belum ada rekonstruksi idle yang dapat diterima.
- C HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`. Implementasi dua map cache (base residual + illumination) masih dalam diagnosis; midpoint encoding bukan albedo fisik.
- Baseline `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` tidak berubah. APK tidak dibuat.

[Run #76](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53282350372) · [Run #77](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53287835704) · [Run #78](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53288015232).

## Pekerjaan berikutnya

**Checkpoint berikutnya: diagnosis pixel reconstruction, bukan lanjut feed/artwork.**

1. Jangan ulang audit 165 titik, Run #76, metode B atau Run #71. Baseline tetap immutable.
2. Isolasi UV/material sampling, alpha/coverage, base-only draw, illumination-only draw, dua-pass compositing dan paper mask. MAE 25.504 belum mengungkap komponen penyebab.
3. Ekspor preview base-only, illumination-only, composite, mask dan source dari `PrinterStagePainter` produksi via `Canvas(PictureRecorder)` dalam `test()` async biasa. Tambahkan nilai pixel sampel di area datar atas/tengah/bawah, transisi dan curl.
4. Pertahankan ambang pixel-difference. Jangan mengubah rumus sebelum penyebab selisih terisolasi.
5. Setelah idle match dan diterima, lanjutkan deformasi, curl shading, underside, feed dan body occlusion tanpa artwork. Tahap2/Run #53 dan gerakan cetak tetap terkunci.

Pemisahan Gaussian sigma 5 saat ini adalah hipotesis frekuensi gambar, bukan pengukuran albedo. Satu foto tidak memisahkan reflectance dan illumination secara unik.

## Aturan kerja

- Setiap metode eksperimen dibuat langsung dari baseline `d43810d`; jangan menambal branch metode yang gagal.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline render, cache aset; tidak ada decode/komposisi bitmap besar per frame.
- Tes preview/komposisi/geometri menggunakan `test()` async biasa dan painter produksi melalui `Canvas(PictureRecorder)`. Jangan `testWidgets` atau `tester.runAsync` untuk ekspor PNG.
- Dua tahap geometri PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. CI lulus bukan persetujuan visual atau bukti performa perangkat.
- Pertahankan background resmi, komposisi Run #53, layout T1–T6 V3, Large+ V2, Dedication V2 serta mekanisme/anchor v2.
- Setelah semua slot satu lembar selesai, printhead kembali standby lalu satu feed. Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya tertutup progresif sampai masuk ke balik body. Tidak ada curl balik keluar.
- Gerakan mencetak baru dimulai setelah Tahap 1 dan 2 diterima.
