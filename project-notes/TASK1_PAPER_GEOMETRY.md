# TASK 1 — Geometri dan material permukaan kertas

Status: **Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai.**

## Acuan dan aset

- Background resmi `PFP_Printer_Static_Background_With_Paper.png`, 1536×1536. Jangan edit/ganti/desain ulang.
- Grid reference `Task1_Paper_Surface_Grid_Reference.webp`, 1536×1536.
- Helper grid 15×11/165 titik sudah diverifikasi terhadap persilangan garis grid. Jangan ulang ukur tanpa bukti titik tertentu salah.
- Baseline: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, immutable.
- Branch C aktif: `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.

## Fondasi C yang sudah ada

- Screen grid berdasarkan 165 titik hasil pengukuran.
- Koordinat material lokal 1536×1187 terpisah dari koordinat layar.
- Mapping unwrap dari background resmi dan projection ke permukaan melalui satu mesh.
- Material texture, shader, vertices dan boundary disiapkan/cache; satu `PrinterStagePainter` Canvas.
- Idle grid tampak selaras dengan kontur kertas statis.
- Material unwrapped masih menyimpan gradien lighting/shadow foto pada area curl bawah; bukan albedo bersih.

## Tahap 1 — permukaan/material tanpa artwork

Seluruh bagian berikut satu rangkaian kerja koheren; bukan micro-task atau rangkaian approval terpisah:

1. Pisahkan/estimasi base paper appearance (warna/grain) dari illumination, shadow dan occlusion yang tertanam pada foto.
2. Rekonstruksi idle dari base material + shading map; bandingkan terhadap background resmi pada mask kertas. Hindari offset, ghost, double-paper, seam, blur, perubahan warna atau repetisi tekstur terlihat.
3. Pastikan mapping material kontinu pada bidang datar, transisi, muka curl dan underside.
4. Bentuk perubahan shading sesuai permukaan dan feed. Hindari shadow foto yang berjalan bersama tekstur.
5. Buktikan body/curl occlusion sepanjang feed. Jika area meja yang tadinya tertutup kertas terbuka, buktikan kebutuhan layer backing dari aset asli; jangan mengarang meja.
6. Uji akhir feed: kartu terakhir nantinya tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya masuk ke balik body. Tahap 1 boleh memakai marker/grid diagnostik tanpa artwork.
7. Ekspor PNG dari painter runtime aktual di idle, transisi, curl, underside, posisi feed dan occlusion; periksa setiap file.

**Batas pengetahuan:** satu gambar menggabungkan reflectance, illumination dan shadow. Pemisahannya tidak unik tanpa asumsi. Gunakan patch flat hanya bila representatif, atau estimasi low-frequency illumination yang diuji ke source; jangan mengarang albedo dan jangan memakai image generation. Jika satu gambar tak cukup, laporkan batasnya dan uji kandidat secara terukur.

### Bukti Run #76

Run `53282350372` SUCCESS; 33 tests; artifact `18458094821`. Tiga PNG: idle grid 1536×1536, unwrapped 1536×1187, curl detail 1536×536. Idle mapping terlihat sesuai; unwrapped texture menunjukkan gradien shadow/lighting yang kuat. Belum ada feed dinamis/underside/occlusion dinamis. CI bukan penerimaan Tahap 1.

## Tahap 2 — artwork Run #53 (belum dimulai)

Hanya setelah Tahap 1 diterima:
- Pertahankan desain/font/foto/teks/frame/ornament/layout/rasio Run #53.
- Composer harus menempatkan artwork pada koordinat material/lokal kertas. Jangan proyeksikan artwork ke artboard terlebih dahulu lalu warp untuk kedua kalinya.
- Paper texture dan artwork memakai surface mapping yang sama.
- Buktikan proporsi, ketajaman, keterbacaan, curl dan occlusion melalui PNG runtime.

## Perilaku feed/kartu

Setelah seluruh slot satu lembar selesai dicetak, printhead kembali standby, lalu satu feed terjadi. Kartu terakhir tetap terlihat di muka curl dalam kotak oranye, batas atas sekitar Y=1300. Kartu-kartu sebelumnya bergerak menuju body, tertutup progresif, lalu hilang. Tidak ada lengkungan balik keluar.

## Performa dan tes

Satu Canvas, satu renderer, satu controller/timebase/Ticker, satu jalur gambar. Cache resource; tidak ada decode/komposisi bitmap per frame, engine 3D/physics penuh atau renderer/ticker kedua.
Tes preview wajib `test()` async biasa dan memanggil `PrinterStagePainter` produksi pada `Canvas(PictureRecorder)`. Jangan `testWidgets`/widget scheduler untuk ekspor PNG. PNG-only, `BUILD_APK=false`, tanpa `[device-eval]`.


## Checkpoint Run #82 — idle material reconstruction lulus (2 Januari 2027)

- Source aktif: branch m2/task1-approach-c-paper-surface-first-20270102, SHA 38eefb1c41e17e317395498760e3d66edebd4a09.
- Baseline immutable: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65.
- Run #78 MAE 25.504; diagnosis Run #79 menemukan sampling unwrap tunggal sudah akurat, tetapi compositor dua shader salah.
- Run #80–#81 menunjukkan blend per pemanggilan segitiga mengalikan shared vertices berulang; maksimum 61. Threshold tidak dilonggarkan.
- Koreksi final: illumination seluruh mesh diraster ke nested saveLayer menggunakan src, lalu nested layer dimodulate satu kali pada restore terhadap base layer.
- Run #82 ID 53290243791: formatter/analyzer SUCCESS; 33 tests passed; artifact SUCCESS; keseluruhan run SUCCESS. Composite MAE 0.262744086808187, P95=1, P99=1, max=20 (gate tetap MAE<1.5, P95≤4, P99≤8, max≤32).
- Artifact pfp-m2-visual-previews-82, ID 18462198138: empat preview layer, raw unwrap, mask dan laporan metrik per zona. Ini membuktikan idle pixel reconstruction pada painter produksi, bukan penerimaan visual Tahap 1.
- Tidak ada APK; BUILD_APK=false; tidak ada device evaluation.

## Lanjutan Tahap 1 — pekerjaan untuk chat baru

Idle reconstruction tidak perlu diulang. Lanjutkan seluruh geometri permukaan dinamis tanpa artwork:

1. Analisis video Library Screenrecorder-2026-12-10-05-44-04-957.mp4 untuk jalur paper feed, perubahan perspektif, curl/underside dan occlusion oleh printer. Jangan menyalin angka gerak dari video.
2. Evaluasi gambar Library Mekanisme Printer di Atas Meja Kayu.png sebagai calon backing/area meja tanpa kertas. Ukur kecocokan perspective, scale dan registration terhadap background resmi sebelum dipakai; jangan edit/ganti background atau menciptakan meja baru.
3. Lanjutkan permukaan dari bidang datar ke transisi Y≈1220–1300, muka curl Y≈1300–1436, underside dan segmen yang masuk ke balik body.
4. Kertas harus bergerak terus masuk ke belakang printer sampai tertutup dan hilang di balik body. Tidak ada lengkungan balik keluar di ujung grid.
5. Ekspor PNG dari painter produksi pada idle, beberapa posisi feed, transisi, curl, underside, dan occlusion final. Periksa sambungan, lebar lokal, perspektif, tekstur, shading, seam/gap/overlap, backing dan body occlusion.
6. Pertahankan satu mesh/pipeline Canvas 2D dan cache; jangan membuat bitmap besar per frame.
7. Tahap 1 tetap tanpa artwork kartu final. Perilaku kartu menjadi batas Tahap 2: kartu terakhir adalah kelanjutan raster yang sama, terlihat pada muka curl dan tepi atasnya tidak melebihi sekitar Y=1300; kartu sebelumnya tertutup progresif dan menghilang di balik body.

Tahap 2/Run #53 dan gerakan printhead/reveal tetap terkunci sampai Tahap 1 diterima. PNG-only, BUILD_APK=false, tanpa [device-eval].

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

## Run #83 visual findings and next geometry gate

The 10 production-painter PNGs show that the surface image remains fixed in screen space. Only UV sampling shifts. The diagnostic mesh therefore does not demonstrate material points travelling along the paper, a changing curl profile, underside continuation, or body occlusion. Run #83 passes code validation but fails the intended visual purpose of the feed experiment. Next implementation must animate the screen-space surface geometry (while keeping one renderer and cached textures) and must export states that visibly change the paper silhouette/position and occlusion.
