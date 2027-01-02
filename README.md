# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Checkpoint 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif. Pendekatan C (paper-surface-first) aktif; Tahap 1 belum diterima dan Tahap 2 belum dimulai.

## Sumber kebenaran dan branch

- `main`: source aplikasi M1; README ini adalah status proyek, bukan perubahan source M1.
- `project-notes`: spesifikasi, keputusan, status dan panduan handoff.
- Baseline bersih immutable: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, branch `m2/task1-paper-surface-rebuild-20270102`.
- Pendekatan B `m2/task1-approach-b-artwork-mesh-20270102` dihentikan pada `dd8b0d2`; jangan dilanjutkan/port.
- Pendekatan C aktif: `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- Run #71 `m2/task1-grid-canvas2d-clean-20270102`, HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d`, ditolak visual dan dibekukan.

Baca sebelum melanjutkan chat:
- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md)
- [TASK1_APPROACH_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_APPROACH_EXPERIMENTS.md)
- [TASK1_RECOVERY_PLAN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md)
- [TASK1_PAPER_GEOMETRY](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)

## Hasil Run #76

Run #76 ID `53282350372` SUCCESS: formatter, analyzer, 33 tests. Artifact `pfp-m2-visual-previews-76`, ID `18458094821`, berisi tiga PNG paper-surface: idle grid, unwrapped texture, curl detail. [Buka run](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53282350372).

Idle mesh tampak selaras dengan kertas pada background resmi. Namun unwrapped texture masih membawa gradien pencahayaan/bayangan foto di area bawah/curl; ini bukan tekstur dasar/albedo kertas yang bersih. Belum ada feed/occlusion dinamis yang dibuktikan. APK tidak dibuat (`BUILD_APK=false`).

## Pekerjaan berikutnya

Pisahkan/estimasi base paper texture dari illumination/shadow baked-in pada foto, lalu rekonstruksi tampilan idle terhadap background resmi. Verifikasi warna/grain dan pixel-difference di mask kertas. Setelah idle dapat direproduksi tanpa ghost/seam/blur/repetisi, lanjutkan deformasi material, perubahan shading curl, underside, feed dan body occlusion tanpa artwork. Jangan memulai artwork sebelum Tahap 1 diterima.

Satu foto tidak memisahkan albedo dan illumination secara unik tanpa asumsi. Gunakan piksel aset asli dan metode terukur; jangan mengarang material atau membuat texture/background via image generation.

## Aturan kerja

- Setiap metode eksperimen dibuat langsung dari baseline `d43810d`; jangan menambal branch metode yang gagal.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline render, cache aset; tidak ada decode/komposisi bitmap besar per frame.
- Tes preview/komposisi/geometri menggunakan `test()` async biasa dan painter produksi melalui `Canvas(PictureRecorder)`. Jangan `testWidgets` atau `tester.runAsync` untuk ekspor PNG.
- Dua tahap geometri PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. CI lulus bukan persetujuan visual atau bukti performa perangkat.
- Pertahankan background resmi, komposisi Run #53, layout T1–T6 V3, Large+ V2, Dedication V2 serta mekanisme/anchor v2.
- Setelah semua slot satu lembar selesai, printhead kembali standby lalu satu feed. Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya tertutup progresif sampai masuk ke balik body. Tidak ada curl balik keluar.
- Gerakan mencetak baru dimulai setelah Tahap 1 dan 2 diterima.
