# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Checkpoint 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Pendekatan C paper-surface-first aktif. Rekonstruksi idle kertas sudah lulus pixel gate Run #82, tetapi Tahap 1 belum diterima visual dan belum selesai. Tahap 2 belum dimulai.

## Sumber kebenaran dan branch

- main: source aplikasi M1; perubahan di branch ini hanya README status.
- project-notes: spesifikasi, keputusan, status dan panduan handoff.
- Baseline bersih immutable: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 pada m2/task1-paper-surface-rebuild-20270102.
- Pendekatan B m2/task1-approach-b-artwork-mesh-20270102 dihentikan pada dd8b0d2; jangan dilanjutkan/port.
- Pendekatan C aktif: m2/task1-approach-c-paper-surface-first-20270102, source SHA 38eefb1c41e17e317395498760e3d66edebd4a09.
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

## Validasi terbaru — Run #79 sampai #82

Idle reconstruction memakai material-local texture dan dua cached maps pada satu mesh/painter.

- Run #79 menemukan penyebab MAE tinggi pada compositing, bukan pada unwrap UV.
- Run #80/#81 membuktikan bahwa modulate langsung per segitiga mengalikan shared vertices berulang kali. Threshold maksimum tetap 32.
- Run #82 (ID 53290243791), source SHA 38eefb1c: formatter SUCCESS, analyzer SUCCESS, 33 tests passed, artifact upload SUCCESS, keseluruhan run SUCCESS.
- Composite MAE RGB 0.262744086808187; P95=1; P99=1; maksimum=20. Gate tidak dilonggarkan: MAE<1.5, P95≤4, P99≤8, maksimum≤32.
- Perbaikannya merasterisasi illumination seluruh mesh pada nested layer lalu melakukan modulate satu kali pada restore.
- Artifact pfp-m2-visual-previews-82, ID 18462198138, berisi PNG diagnostic dan metrik per zona.
- Ini membuktikan idle pixel reconstruction pada painter produksi, bukan penerimaan visual seluruh Tahap 1 atau bukti performa perangkat.

[Run #79](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289096515) · [Run #80](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289509385) · [Run #81](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289806649) · [Run #82](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791).

## Pekerjaan selanjutnya — mulai dari sini

Lanjutkan Tahap 1 geometri permukaan dinamis tanpa artwork. Jangan ulang audit 165 titik, pixel split, atau perbaikan compositor Run #79–#82.

1. Analisis video referensi Library Screenrecorder-2026-12-10-05-44-04-957.mp4 untuk jalur kertas, transisi, curl/underside, feed dan occlusion.
2. Evaluasi gambar Library Mekanisme Printer di Atas Meja Kayu.png sebagai kandidat backing tanpa kertas. Ukur kecocokan perspektif/registrasi dengan background resmi sebelum digunakan.
3. Buktikan kontinuitas kertas dari bidang datar → transition Y≈1220–1300 → muka curl Y≈1300–1436 → underside → masuk dan tertutup di balik body.
4. Kertas harus terus masuk ke belakang printer dan menghilang di balik body. Tidak ada curl balik keluar. Kartu terakhir kelak tetap tampak di kotak oranye muka curl dengan batas atas sekitar Y=1300; kartu sebelumnya tertutup progresif.
5. Ekspor dan periksa PNG dari painter produksi pada beberapa posisi feed, termasuk backing, underside dan occlusion. Jangan masukkan artwork final pada Tahap 1.

## Aturan kerja

- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline render dan cache resources. Tidak ada bitmap besar/decode ulang per frame, renderer atau ticker kedua.
- Tes preview memakai test() async biasa dan painter produksi melalui Canvas(PictureRecorder), bukan widget scheduler.
- Dua tahap geometri PNG-only: BUILD_APK=false, tanpa [device-eval]. APK baru dibuat ketika gerakan siap diuji pada perangkat.
- Pertahankan background resmi, layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, komposisi statis Run #53 dan mekanisme/anchor v2.
- CI SUCCESS bukan penerimaan visual pengguna atau bukti performa perangkat.
