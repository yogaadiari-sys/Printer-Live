# CURRENT_STATE — PFP Printer Android

## Status utama

- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- Pendekatan C paper-surface-first aktif. Tahap 1 belum selesai/diterima; Tahap 2 belum dimulai.
- Branch `m2/task1-approach-c-paper-surface-first-20270102` HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`; parent `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- Baseline immutable `m2/task1-paper-surface-rebuild-20270102` tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`; tidak diubah.
- B dan Run #71 tetap dihentikan/dibekukan; jangan port atau ulangi.

## Source C yang tersedia

- Grid 15×11/165 titik, mapping unwrap/projection, material-local coords dan satu mesh sama dipertahankan.
- Background resmi tidak diedit.
- `prepareMaterialTextures` membuat dua map cache: base high-frequency residual dan low-frequency illumination; Gaussian sigma 5, encoding midpoint `[220,210,190]` hanya headroom, bukan albedo.
- `PrinterStageImages` menyimpan dua image/shader cache; `PrinterStagePainter` menggambar dua pass dengan mesh sama. Tidak ada feed/artwork/animasi baru.
- Model split adalah dekomposisi frekuensi visual, bukan pemulihan reflectance/albedo fisik dari satu foto.

## Validasi Actions

- Run #77 ID `53287835704` pada commit percobaan gagal di analyzer; lokasi ColorFilter dan dua null assertion diperbaiki pada commit final.
- Run #78 ID `53288015232` pada SHA final: formatter SUCCESS, analyzer SUCCESS (No issues found), dependency resolution SUCCESS; Flutter test 32 passed / 1 failed.
- Tes `reconstructs idle paper from separate base and illumination maps` mencatat MAE RGB `25.504168175245514` (batas <1.5). Rekonstruksi idle BELUM cocok; threshold tidak boleh diturunkan.
- Preview dibuat di runner sebelum assertion, tetapi upload artifact dilewati karena job gagal. Tidak ada PNG Run #78 yang dapat diperiksa.
- APK tidak dibuat (`BUILD_APK=false`); tanpa `[device-eval]`.

## Langkah berikutnya

**Checkpoint berikutnya: diagnosis pixel reconstruction, bukan lanjut feed/artwork.**

1. Jangan ulang audit 165 titik, Run #76, metode B atau Run #71. Baseline tetap immutable.
2. Isolasi UV/material sampling, alpha/coverage, base-only draw, illumination-only draw, dua-pass compositing dan paper mask. MAE 25.504 belum mengungkap komponen penyebab.
3. Ekspor preview base-only, illumination-only, composite, mask dan source dari `PrinterStagePainter` produksi via `Canvas(PictureRecorder)` dalam `test()` async biasa. Tambahkan nilai pixel sampel di area datar atas/tengah/bawah, transisi dan curl.
4. Pertahankan ambang pixel-difference. Jangan mengubah rumus sebelum penyebab selisih terisolasi.
5. Setelah idle match dan diterima, lanjutkan deformasi, curl shading, underside, feed dan body occlusion tanpa artwork. Tahap2/Run #53 dan gerakan cetak tetap terkunci.

Pemisahan Gaussian sigma 5 saat ini adalah hipotesis frekuensi gambar, bukan pengukuran albedo. Satu foto tidak memisahkan reflectance dan illumination secara unik.

## Aturan tes, CI dan performa

- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline; cache texture/shader. Tidak ada decode/komposisi bitmap per frame.
- Preview: `test()` async biasa dan painter produksi via `Canvas(PictureRecorder)`. Hindari `testWidgets`, `tester.runAsync`, `pump` dan `RenderRepaintBoundary.toImage`.
- PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. CI SUCCESS bukan penerimaan visual/performa perangkat.
- Setelah diagnosis, satu batch koheren, audit teknis dan satu validasi; jangan micro-commit.

## Perilaku produk

Kartu terakhir tetap terlihat pada muka curl di kotak oranye (batas atas sekitar Y=1300); kartu sebelumnya tertutup progresif ke balik body. Tidak ada curl balik keluar. Pertahankan background resmi, Run #53, layout T1–T6 V3, Large+ V2, Dedication V2 dan mekanisme v2.