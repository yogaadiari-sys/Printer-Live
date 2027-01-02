# TASK 1 — Recovery Plan dan kelanjutan

Checkpoint diperbarui: 2 Januari 2027. Repository live adalah sumber kebenaran; mulai dari START_HERE.md.

## Branch dan checkpoint

- Source C aktif: m2/task1-approach-c-paper-surface-first-20270102, SHA 38eefb1c41e17e317395498760e3d66edebd4a09.
- Baseline immutable: m2/task1-paper-surface-rebuild-20270102, SHA d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65.
- B/Run #71/arsip tetap beku; jangan port/ulang.
- Source C sudah lulus idle reconstruction Run #82. Jangan mengulang diagnosis Run #78–#81 atau menurunkan pixel gate.

## Hasil material split dan compositing

- Run #78 (#53288015232): idle MAE 25.504; penyebab belum terisolasi.
- Run #79 (#53289096515): empat pass diagnostik mengisolasi UV/sampling sebagai baik (unwrapped-single MAE 0.0493), tetapi composite MAE 25.504. Akar masalah: parameter blend di Canvas.drawVertices bukan penggabung dua shader image.
- Run #80 (#53289509385) dan #81 (#53289806649): Paint.blendMode=modulate langsung saat menggambar setiap segitiga masih memultiplikasi pixel pada shared vertex berulang kali; maksimum 61.
- Run #82 (#53290243791), SHA 38eefb1c: illumination mesh dirasterisasi ke nested layer dengan src, kemudian nested layer dimodulate satu kali terhadap base saat restore. Formatter/analyzer lulus, 33 tests lulus, artifact berhasil diunggah.
- Composite seluruh mask: MAE 0.262744086808187; P95=1; P99=1; max=20. Gate tetap MAE<1.5, P95≤4, P99≤8, max≤32.
- Artifact ID 18462198138 / pfp-m2-visual-previews-82: empat diagnostic PNG, raw unwrap, mask dan metrik per zona.
- Hasil ini membuktikan idle reconstruction secara numerik pada painter produksi. Bukan penerimaan visual Tahap 1 dan bukan bukti performa HP.

## Pekerjaan selanjutnya — Tahap 1 berlanjut

Lanjutkan dari SHA C aktif. Jangan mulai lagi split frekuensi atau membentuk metode C baru.

1. Analisis video Library Screenrecorder-2026-12-10-05-44-04-957.mp4: jalur kertas dari flat ke curl, underside, lip/body yang menutupi kertas, dan momen area feed masuk ke belakang printer. Jangan mengimpor angka gerak video.
2. Analisis gambar Library Mekanisme Printer di Atas Meja Kayu.png sebagai kandidat backing tanpa kertas. Uji registrasi/perspektif terhadap background resmi. Gunakan hanya bila cocok dan cukup bukti; jangan mengedit atau mengganti background resmi, dan jangan mengarang meja.
3. Implementasikan kelanjutan mesh permukaan: flat → transisi sekitar Y=1220–1300 → muka curl sekitar Y=1300–1436 → underside → segmen masuk di balik body.
4. Kertas terus feed/masuk ke belakang printer dan tertutup/hilang di balik body. Tidak ada curl balik keluar pada akhir grid.
5. Buktikan feed beberapa state PNG: transisi, muka curl, underside, area yang mulai tersembunyi, dan akhir. Periksa kontinuitas segmen, lebar, perspektif, shading, seam/gap, backing dan occlusion.
6. Gunakan marker diagnostik tanpa artwork final. Kartu terakhir hanya menjadi syarat batas Tahap 2: raster yang sama tetap tampak di muka curl dan batas atasnya sekitar Y=1300; kartu sebelumnya masuk di balik body progresif. Tidak boleh mengarang kartu baru.

## Batas dua tahap

- Tahap 1: material dan seluruh geometri permukaan, idle reconstruction, flat→transition→curl→underside, feed, lighting/shading, backing dan occlusion. Dibuktikan PNG runtime tanpa artwork final.
- Tahap 2: integrasi artwork Run #53 di ruang material kertas tanpa pre-projection ke artboard atau redraw.
- Print motion/reveal baru dimulai setelah dua tahap diterima pengguna.

## Aturan teknis dan validasi

Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline gambar; cache image/texture/shader. Tidak ada renderer/ticker kedua, engine 3D/physics penuh, decode ulang atau komposisi bitmap besar setiap frame.

Preview harus memakai test() async biasa serta PrinterStagePainter produksi di Canvas(PictureRecorder); jangan gunakan testWidgets, tester.runAsync, pump atau RenderRepaintBoundary.toImage untuk PNG.

Selesaikan satu batch teknis koheren; audit source, asset, tests dan workflow sebelum satu commit dan satu Actions run. PNG-only, BUILD_APK=false, tanpa [device-eval]. CI bukan persetujuan visual dan bukan pengukuran performa.

## Koreksi sumber backing / clean plate — 2 Januari 2027

- Tidak ada aset backing atau clean plate yang disediakan maupun disetujui untuk proyek ini.
- Satu-satunya background scene resmi adalah `PFP_Printer_Static_Background_With_Paper.png` (1536×1536). File ini wajib dipertahankan utuh dan tidak boleh dihapus kertasnya, diedit, direkonstruksi, atau diganti.
- `Mekanisme Printer di Atas Meja Kayu.png` bukan backing: sudut kamera/perspektifnya tidak cocok dengan background resmi dan tidak boleh dipaksakan ke runtime.
- Arsip Library `pfp_paper_surface_layers.zip` dan turunannya ditandai sebagai hasil generasi model, bukan aset yang disetujui. Jangan gunakan `environment.webp`, `paper.webp`, atau `lip.webp` sebagai sumber produksi.
- Jangan membuat meja, lingkungan, clean plate, atau underside sintetis. Jika geometri nantinya membuka area yang tidak terlihat pada background resmi dan tidak mempunyai referensi asli yang sinkron, biarkan pekerjaan itu sebagai batas yang belum terpecahkan; jangan mengarang visual untuk menutupinya.

## Batas penerapan geometri — 2 Januari 2027

Gunakan hanya siluet dan area kertas yang tampak pada background resmi serta grid referensi yang cocok. Feed material boleh bergerak pada mesh terukur menuju batas bawah yang tertutup body. Jangan membuat geometri underside di area tersembunyi yang tidak memiliki bukti, jangan membuka meja yang tidak tersedia clean plate-nya, dan jangan menggunakan gambar hasil generasi model.
