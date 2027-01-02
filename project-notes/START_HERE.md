# START_HERE — PFP Printer Android

**Dibaca pertama saat chat baru melanjutkan proyek.** Repository live adalah sumber kebenaran; bila ringkasan chat berbeda dengan repository, ikuti branch/commit aktual.

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

## Urutan pemeriksaan wajib

1. Verifikasi HEAD live main, project-notes, baseline, branch B/C, serta branch eksperimen yang dibekukan.
2. Baca README.md di main.
3. Baca dokumen pada project-notes dengan urutan: START_HERE.md, CURRENT_STATE.md, TASK1_APPROACH_EXPERIMENTS.md, TASK1_RECOVERY_PLAN.md, TASK1_PAPER_GEOMETRY.md.
4. Baca bagian relevan SPEC.md dan DECISION_LOG.md.
5. Untuk batas feed/curl dan mekanisme, baca M2_MOTION_DESIGN.md, MECHANISM_MAPPING.md, serta MECHANISM_MAPPING_v2.json.
6. Audit source C, asset archive, tests dan workflow pada commit aktif sebelum mengubah source. Periksa Run #82 dan artifact-nya. Jangan mengulang diagnosis yang sudah terjawab.

## Branch/checkpoint live — 2 Januari 2027

| Branch | HEAD terverifikasi | Status |
|---|---|---|
| main | e8875e8977d9976f42e5a5cba6f2597bf14b5f05 | README status; source M1 jangan diubah. |
| project-notes | Periksa HEAD live | Dokumentasi kanonis. |
| m2/task1-paper-surface-rebuild-20270102 | d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Baseline immutable; jangan commit eksperimen. |
| m2/task1-approach-b-artwork-mesh-20270102 | dd8b0d237da589741c84a751c2845e6f64ffeee1 | Dihentikan/superseded; jangan dilanjutkan atau port. |
| m2/task1-approach-c-paper-surface-first-20270102 | 38eefb1c41e17e317395498760e3d66edebd4a09 | Source C aktif; hasil Run #82 lulus seluruh test dan pixel gate. |
| m2/task1-grid-canvas2d-clean-20270102 | 826884467a72cf627e6c5b4b949d2344aea39a4d | Run #71 ditolak visual; dibekukan. |
| archive/rejected-m2-task1-attempt-20270102 | 4d6e884303bc26dde3867d6463d2ea55daeb7c33 | Arsip; jangan port. |
| m2/engine-player-foundation-20270101 | cd5f5d52ddc61222b4ab3a819a1d17c8b797eb9e | Fondasi/percobaan lama; jangan port eksperimen geraknya. |

Baseline d43810d bukan baseline kosong: ia berisi helper grid 15×11/165 titik dan tes Run #66. Semua titik sudah dicocokkan dengan persilangan grid referensi. Jangan ukur ulang tanpa bukti ada titik tertentu yang salah.

## Status proyek dan batas penerimaan

- M1 selesai. Fokus M2 hanya Task 1 Free/Gift Small.
- Pendekatan C adalah paper-surface-first: permukaan kertas diselesaikan sebelum artwork.
- Idle paper reconstruction sekarang lolos validasi pixel-difference pada Run #82. Ini bukti teknis dari painter produksi, bukan penerimaan visual Tahap 1 oleh pengguna.
- Tahap 1 masih terbuka: deformasi seluruh permukaan, transisi/curl, underside, aliran feed, perubahan shading dan occlusion ke balik body masih harus dibuktikan.
- Tahap 2/Run #53 belum dimulai. Jangan memasukkan artwork sekarang dan jangan memulai gerakan printhead/reveal.
- Background resmi PFP_Printer_Static_Background_With_Paper.png (1536×1536) tidak boleh diedit, dihapus kertasnya atau diganti.
- Layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, komposisi statis Run #53, dan mekanisme/anchor v2 tetap dipertahankan.

## Bukti terbaru — Run #79 sampai #82

