# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Checkpoint 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Pendekatan C paper-surface-first aktif. Rekonstruksi idle kertas sudah lulus pixel gate Run #82, tetapi Tahap 1 belum diterima visual dan belum selesai. Tahap 2 belum dimulai.

## Sumber kebenaran dan branch

- main: source aplikasi M1; perubahan di branch ini hanya README status.
- project-notes: spesifikasi, keputusan, status dan panduan handoff.
- Baseline bersih immutable: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 pada m2/task1-paper-surface-rebuild-20270102.
- Pendekatan B m2/task1-approach-b-artwork-mesh-20270102 dihentikan pada dd8b0d2; jangan dilanjutkan/port.
- Pendekatan C aktif: m2/task1-approach-c-paper-surface-first-20270102, current HEAD b1dc65523c87cd22167cab1117c005c4c0981b1a (Run #83 tested commit b131afba3737f06848466d9b43992ee9ba1fb619).
- Run #71 m2/task1-grid-canvas2d-clean-20270102 ditolak visual dan dibekukan.

Baca sebelum melanjutkan chat:

- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md)
- [TASK1_APPROACH_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_APPROACH_EXPERIMENTS.md)
- [TASK1_RECOVERY_PLAN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md)
- [TASK1_PAPER_GEOMETRY](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)

## Validasi terbaru — Run #79 sampai #83

Idle reconstruction memakai material-local texture dan dua cached maps pada satu mesh/painter.

- Run #79 menemukan penyebab MAE tinggi pada compositing, bukan pada unwrap UV.
- Run #80/#81 membuktikan bahwa modulate langsung per segitiga mengalikan shared vertices berulang kali. Threshold maksimum tetap 32.
- Run #82 (ID 53290243791), source SHA 38eefb1c: formatter SUCCESS, analyzer SUCCESS, 33 tests passed, artifact upload SUCCESS, keseluruhan run SUCCESS.
- Composite MAE RGB 0.262744086808187; P95=1; P99=1; maksimum=20. Gate tidak dilonggarkan: MAE<1.5, P95≤4, P99≤8, maksimum≤32.
- Perbaikannya merasterisasi illumination seluruh mesh pada nested layer lalu melakukan modulate satu kali pada restore.
- Artifact pfp-m2-visual-previews-82, ID 18462198138, berisi PNG diagnostic dan metrik per zona.
- Run #83 (ID 53295990430), source test SHA b131afba: formatter, analyzer, seluruh Flutter tests dan unggah artifact SUCCESS. Actions menyelaraskan formatter saja ke HEAD b1dc655. Artifact pfp-m2-visual-previews-83, ID 18465380596, berisi 10 PNG (5 posisi feed × surface/grid).
- Temuan visual Run #83: eksperimen hanya menggeser sampling UV pada vertex layar yang tetap. Siluet kertas, batas curl, underside dan occlusion tidak bergerak. Ini bukan feed geometris dan bukan penerimaan Tahap 1.
- Parameter paperFeedProgress yang ada saat ini adalah scaffolding percobaan; jangan memperluas UV-only shift sebagai solusi final. Implementasi berikutnya harus memindahkan/deformasi vertex permukaan secara nyata dengan bukti visual, bukan hanya mengubah tekstur.
- Ini membuktikan idle pixel reconstruction pada painter produksi, bukan penerimaan visual seluruh Tahap 1 atau bukti performa perangkat.

[Run #79](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289096515) · [Run #80](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289509385) · [Run #81](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289806649) · [Run #82](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791) · [Run #83](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53295990430).

## Pekerjaan selanjutnya — mulai dari sini

Lanjutkan Tahap 1 geometri permukaan dinamis tanpa artwork. Jangan ulang audit 165 titik, pixel split, atau perbaikan compositor Run #79–#82.

1. Analisis video referensi Library Screenrecorder-2026-12-10-05-44-04-957.mp4 untuk jalur kertas, transisi, curl/underside, feed dan occlusion.
2. Jangan gunakan gambar meja dari perspektif lain atau aset generatif sebagai backing; tidak ada backing/clean plate resmi yang disetujui.
3. Lanjutkan dari hasil Run #83 hanya sebagai bukti arah UV. Implementasikan geometri layar dinamis flat → transisi Y≈1220–1300 → muka curl Y≈1300–1436, dengan kontur yang terus masuk ke belakang body.
4. Jangan mengarang underside di luar bagian yang dapat dibuktikan dari video/background resmi. Gunakan body asli sebagai occluder; jika bentuk tersembunyi tidak dapat dibuktikan, tandai sebagai batas visual yang belum terselesaikan.
5. Ekspor dan periksa PNG painter produksi pada beberapa posisi feed untuk membuktikan vertex/siluet permukaan dan occlusion berubah. Jangan masukkan artwork final pada Tahap 1.

## Aturan kerja

- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline render dan cache resources. Tidak ada bitmap besar/decode ulang per frame, renderer atau ticker kedua.
- Tes preview memakai test() async biasa dan painter produksi melalui Canvas(PictureRecorder), bukan widget scheduler.
- Dua tahap geometri PNG-only: BUILD_APK=false, tanpa [device-eval]. APK baru dibuat ketika gerakan siap diuji pada perangkat.
- Pertahankan background resmi, layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, komposisi statis Run #53 dan mekanisme/anchor v2.
- CI SUCCESS bukan penerimaan visual pengguna atau bukti performa perangkat.
