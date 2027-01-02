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

### Pekerjaan eksperimen berikutnya

1. Analisis piksel background resmi dan `paper-material-unwrapped.png`. Identifikasi patch kertas datar yang minim curl/shadow; ukur warna dan grain.
2. Uji representativitas patch. Jangan crop/tile tanpa mengecek repetisi, variasi warna dan grain.
3. Pisahkan base texture dari low-frequency illumination/shadow field. Satu foto tidak mengungkap albedo/illumination secara unik; nyatakan asumsi dan uji.
4. Render idle kembali dari base + lighting/shadow map melalui mesh yang sama; bandingkan dengan sumber pada mask kertas (visual dan metrik pixel-difference).
5. Setelah idle match, lanjutkan deformasi/shading flat→transition→curl→underside, feed dan body occlusion menggunakan marker/grid diagnostik tanpa artwork.
6. Jika feed membuka area meja yang sebelumnya tertutup, jangan mengarang meja; buktikan kebutuhan backing layer dari aset asli.
7. PNG harus dibuat oleh painter runtime aktual dan diperiksa satu per satu.

### Tahap 2 — belum boleh dimulai

Setelah Tahap 1 diterima, tempatkan artwork Run #53 pada koordinat material kertas yang sama. Jangan pre-project artwork ke artboard lalu deformasi kedua kali. Artwork dan tekstur kertas memakai surface mapping yang sama; desain tidak di-redraw.

## Tes, performa dan Actions

- Ekspor preview/geometri menggunakan `test()` async biasa dan `PrinterStagePainter` produksi pada `Canvas(PictureRecorder)`.
- Jangan gunakan `testWidgets`, `tester.runAsync` atau `RenderRepaintBoundary.toImage` untuk PNG; pola itu berulang kali macet/timeout.
- Satu Canvas, satu controller/timebase/Ticker, satu pipeline; cache semua image/texture. Tidak ada decode atau komposisi bitmap per frame.
- Preflight formatter/analyzer/tests/assets/workflow sebelum push. Satu batch, satu commit, satu Actions validation.
- PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. CI bukan penerimaan visual/performa.
