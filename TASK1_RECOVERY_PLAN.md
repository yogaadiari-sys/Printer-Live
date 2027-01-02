# TASK 1 — Recovery Plan dan kelanjutan

Checkpoint: 2 Januari 2027. Repository live adalah sumber kebenaran; baca `START_HERE.md` terlebih dahulu.

## Branch dan checkpoint

- C aktif: `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`.
- Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. B/Run #71 tetap beku.

## Run #76–#78

- Run #76: mapping statis awal, 33 tests, tiga PNG; idle mapping selaras, unwrapped texture membawa shadow curl.
- Run #77 gagal analyzer; diperbaiki pada commit final.
- Run #78: formatter/analyzer lulus; 32 tests pass, 1 gagal; idle reconstruction MAE `25.504168175245514` (target <1.5). Preview tidak terunggah.
- Implementasi dua map cache sudah ada, tetapi hasil compositing belum terbukti cocok.

## Langkah pemulihan sekarang

**Checkpoint berikutnya: diagnosis pixel reconstruction, bukan lanjut feed/artwork.**

1. Jangan ulang audit 165 titik, Run #76, metode B atau Run #71. Baseline tetap immutable.
2. Isolasi UV/material sampling, alpha/coverage, base-only draw, illumination-only draw, dua-pass compositing dan paper mask. MAE 25.504 belum mengungkap komponen penyebab.
3. Ekspor preview base-only, illumination-only, composite, mask dan source dari `PrinterStagePainter` produksi via `Canvas(PictureRecorder)` dalam `test()` async biasa. Tambahkan nilai pixel sampel di area datar atas/tengah/bawah, transisi dan curl.
4. Pertahankan ambang pixel-difference. Jangan mengubah rumus sebelum penyebab selisih terisolasi.
5. Setelah idle match dan diterima, lanjutkan deformasi, curl shading, underside, feed dan body occlusion tanpa artwork. Tahap2/Run #53 dan gerakan cetak tetap terkunci.

Pemisahan Gaussian sigma 5 saat ini adalah hipotesis frekuensi gambar, bukan pengukuran albedo. Satu foto tidak memisahkan reflectance dan illumination secara unik.



## Dua tahap produk

- Tahap 1: material/geometri kertas, idle reconstruction, flat→transition→curl→underside, feed, lighting/shading dan occlusion. Dibuktikan PNG runtime tanpa artwork.
- Tahap 2: integrasi artwork Run #53 di ruang material kertas tanpa pre-projection ke artboard atau redraw.
- Print motion baru dimulai setelah dua tahap diterima.
- Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya tertutup progresif di balik body. Tidak ada curl balik keluar.

## Aturan teknis dan validasi

Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline, cache asset. Hindari decode/komposisi bitmap besar setiap frame, engine 3D/physics, renderer/ticker kedua dan efek mahal.
Tes preview harus `test()` async biasa serta memanggil `PrinterStagePainter` langsung di `Canvas(PictureRecorder)`; jangan memakai `testWidgets`, `tester.runAsync`, `pump`, atau `RenderRepaintBoundary.toImage` untuk PNG. Widget tests hanya untuk lifecycle/UI.
Sebelum push: preflight formatter, analyzer, seluruh tes, asset manifest/archive, workflow dan preview. Satu batch → satu commit → satu Actions. PNG-only, `BUILD_APK=false`, tanpa `[device-eval]`. CI bukan penerimaan visual.
