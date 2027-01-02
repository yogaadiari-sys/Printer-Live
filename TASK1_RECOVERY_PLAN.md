# TASK 1 — Recovery Plan dan kelanjutan

Checkpoint: 2 Januari 2027. Repository live adalah sumber kebenaran; baca `START_HERE.md` terlebih dahulu.

## Branch dan checkpoint

- Baseline bersih immutable: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, branch `m2/task1-paper-surface-rebuild-20270102`.
- Run #71 `m2/task1-grid-canvas2d-clean-20270102`, HEAD `8268844`, ditolak visual; freeze.
- B `m2/task1-approach-b-artwork-mesh-20270102`, HEAD `dd8b0d2`, dihentikan; jangan lanjut/port.
- C aktif `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `fd22b43`; surface mapping dasar sudah ada.
- Metode berikutnya, bila C gagal, wajib dibuat langsung dari SHA baseline `d43810d`.

## Run #76 dan bukti

Run `53282350372` SUCCESS: formatter, analyzer, 33 tests. Artifact `18458094821`, berisi tiga PNG paper-surface: idle grid 1536×1536, material unwrapped 1536×1187, curl detail 1536×536. APK tidak dibuat (`BUILD_APK=false`).

Idle mesh tampak selaras dengan gambar kertas statis. Unwrapped texture membawa gradien pencahayaan/bayangan foto yang kuat pada area bawah/curl. Jadi preview ini hanya membuktikan mapping idle awal, bukan base material murni, feed dinamis, underside atau occlusion.

## Langkah selanjutnya

**Kerjakan pemisahan material dasar dan pencahayaan/shadow, kemudian rekonstruksi idle.**

1. Baca source C HEAD dan file background resmi serta PNG unwrapped. Jangan ulang ukur grid 165 titik.
2. Cari ROI kertas datar paling sedikit terpengaruh curl/shadow. Ukur warna, texture grain, variasi lokal; buktikan apakah cukup representatif.
3. Uji pemisahan base paper appearance dari illumination/shadow. Satu foto tidak memberi solusi unik tanpa asumsi; pilih metode yang sederhana dan bisa diverifikasi.
4. Rekonstruksi tampilan idle dengan base texture + shading/illumination map melalui mesh yang sama. Bandingkan pada mask kertas ke source resmi dengan inspeksi visual dan pixel-difference.
5. Jika rekonstruksi idle cocok, lanjutkan perubahan shading sesuai geometri curl, deformasi/feed material, underside dan body occlusion tanpa artwork.
6. Hanya setelah seluruh Tahap 1 diterima, mulai Tahap 2 menempatkan artwork Run #53 pada koordinat material yang sama.

## Dua tahap produk

- Tahap 1: material/geometri kertas, idle reconstruction, flat→transition→curl→underside, feed, lighting/shading dan occlusion. Dibuktikan PNG runtime tanpa artwork.
- Tahap 2: integrasi artwork Run #53 di ruang material kertas tanpa pre-projection ke artboard atau redraw.
- Print motion baru dimulai setelah dua tahap diterima.
- Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya tertutup progresif di balik body. Tidak ada curl balik keluar.

## Aturan teknis dan validasi

Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline, cache asset. Hindari decode/komposisi bitmap besar setiap frame, engine 3D/physics, renderer/ticker kedua dan efek mahal.
Tes preview harus `test()` async biasa serta memanggil `PrinterStagePainter` langsung di `Canvas(PictureRecorder)`; jangan memakai `testWidgets`, `tester.runAsync`, `pump`, atau `RenderRepaintBoundary.toImage` untuk PNG. Widget tests hanya untuk lifecycle/UI.
Sebelum push: preflight formatter, analyzer, seluruh tes, asset manifest/archive, workflow dan preview. Satu batch → satu commit → satu Actions. PNG-only, `BUILD_APK=false`, tanpa `[device-eval]`. CI bukan penerimaan visual.
