# CURRENT_STATE — PFP Printer Android

Checkpoint: **2 Januari 2027**

## Status utama

- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- Pendekatan aktif: **C — paper-surface-first**.
- Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai. Gerakan mencetak belum dimulai.
- Run #76 lulus formatter, analyzer, dan 33 tests. Tiga PNG geometri diekspor dari painter produksi dan diperiksa.
- Tidak ada APK atau evaluasi perangkat.

## Branch dan SHA

| Branch | HEAD | Status |
|---|---|---|
| `main` | `7e2c5e644804e55628722ac25c6a2779eb4aac04` | README status proyek; source M1 tidak berubah. |
| `project-notes` | Verifikasi live HEAD | Dokumentasi kanonis. |
| `m2/task1-paper-surface-rebuild-20270102` | `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` | Baseline bersih, immutable. |
| `m2/task1-approach-b-artwork-mesh-20270102` | `dd8b0d237da589741c84a751c2845e6f64ffeee1` | Dihentikan/superseded; jangan port. |
| `m2/task1-approach-c-paper-surface-first-20270102` | `fd22b43388493118bb545e5e60d3a683ae2e9cdc` | Branch kerja aktif. |
| `m2/task1-grid-canvas2d-clean-20270102` | `826884467a72cf627e6c5b4b949d2344aea39a4d` | Run #71 ditolak visual; freeze. |
| `archive/rejected-m2-task1-attempt-20270102` | `4d6e884303bc26dde3867d6463d2ea55daeb7c33` | Arsip; jangan port. |
| `m2/engine-player-foundation-20270101` | `cd5f5d52ddc61222b4ab3a819a1d17c8b797eb9e` | Percobaan lama; jangan port. |

Baseline pembanding sebelum helper grid: `40c493bc9db722150f525aff672908ae596ce8da`.

## Source C yang sudah ada

- `app/lib/engine/printer_paper_surface_grid.dart`: grid 15×11/165 titik, koordinat material lokal, mapping material ↔ screen, unwrap/projection mesh, inverse screen-to-material dan pembuatan material texture dari background asli.
- `app/lib/engine/printer_stage.dart`: load/decode resource saat init, cache paper texture/shader dan render mesh melalui `PrinterStagePainter` yang sama.
- Tes: `printer_paper_surface_grid_test.dart`, `printer_paper_surface_grid_preview_test.dart`, `printer_paper_surface_material_preview_test.dart`, `printer_artwork_composer_test.dart`, `printer_visual_preview_test.dart`.
- Tidak ada artwork kartu pada jalur paper-surface C. Belum ada feed/deformasi dinamis atau occlusion dinamis yang diterima.

## Run #76

- Run ID `53282350372`, SUCCESS. SHA yang divalidasi `6a3e268888d6c3da8061d82c7c0368ac0f7c20f5f`; commit sync formatter otomatis `fd22b43388493118bb545e5e60d3a683ae2e9cdc` menjadi HEAD C.
- 33 tests lulus; artifact `pfp-m2-visual-previews-76`, ID `18458094821`.
- Folder paper-surface berisi tiga PNG: idle grid 1536×1536, unwrapped texture 1536×1187, curl detail 1536×536.
- Idle mapping tampak selaras dengan background. Unwrapped texture menunjukkan gradien pencahayaan/bayangan foto kuat di bagian bawah/curl; bukan albedo dasar bersih.
- Bukti hanya mencakup mapping idle statis; belum mencakup feed, perubahan shading, underside dinamis, occlusion atau perilaku kartu akhir.

## Pekerjaan berikutnya

**Material/illumination separation + idle reconstruction.**

1. Audit source C HEAD dan piksel background asli serta unwrapped PNG.
2. Cari/ukur area kertas datar yang paling sedikit terpengaruh shadow/curl. Pastikan crop cukup representatif terhadap warna dan grain.
3. Pisahkan/estimasi base paper appearance dari illumination/shadow map. Satu foto tidak memberikan dekomposisi unik tanpa asumsi; metode harus divalidasi terhadap source.
4. Rekonstruksi idle melalui base texture + shading map pada mesh yang sama; bandingkan terhadap background pada mask kertas secara visual dan pixel-difference.
5. Jika idle cocok, lanjutkan deformasi material, perubahan shading curl, underside dan occlusion menggunakan grid diagnostik tanpa artwork. Jangan mulai artwork sebelum Tahap 1 diterima.

## Aturan tes, CI dan performa

- Ekspor preview gunakan `test()` async biasa dan panggil `PrinterStagePainter` produksi langsung melalui `Canvas(PictureRecorder)`.
- Jangan pakai `testWidgets`, `tester.runAsync`, `pump`, atau `RenderRepaintBoundary.toImage` untuk preview/ekspor PNG. Pola itu berulang kali macet/timeout.
- Widget tests hanya untuk UI/lifecycle widget yang memang diuji.
- Satu Canvas, satu controller/timebase/Ticker, satu pipeline render; cache resource. Tidak ada decode/komposisi bitmap per frame.
- Tahap geometri PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`. Satu batch → preflight → satu commit → satu Actions validation.
- CI SUCCESS bukan penerimaan visual atau bukti performa perangkat.

## Perilaku produk

Kartu terakhir lembar tetap terlihat di kotak oranye muka curl, batas atas sekitar Y=1300. Kartu sebelumnya masuk ke balik body dan menghilang progresif. Tidak ada pembalikan ke luar. Background resmi, artwork/layout statis dan geometri mekanisme v2 dipertahankan.
