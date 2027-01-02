# ARCHIVE — Eksperimen Task 1 sampai 2 Januari 2027

**Dokumen sejarah saja. Jangan gunakan sebagai instruksi implementasi aktif.** Branch dan commit dipertahankan untuk audit.

## Baseline
- Branch m2/task1-paper-surface-rebuild-20270102.
- SHA immutable d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65.
- Berisi helper grid 15×11/165 titik dan tes; bukan aplikasi kosong.
- Jangan commit/reset/ubah baseline.

## Eksperimen dibekukan
- Run #71 — translasi grid seragam: ditolak visual.
- Pendekatan B — artwork pre-projected dengan mesh: dihentikan.
- Pendekatan C — paper-surface-first: branch m2/task1-approach-c-paper-surface-first-20270102, HEAD b1dc65523c87cd22167cab1117c005c4c0981b1a; dibekukan.
- Run #82 (53290243791): formatter/analyzer dan 33 tes lulus. Idle reconstruction pixel gate MAE 0.262744086808187, P95=1, P99=1, max=20. Ini hanya rekonstruksi idle teknis, bukan penerimaan artwork-to-curl atau performa HP.
- Run #83 (53295990430): workflow/formatter/analyzer/test/artifact sukses, tetapi eksperimen hanya menggeser sampling UV; vertex layar, siluet, batas curl, dan occlusion tetap. Bukan solusi dan jangan di-port.

## Aset yang tidak disetujui
- Tidak ada backing/clean plate produksi yang disetujui atau dibutuhkan.
- Mekanisme Printer di Atas Meja Kayu.png dan pfp_paper_surface_layers.zip teridentifikasi model-generated; jangan digunakan sebagai backing/runtime.
- Background resmi PFP_Printer_Static_Background_With_Paper.png tetap tidak diubah.
