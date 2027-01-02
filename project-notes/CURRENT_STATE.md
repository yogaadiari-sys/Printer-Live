# CURRENT_STATE — PFP Printer Android

## Status utama

- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- Pendekatan C paper-surface-first aktif. Source aplikasi C saat ini: m2/task1-approach-c-paper-surface-first-20270102, SHA 38eefb1c41e17e317395498760e3d66edebd4a09.
- Baseline eksperimen immutable: branch m2/task1-paper-surface-rebuild-20270102, SHA d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65; tidak diubah.
- B (dd8b0d2), Run #71 dan branch arsip tetap dihentikan/dibekukan; jangan port atau ulangi.
- Idle paper reconstruction lulus gate pixel-difference Run #82, tetapi belum dinilai/diterima secara visual oleh pengguna. Tahap 1 belum selesai; Tahap 2 belum dimulai.

## Source C yang tersedia

- Grid terukur 15×11/165 titik; mapping unwrap/projection dan koordinat material lokal 1536×1187 dipertahankan.
- Mesh, vertices, material textures, shader dan boundary dicache; rendering melalui satu PrinterStagePainter Canvas.
- Background resmi tidak diedit.
- Dua-map material split memakai low-frequency illumination dan high-frequency base residual (Gaussian sigma 5; midpoint storage [220,210,190]). Ini dekomposisi frekuensi visual, bukan albedo fisik.
- Compositing aktif di printer_stage.dart: base dirender ke layer; illumination dirasterisasi utuh ke nested layer dengan src, lalu layer tersebut dimodulate satu kali saat restore. Jangan kembali ke drawVertices(... BlendMode.modulate ...) langsung per segitiga—itu mengalikan simpul bersama lebih dari sekali.
- Satu image/shader cache saat load. Tidak ada decode/komposisi bitmap per frame.
- Belum ada feed kertas, deformasi dinamis, underside dinamis, body occlusion atau artwork pada jalur C.

## Validasi terakhir — Run #82

- Run 53290243791, nomor #82, commit 38eefb1c41e17e317395498760e3d66edebd4a09: formatter SUCCESS, Flutter analyzer SUCCESS (No issues found), 33 tests passed, artifact upload SUCCESS, keseluruhan run SUCCESS.
- Composite reconstruction seluruh mask kertas: MAE RGB 0.262744086808187; P95=1; P99=1; maksimum=20.
- Gate tidak diubah: MAE<1.5; P95≤4; P99≤8; maksimum≤32.
- Metrik per zona composite: flat-upper MAE 0.2326; flat-middle 0.2458; transition 0.2601; curl 0.3180.
- Artifact pfp-m2-visual-previews-82, ID 18462198138, memuat diagnostic PNG + laporan metrik; tersedia melalui Actions Run #82.
- Run #79 mengisolasi sumber selisih global ke compositing; Run #80/#81 membuktikan blending per draw-vertices menyebabkan multiplikasi berulang pada simpul bersama. Solusi nested layer yang sekarang dipakai lulus Run #82.
- BUILD_APK=false; APK tidak dibuat; tidak ada [device-eval].

## Pekerjaan berikutnya — untuk chat baru

**Lanjut Tahap 1: bentuk seluruh permukaan kertas dinamis dan buktikan jalur feed/occlusion tanpa artwork. Jangan ulang idle split.**

1. Periksa video Library Screenrecorder-2026-12-10-05-44-04-957.mp4 (210,728,516 byte) untuk kontinuitas gerak kertas, curl, underside, bagian yang masuk ke printer dan occlusion.
2. Periksa gambar Library Mekanisme Printer di Atas Meja Kayu.png (tanpa kertas) sebagai kandidat backing/lingkungan. Bandingkan alignment/perspektif dengan background resmi; jangan langsung dianggap clean plate yang cocok atau menimpa background resmi.
3. Lanjutkan mesh dari bidang datar ke transisi, muka curl dan underside; kertas harus terus bergerak masuk ke belakang printer dan tertutup/hilang di balik body. Tidak ada lengkungan balik keluar.
4. Bukti feed pada beberapa posisi antara, termasuk tepi kertas, lebar lokal, tekstur/shading, kontinuitas segmen, underside, backing saat meja terbuka, dan occlusion body. Hindari seam/gap/overlap/ghost/stretch.
5. Perilaku kartu tetap menjadi batas untuk Tahap 2: kartu terakhir (raster yang sama, bukan kartu baru) berhenti terlihat di kotak oranye muka curl dengan tepi atas tidak lebih dari sekitar Y=1300; kartu sebelumnya tertutup progresif dan menghilang di balik body.
6. Hasil PNG harus berasal dari PrinterStagePainter produksi, tanpa artwork kartu final. Selesaikan dalam batch teknis koheren; jangan pecah ke micro-task atau meminta pengguna memilih API/arsitektur.

## Sumber visual yang tersedia di Library

- Video: Screenrecorder-2026-12-10-05-44-04-957.mp4.
- Gambar mekanisme/area meja tanpa kertas: Mekanisme Printer di Atas Meja Kayu.png.
- Grid reference: Task1_Paper_Surface_Grid_Reference.webp.
- Background resmi yang tidak boleh diedit: PFP_Printer_Static_Background_With_Paper.png.
- Layout Run #53 dan layout disetujui: Free/Small T1–T6 V3; Large+ V2; Dedication V2.

## Perilaku produk yang tidak berubah

Setelah semua slot satu lembar penuh dicetak, printhead/rakitan kembali standby dan baru satu feed berlangsung. Kartu terakhir tetap terlihat pada muka curl dalam kotak oranye; tepi atasnya tidak melewati sekitar Y=1300. Kartu sebelumnya bergerak masuk dan menghilang secara progresif di balik body. Tidak ada curl balik keluar. Gerakan mencetak baru setelah Tahap 1 dan Tahap 2 diterima.

## Aturan teknis, tes dan performa

- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline gambar; cache semua texture/shader/image.
- Tes preview: test() async biasa yang memanggil PrinterStagePainter di Canvas(PictureRecorder). Hindari testWidgets, tester.runAsync, pump, atau RenderRepaintBoundary.toImage untuk ekspor PNG.
- PNG-only: BUILD_APK=false, tanpa [device-eval]. Jangan menyatakan FPS/RAM atau performa perangkat tanpa pengukuran.
- CI SUCCESS membuktikan validasi teknis run tersebut, bukan penerimaan visual pengguna.

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

## Interpretasi status source C

Source C HEAD `b1dc655` includes the provisional Run #83 feed experiment. It changes material UV sampling only; it does not yet deform the screen mesh or move the paper edge. Treat this as incomplete scaffolding, not accepted production geometry.
