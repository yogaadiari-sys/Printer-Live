# TASK1_APPROACH_EXPERIMENTS — Isolasi metode Task 1

Setiap pendekatan eksperimen dibuat pada branch terpisah dari baseline immutable yang sama.

## Baseline immutable

- SHA d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65.
- Branch m2/task1-paper-surface-rebuild-20270102; jangan commit eksperimen.
- Baseline bukan kosong: berisi helper grid 15×11/165 titik dan tes Run #66. Titik terukur sudah dicocokkan dengan referensi; jangan ukur ulang tanpa bukti titik tertentu salah.
- Baseline pembanding sebelum helper grid: 40c493bc9db722150f525aff672908ae596ce8da.

## Daftar metode

| Metode | Branch | Base | Status |
|---|---|---|---|
| Run #71 — grid translasi seragam | m2/task1-grid-canvas2d-clean-20270102 | Riwayat sendiri | Ditolak visual; freeze. |
| B — mesh pada artwork pre-projected | m2/task1-approach-b-artwork-mesh-20270102 | d43810d | Dihentikan/superseded pada dd8b0d2; jangan port. |
| C — paper-surface-first | m2/task1-approach-c-paper-surface-first-20270102 | d43810d | Aktif; idle reconstruction lulus Run #82; Tahap 1 dinamis masih dikerjakan. |
| D — metode alternatif | Belum dibuat | Harus d43810d | Tidak diperlukan saat ini; hanya bila C terbukti gagal. |

## C — fondasi aktif

- Screen grid 15×11/165 titik terukur.
- Koordinat material lokal 1536×1187 dipisahkan dari koordinat screen.
- Official background di-unwrap satu kali menjadi material texture lokal.
- Mesh unwrap/projection, vertices, shader, texture dan boundary dipakai ulang/cache.
- Satu PrinterStagePainter Canvas; source tidak membuat renderer kedua.
- Artwork, feed/deformasi dinamis, underside dan body occlusion belum diimplementasikan/diterima.

## Temuan split dan perbaikan komposit Run #78–#82

- Dua map cache: high-frequency base residual dan low-frequency illumination; Gaussian sigma 5; [220,210,190] adalah headroom encoding, bukan albedo fisik.
- Run #78 #53288015232: MAE 25.504; gagal idle pixel gate.
- Run #79 #53289096515: sampling single-texture terukur baik (MAE 0.0493), composite masih 25.504. Penyebab global ditemukan pada pemakaian drawVertices.blendMode: itu mencampur warna vertex dengan shader, bukan menggabungkan shader pass.
- Run #80 #53289509385 dan #81 #53289806649: Paint.blendMode=modulate langsung pada setiap segitiga menimbulkan pengalian berulang pada shared mesh vertices; maksimum 61. Gate max 32 tetap dipertahankan.
- Source final saat ini 38eefb1c41e17e317395498760e3d66edebd4a09: illumination dirasterisasi dahulu pada nested saveLayer dengan src, lalu hasil layer dimodulate sekali terhadap base ketika restore.
- Run #82 #53290243791: formatter/analyzer lulus; 33 tests passed; pixel gate lulus. Composite MAE 0.262744086808187, P95=1, P99=1, max=20. Artifact ID 18462198138.
- Artifact #82 adalah bukti idle reconstruction, bukan penerimaan visual keseluruhan Tahap 1.
- Jangan mengulang patch blending Run #80/#81 atau mengubah thresholds yang kini telah lulus.

## Pekerjaan C berikutnya

Lanjutkan di branch C pada SHA 38eefb1c dengan geometri permukaan dinamis, bukan metode baru:

1. Audit video referensi Library Screenrecorder-2026-12-10-05-44-04-957.mp4.
2. Periksa gambar Mekanisme Printer di Atas Meja Kayu.png sebagai kandidat backing tanpa kertas dan ukur registrasinya ke background resmi sebelum dipakai.
3. Bangun kontinuitas mesh flat → transition → curl face → underside → masuk di balik body.
4. Paper terus feed/masuk ke belakang printer dan hilang tertutup body; tidak ada fold-back/curl balik keluar.
5. Uji PNG dari painter produksi pada beberapa posisi feed; nilai sambungan, shading, lebar, perspective, backing, underside dan occlusion.
6. Tahap 1 tanpa artwork final. Kartu terakhir di Tahap 2 nanti tetap di muka curl dengan batas atas sekitar Y=1300; kartu sebelumnya lenyap progresif.

## Aturan

1. Metode baru dibuat langsung dari SHA d43810d, bukan dari branch eksperimen lain.
2. Jika C terbukti gagal, bekukan sebagai rekam jejak; jangan ubah branch gagal menjadi metode berbeda.
3. Jangan mengubah baseline, main/M1, Run #71, branch B atau arsip.
4. Satu Canvas, satu controller/timebase/Ticker, cache semua resources; tidak ada decode/komposisi bitmap besar per frame.
5. Preview PNG memakai test() async biasa dan PrinterStagePainter produksi melalui Canvas(PictureRecorder); tidak memakai widget scheduler.
6. PNG-only, BUILD_APK=false, tanpa [device-eval]. CI SUCCESS bukan persetujuan visual/performa.

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

### Run #83 — UV feed-only probe

The experiment leaves every screen vertex and the measured paper boundary unchanged, while shifting UVs by a normalized offset. This is useful only to check material sampling direction. Visual export confirms it does not reproduce a sheet feeding through a fixed printer: no moving silhouette, physical curl deformation, underside, or progressive body occlusion. Do not repeat this UV-only approach as the next implementation.