- Run #79 53289096515, source diagnostik c1a8b436: formatter, analyzer, tes dan upload PNG berhasil. Empat layer memisahkan sumber masalah; unwrapped-single MAE 0.04933, sedangkan composite MAE 25.50417. Penyebab: parameter blend Canvas.drawVertices tidak melakukan perkalian dua image shader.
- Run #80 53289509385, commit e46eb30c: Paint.blendMode=modulate langsung pada pemanggilan mesh memperbaiki error global, tetapi masih mengalikan fragmen segitiga lebih dari sekali di simpul bersama. MAE lulus; maksimum 61 (batas 32).
- Run #81 53289806649, commit 1b266bfc: melaporkan maksimum di simpul tengah grid; artifact tetap diunggah saat tes gagal. Bukti lokasi membantu isolasi, tetapi jangan mengulang eksperimen ini.
- Run #82 53290243791, source C final saat ini 38eefb1c41e17e317395498760e3d66edebd4a09: formatter SUCCESS, analyzer SUCCESS, 33 tests passed, artifact upload SUCCESS, keseluruhan run SUCCESS. Composite MAE 0.262744086808187, P95=1, P99=1, maksimum=20; gate: MAE<1.5, P95≤4, P99≤8, max≤32. Perbaikan: rasterisasi seluruh illumination mesh pada layer sementara lalu modulate sekali saat restore, menghindari perkalian berulang pada simpul segitiga.
- Artifact Run #82: pfp-m2-visual-previews-82, ID 18462198138. Memuat empat PNG diagnostic (unwrapped-single, base-only, illumination-only, composite), source unwrap, mask, metrik, dan preview layout statis. File metrik harus dibaca sebelum mengubah material lagi.
- Run #82 tidak membuat APK. BUILD_APK=false; tidak ada [device-eval]. Tidak ada klaim performa perangkat.
- Gaussian sigma 5 dan encoding midpoint [220,210,190] merupakan dekomposisi visual/frekuensi untuk mencocokkan gambar, bukan pengukuran atau pemulihan albedo fisik. Satu foto tidak dapat memisahkan reflectance dan illumination secara unik.

[Run #79](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289096515) · [Run #80](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289509385) · [Run #81](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53289806649) · [Run #82](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791).

## Langkah mulai chat baru — lanjut Tahap 1

**Jangan mulai ulang pixel split/idle reconstruction. Lanjutkan geometri permukaan yang dinamis.**

1. Pertahankan source C pada SHA 38eefb1c41e17e317395498760e3d66edebd4a09 sebagai titik kerja. Baseline tetap immutable pada d43810dc. Jangan kembali ke Run #78, tidak menurunkan gate, dan tidak mengganti algoritma blend yang sekarang lulus.
2. Periksa artifact Run #82 jika perlu melihat tampilan idle yang sudah lolos, tetapi jangan membuat ulang tes/preview itu tanpa alasan.
3. Buka dan analisis video referensi Library Screenrecorder-2026-12-10-05-44-04-957.mp4 untuk memahami jalur kertas, perpindahan dari bidang datar ke curl, underside, bagian yang masuk ke printer dan occlusion body. Jangan mengambil angka kecepatan/durasi dari video sebagai parameter runtime.
4. Periksa gambar pendamping Library Mekanisme Printer di Atas Meja Kayu.png sebagai kandidat visual area feed/meja tanpa kertas. Bandingkan perspektif, skala, kamera dan detail printer dengan background resmi sebelum menggunakannya. Jangan menganggapnya clean plate yang cocok sampai alignment terukur; jangan membuat meja/lingkungan sintetis.
5. Implementasi Tahap 1 tanpa artwork: kontinuitas permukaan flat → transition (sekitar Y=1220–1300) → muka curl (sekitar Y=1300–1436) → underside → bagian yang masuk ke balik body. Kertas harus terus masuk/tertutup oleh printer; tidak ada lipatan balik keluar di ujung grid.
6. Preview posisi feed secara bertahap dari painter produksi. Buktikan sambungan permukaan, lebar, tekstur, shading, silhouette, underside, backing/background saat kertas membuka area meja, serta occlusion oleh body. Hindari seam, gap, overlap, ghost, stretch dan paper-through-body.
7. Simpan marker diagnostik terpisah dari artwork. Ketentuan kartu untuk Tahap 2 tetap: kartu terakhir menjadi kelanjutan raster yang sama, tetap tampak di muka curl dan tepi atasnya tidak melewati Y≈1300; kartu sebelumnya tertutup progresif dan menghilang di balik body. Jangan membuat kartu baru.
8. Validasi dalam satu batch koheren setelah source siap. Gunakan test() async biasa dan PrinterStagePainter produksi di Canvas(PictureRecorder). PNG-only, BUILD_APK=false, tanpa [device-eval].

## Aturan tetap

- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline, cache seluruh image/texture. Tidak ada decode/komposisi bitmap besar, renderer, ticker atau engine physics kedua per frame.
- Jangan mengubah geometri standby/asset bounds/anchor/sambungan MECHANISM_MAPPING_v2.json.
- Jangan mengubah source M1/main, background resmi, layout yang disetujui atau artwork Run #53.
- Keputusan teknis implementasi ditangani oleh tim berdasarkan bukti; jangan membebankan pilihan API/arsitektur kepada pengguna. Minta konfirmasi hanya untuk keputusan perilaku produk yang benar-benar belum ditentukan.
- CI SUCCESS bukan penerimaan visual pengguna dan bukan bukti performa perangkat.

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

## Next action after Run #83

Replace the provisional UV-only feed experiment with an actual dynamic surface geometry that is grounded in the original measured sheet silhouette and reference video. First build PNG states from the production painter and inspect mesh vertex movement, curl silhouette and occlusion; do not add artwork or APK.
