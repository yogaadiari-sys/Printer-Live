# TASK1_APPROACH_EXPERIMENTS — Isolasi metode Task 1

Setiap metode geometri diuji pada branch terpisah yang dibuat langsung dari baseline yang sama.

## Baseline immutable

- SHA `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Branch `m2/task1-paper-surface-rebuild-20270102`; jangan commit eksperimen di sini.
- Berisi helper grid 15×11/165 titik dan tes Run #66. Seluruh titik sudah dicocokkan terhadap persilangan garis pada referensi. Data ukur dipertahankan; translasi grid seragam bukan deformasi final.
- Baseline pembanding sebelum helper grid: `40c493bc9db722150f525aff672908ae596ce8da`.

## Daftar metode

| Metode | Branch | Base | Status |
|---|---|---|---|
| Run #71 — grid ditranslasi seragam | `m2/task1-grid-canvas2d-clean-20270102` | Riwayat sendiri | Ditolak visual; freeze. |
| B — mesh pada artwork pre-projected | `m2/task1-approach-b-artwork-mesh-20270102` | `d43810d` | Dihentikan/superseded pada `dd8b0d2`; Actions gagal analyzer. Jangan port. |
| C — paper-surface-first | `m2/task1-approach-c-paper-surface-first-20270102` | `d43810d` | Aktif; HEAD `fd22b43`; Run #76 sukses. Belum diterima sebagai geometri final. |
| D — metode alternatif | Belum dibuat | Harus `d43810d` | Hanya jika C terbukti gagal. |

## Aturan branch

1. Metode baru dibuat langsung dari SHA `d43810d`, bukan dari branch eksperimen lain.
2. Jika gagal, bekukan branch sebagai rekam jejak. Jangan mengubah branch gagal menjadi metode berbeda.
3. Hanya kode yang lolos audit teknis dan diterima visual yang boleh dipertimbangkan untuk integrasi.
4. Jangan mengubah baseline, main/M1, Run #71, branch B atau arsip.

## C — paper-surface-first (aktif)

### Sudah dibuat

- Koordinat layar memakai grid ukur 15×11/165 titik.
- Koordinat material lokal 1536×1187 dipisah dari koordinat layar.
- Background resmi di-unwrap satu kali menjadi material texture lokal.
- Mesh unwrap/projection, vertices, shader dan boundary dipakai ulang/cache; satu `PrinterStagePainter` Canvas.
- Run #76: formatter/analyzer/33 tests lulus; tiga PNG runtime diekspor.

### Belum selesai

- Base paper appearance/albedo masih bercampur dengan pencahayaan dan shadow foto.
- Idle reconstruction berbasis base texture + shading terpisah belum dilakukan.
- Feed/deformasi dinamis, perubahan lighting saat curl, underside dinamis, body occlusion dan posisi akhir belum diuji.
- Tahap 1 belum diterima. Artwork belum masuk ke jalur C.

### Hasil percobaan split frekuensi / Run #77–#78

- Source final: `bba886f0ffc79fade9f739878683cbf21aad5a29`, parent `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- Metode: unwrap official pixels, Gaussian low-pass sigma 5, low-frequency illumination map dan base high-frequency residual normalized using `[220,210,190]` storage headroom. Bukan albedo fisik.
- Dua image/shader dicache saat load, memakai mesh C yang sama. Tidak ada pemrosesan bitmap per frame.
- - Run #77 ID `53287835704` pada commit percobaan gagal di analyzer; lokasi ColorFilter dan dua null assertion diperbaiki pada commit final.
- Run #78 ID `53288015232` pada SHA final: formatter SUCCESS, analyzer SUCCESS (No issues found), dependency resolution SUCCESS; Flutter test 32 passed / 1 failed.
- Tes `reconstructs idle paper from separate base and illumination maps` mencatat MAE RGB `25.504168175245514` (batas <1.5). Rekonstruksi idle BELUM cocok; threshold tidak boleh diturunkan.
- Preview dibuat di runner sebelum assertion, tetapi upload artifact dilewati karena job gagal. Tidak ada PNG Run #78 yang dapat diperiksa.
- APK tidak dibuat (`BUILD_APK=false`); tanpa `[device-eval]`.

### Pekerjaan eksperimen berikutnya

**Checkpoint berikutnya: diagnosis pixel reconstruction, bukan lanjut feed/artwork.**

1. Jangan ulang audit 165 titik, Run #76, metode B atau Run #71. Baseline tetap immutable.
2. Isolasi UV/material sampling, alpha/coverage, base-only draw, illumination-only draw, dua-pass compositing dan paper mask. MAE 25.504 belum mengungkap komponen penyebab.
3. Ekspor preview base-only, illumination-only, composite, mask dan source dari `PrinterStagePainter` produksi via `Canvas(PictureRecorder)` dalam `test()` async biasa. Tambahkan nilai pixel sampel di area datar atas/tengah/bawah, transisi dan curl.
4. Pertahankan ambang pixel-difference. Jangan mengubah rumus sebelum penyebab selisih terisolasi.
5. Setelah idle match dan diterima, lanjutkan deformasi, curl shading, underside, feed dan body occlusion tanpa artwork. Tahap2/Run #53 dan gerakan cetak tetap terkunci.

Pemisahan Gaussian sigma 5 saat ini adalah hipotesis frekuensi gambar, bukan pengukuran albedo. Satu foto tidak memisahkan reflectance dan illumination secara unik.

### Tahap 2 — belum boleh dimulai

Setelah Tahap 1 diterima, tempatkan artwork Run #53 pada koordinat material kertas yang sama. Jangan pre-project artwork ke artboard lalu deformasi kedua kali. Artwork dan tekstur kertas memakai surface mapping yang sama; desain tidak di-redraw.

## Tes, performa dan Actions

- Ekspor preview/geometri menggunakan `test()` async biasa dan `PrinterStagePainter` produksi pada `Canvas(PictureRecorder)`.
- Jangan gunakan `testWidgets`, `tester.runAsync` atau `RenderRepaintBoundary.toImage` untuk PNG; pola itu berulang kali macet/timeout.
- Satu Canvas, satu controller/timebase/Ticker, satu pipeline; cache semua image/texture. Tidak ada decode atau komposisi bitmap per frame.
- Preflight formatter/analyzer/tests/assets/workflow sebelum push. Satu batch, satu commit, satu Actions validation.
- PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. CI bukan penerimaan visual/performa.
