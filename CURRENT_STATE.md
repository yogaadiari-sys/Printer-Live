# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status utama

- Repository resmi: yogaadiari-sys/Printer-Live.
- M1 selesai. M2 Task 1 Free/Gift Small aktif.
- Task 1 Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai. Gerakan mencetak belum boleh dimulai.
- Run #71 lulus formatter/analyzer/30 tes, tetapi hasil visual ditolak. Tidak ada APK atau pengukuran perangkat dari run tersebut.
- Dokumentasi eksperimen dan baseline diselaraskan. Tidak ada perubahan source aplikasi, commit implementasi, atau Actions akibat pembaruan dokumentasi ini.

## Branch dan checkpoint

| Branch/ref | HEAD / SHA | Status |
|---|---|---|
| main | 7e2c5e644804e55628722ac25c6a2779eb4aac04 | README status C dan hasil idle mesh diperbarui; source aplikasi M1 tetap tidak berubah. |
| project-notes | Periksa live HEAD | Dokumen status dan keputusan proyek. |
| m2/task1-grid-canvas2d-clean-20270102 | 826884467a72cf627e6c5b4b949d2344aea39a4d | Implementasi Run #71 ditolak visual; bekukan. |
| m2/task1-paper-surface-rebuild-20270102 | d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Baseline pemulihan bersih yang dibekukan; jangan commit percobaan. |
| m2/task1-approach-b-artwork-mesh-20270102 | dd8b0d237da589741c84a751c2845e6f64ffeee1 | Eksperimen B dihentikan/superseded; Actions 53279546557 gagal analyzer. Jangan port. |
| m2/task1-approach-c-paper-surface-first-20270102 | d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Branch aktif C paper-surface-first; source belum diubah. |
| Baseline pembanding | 40c493bc9db722150f525aff672908ae596ce8da | Leluhur sebelum helper grid Run #66. |
| archive/rejected-m2-task1-attempt-20270102 | 4d6e884303bc26dde3867d6463d2ea55daeb7c33 | Arsip percobaan; jangan port implementasi. |
| m2/engine-player-foundation-20270101 | cd5f5d52ddc61222b4ab3a819a1d17c8b797eb9e | Percobaan lama; jangan port implementasi. |

## Audit grid dan source

- File acuan: Library /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp, WEBP RGB 1536×1536.
- Seluruh 165 titik helper grid 15×11 telah diperiksa overlay terhadap titik persilangan garis pada gambar asli. Data koordinat helper pada checkpoint dapat dipertahankan.
- Tes lama memeriksa jumlah titik, triangle winding, corner lookup, dan pembuatan vertices. Tes tersebut tidak membuktikan deformasi final atau perilaku feed.
- PrinterPaperSurfaceGrid.buildVertices() pada checkpoint hanya memberi translasi Y seragam; jangan gunakan sebagai deformasi final.
- PrinterArtworkComposer sudah dapat menyiapkan satu raster artwork transparan 1536×1536 sebelum animasi.
- PrinterStage masih menggambar artwork dengan drawImageRect secara datar; mesh artwork belum terintegrasi.
- PrinterEngineCanvas memiliki satu SingleTickerPrintController/Ticker, tetapi masih memerlukan resolver frame. Jangan menambah controller/Ticker kedua.
- main.dart pada branch M2 saat ini membuka layar pengaturan antrean; stage/engine belum terintegrasi ke layar aplikasi utama.
- Background runtime resmi tetap satu bitmap yang menyatukan printer, meja, kertas, dan curl. Pendekatan B tidak memerlukan clean plate dan tidak boleh mengedit background ini.

## Run #71

- Workflow run ID 53267999723; hasil teknis SUCCESS untuk formatter/analyzer/30 tes.
- Source commit pemicu 398a683bcdf719bfbb48252d25279b4309da4028; workflow auto-sync final HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d.
- Artifact pfp-m2-visual-previews-71, ID 18453297723, berisi 32 PNG.
- Visual ditolak: implementasi hanya menggeser seluruh titik dengan offset Y seragam; tidak membentuk permukaan kontinu. Rekonstruksi meja sintetis dan crop occlusion juga tidak diterima.
- Jangan menambal, melanjutkan, cherry-pick, atau force-reset branch Run #71.

## Perilaku feed/kartu yang benar

- Setelah semua slot satu lembar aktif selesai dicetak, printhead/rakitan kembali ke standby. Setelah return selesai, satu feed dilakukan.
- Kartu terakhir yang dicetak pada lembar aktif tetap terlihat dan berhenti di muka curl dalam kotak oranye, dengan batas atas maksimal sekitar Y=1300.
- Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir ikut bergerak menuju body, tertutup progresif, lalu menghilang di balik body.
- Bukan seluruh lembar/kartu yang langsung hilang. Kartu terakhir tidak boleh ikut menghilang. Tidak ada balik keluar di ujung jalur.
- Kartu harus tampak tercetak menyatu dengan kertas dan mengikuti kontur/perspektif curl.

## Strategi eksperimen terisolasi

- Baseline untuk seluruh pendekatan: SHA d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Branch m2/task1-paper-surface-rebuild-20270102 menjadi salinan bernama untuk baseline dan harus tetap bersih.
- Eksperimen B hanya dikerjakan pada m2/task1-approach-b-artwork-mesh-20270102, yang dibuat langsung dari SHA baseline.
- B adalah eksperimen, belum diputuskan berhasil/diterima. PNG Tahap 1 harus menilai apakah ilusi artwork yang tercetak pada kertas dan mengikuti curl cukup realistis, termasuk kartu terakhir tetap terlihat dan kartu sebelumnya menghilang di balik body.
- Bila B gagal, biarkan branch B sebagai arsip percobaan dan buat branch pendekatan lain langsung dari SHA baseline yang sama. Jangan menambal B untuk mengubahnya menjadi pendekatan lain.
- Semua implementasi tetap pada branch eksperimen terpisah; tidak mengubah main, M1, baseline, Run #71, atau branch eksperimen lama.

## Dua tahap dan gate

1. Tahap 1: validasi grid, mapping permukaan dan curl, mesh artwork diagnostik, perspektif, kontinuitas visual, clipping/occlusion, serta posisi feed sampai kondisi akhir. PNG wajib dari painter runtime aktual.
2. Tahap 2: setelah Tahap 1 diterima, integrasikan artwork statis Run #53 tanpa menggambar ulang desain. Gunakan mapping yang telah diterima dan verifikasi proporsi, tekstur, curl, serta occlusion.

Gerakan mencetak tidak dimulai sebelum Tahap 1 dan Tahap 2 diterima. Tahap geometri PNG-only: BUILD_APK=false, tanpa [device-eval].

## Performa dan Actions

- Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu jalur render. Load/decode dan cache raster/texture sebelum animasi.
- Tidak ada decode, pembuatan bitmap, atau komposisi ulang artwork setiap frame.
- Tidak menambah engine 3D, physics penuh, renderer/controller/Ticker kedua, blur/saveLayer atau efek mahal tanpa kebutuhan terukur.
- Sebelum commit: audit import, tipe, formatter, analyzer, seluruh tests/fixtures, asset manifest/archive, integrasi painter, workflow dan ekspor PNG.
- Satu batch implementasi koheren, satu commit, satu Actions validation. Dokumentasi-only tidak memerlukan Actions.
- Jangan klaim FPS/RAM/APK ringan sebelum pengukuran nyata pada perangkat sasaran.


## Keputusan aktif — paper-surface-first (2 Januari 2027)

Arah Task 1 kini Pendekatan C. Selesaikan geometri dan material permukaan kertas terlebih dahulu, menggunakan koordinat material/lokal dan grid/pola diagnostik. Jangan memakai artwork yang sudah diproyeksikan ke artboard pada Tahap 1. Background resmi tidak diedit. Pada posisi idle, mesh kertas harus menutup persis area kertas yang sudah ada pada background agar tidak timbul double-paper/ghost/seam. Jika deformasi membuka meja yang sebelumnya tertutup, jangan mengarang meja; buktikan kebutuhan dan sumber layer lingkungan terlebih dahulu. Artwork Run #53 baru ditempatkan pada koordinat material yang sama setelah geometri disetujui.

Branch aktif C: m2/task1-approach-c-paper-surface-first-20270102 dari d43810d. Branch B: dd8b0d2, eksperimen dihentikan. Actions 53279546557 gagal di flutter analyze; test dan PNG tidak dijalankan. Jangan menambal/port B ke C. Baseline m2/task1-paper-surface-rebuild-20270102 tetap tidak berubah di d43810d.


## Implementasi C — status kerja 2 Januari 2027

- Branch aktif C: `m2/task1-approach-c-paper-surface-first-20270102`.
- Commit implementasi awal: `c7f2a591904eeed9da10a07aae8b9a80687cf301`.
- Commit perbaikan kompatibilitas test fixtures: `a9eaf3cf1204fad38da376c8e519bacac549c49b` (HEAD aktif saat catatan ini dibuat).
- Branch baseline `m2/task1-paper-surface-rebuild-20270102` tetap `d43810d`; tidak ada source berubah di baseline. Branch B tetap beku di `dd8b0d2`.
- Source C saat ini memisahkan koordinat lokal/material kertas dari koordinat layar berdasarkan grid ukur 15×11; membangun unwrap mesh dan projection mesh; membuat tekstur lokal dari piksel kertas dalam background resmi satu kali saat `PrinterStageImages.load`; menyimpan texture, shader, mesh dan boundary path untuk dipakai ulang; serta menggambar permukaan dengan painter `PrinterStage` yang sama.
- Grid helper Run #66 dipertahankan sebagai data pengukuran; fungsi translasi uniform lama `buildVertices(feedOffsetY)` sudah dihapus dari C.
- Belum ada artwork kartu di jalur C. Belum ada deformasi/feed animasi atau penerimaan visual Tahap 1. Implementasi ini merupakan fondasi mapping paper-surface, bukan geometri final yang sudah disetujui.
- Actions Run #74: `53280995948`, head `a9eaf3c`. Formatter, Flutter setup, dependency resolution, dan `flutter analyze` sudah SUCCESS. Saat catatan ini dibuat, `flutter test` masih IN_PROGRESS; belum ada artifact PNG. `BUILD_APK=false`; APK tidak dibangun.
- Run #73 pada `c7f2a59` gagal analyzer karena helper import dan dua resource material diwajibkan oleh fixture synthetic lama. Kedua masalah diperbaiki pada `a9eaf3c`; jangan mengulang error tersebut.
- Setelah Run #74 selesai, periksa artifact PNG satu per satu: idle-grid dari painter runtime, paper-material-unwrapped, dan curl-detail. Periksa apakah kertas cocok dengan latar statis, tidak double/ghost/seam, dan tekstur tidak blur/warp. Jangan anggap tahap geometri diterima hanya karena CI lulus.


## Aturan tes visual Task 1 — wajib async biasa

- Semua tes diagnostik/ekspor PNG untuk geometri kertas wajib memakai `test('...', () async { ... })`, bukan `testWidgets`.
- Jangan memakai fake widget scheduler, `pumpWidget`, `tester.runAsync`, `RenderRepaintBoundary.toImage`, atau capture berbasis widget test. Pendekatan tersebut berulang kali macet pada pengujian sebelumnya.
- Untuk PNG painter runtime, panggil kelas `PrinterStagePainter` produksi secara langsung pada `Canvas(PictureRecorder)`, lalu gunakan `Picture.toImage` dan encode PNG. Ini tetap painter yang sama dengan runtime aplikasi, bukan renderer alternatif.
- Hindari tes widget tambahan hanya untuk mengambil screenshot. Satu async test boleh menghasilkan semua bukti PNG yang dibutuhkan.
- Pada HEAD branch C `f2b65aecf00e6486a27c23090ce0a5ce1976c5cb`, file `printer_paper_surface_material_preview_test.dart` sudah memakai pola ini. Run #74 `53280995948` masih menjalankan commit sebelumnya `a9eaf3c`, yang memiliki testWidgets lama; hasil run tersebut bukan validasi tes async terbaru.


## Checkpoint tes async dan CI terbaru — 2 Januari 2027

- HEAD eksperimen C terbaru: `029f9d4beccd5880cd79ef47b1a74c659861786f`.
- Semua tes yang menghasilkan preview atau menguji komposisi/pemetaan Task 1 memakai `test()` async biasa, bukan `testWidgets`: `printer_paper_surface_material_preview_test.dart`, `printer_visual_preview_test.dart`, dan `printer_artwork_composer_test.dart` untuk pemeriksaan painter.
- Ekspor PNG memanggil `PrinterStagePainter` produksi langsung pada `Canvas(PictureRecorder)`. Tidak menggunakan fake widget scheduler, pump, tester.runAsync, atau RenderRepaintBoundary.toImage.
- Widget tests yang tersisa adalah `printer_engine_canvas_test.dart` (menguji lifecycle Ticker/engine widget) dan `queue_settings_screen_test.dart` (menguji UI pengaturan). Jangan menambah widget tests untuk mengambil preview.
- Run #74 `53280995948` menjalankan commit lama `a9eaf3c`, yang sebelum perubahan async terakhir; pada checkpoint ini masih `in_progress` di `flutter test`.
- Run #75 `53282012228` untuk commit terbaru `029f9d4` sudah dibuat dan `pending`, menunggu concurrency group branch C. Ini satu validasi untuk tes async terbaru; jangan membuat run tambahan.
- Formatter dan analyzer pada Run #74 sudah SUCCESS. Run itu bukan bukti test terbaru lulus.
- BUILD_APK=false, tanpa [device-eval], APK tidak dibangun.


## Checkpoint hasil implementasi awal C dan inspeksi PNG — 2 Januari 2027

### Branch, commit dan CI

- Branch aktif C: `m2/task1-approach-c-paper-surface-first-20270102`.
- HEAD setelah sinkronisasi formatter oleh Actions: `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- Baseline pemulihan `m2/task1-paper-surface-rebuild-20270102` tetap tepat di `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. Branch Run #71 dan eksperimen B tidak diubah.
- Run #76: `53282350372`, SUCCESS. Formatter lulus, Flutter analyzer lulus, **33 tests passed**, preview artifact berhasil diunggah.
- Artifact: `pfp-m2-visual-previews-76`, ID `18458094821`, 21 file, sekitar 21.7 MB. PNG geometri berada di `paper-grid-preview/approach-c/`.
- `BUILD_APK=false`; tidak ada APK dan tidak ada `[device-eval]`.
- Tes preview/komposer/geometri Task 1 memakai `test()` async biasa dan memanggil `PrinterStagePainter` produksi langsung lewat `PictureRecorder`. Jangan kembalikan `testWidgets`, `tester.runAsync`, atau `RenderRepaintBoundary.toImage` untuk ekspor PNG. Widget test tersisa hanya untuk lifecycle Ticker/engine dan UI pengaturan.

### PNG aktual yang telah diperiksa satu per satu

1. `paper-surface-idle-grid.png` (1536×1536): dibuat langsung dari `PrinterStagePainter` runtime. Overlay grid mengikuti bidang kertas, transisi dan kontur curl pada background resmi. Tidak terlihat offset, ghost, atau kertas ganda yang jelas pada posisi idle.
2. `paper-material-unwrapped.png` (1536×1187): tekstur lokal hasil unwrap dari piksel kertas background resmi. Tekstur masih membawa gradien terang-gelap pencahayaan muka curl; gradien itu belum dipisahkan dari albedo/material intrinsik. Jangan menganggapnya tekstur kertas final untuk animasi sebelum pencahayaan dan material dipisahkan/ditangani dengan benar.
3. `paper-surface-curl-detail.png` (1536×536): crop dari output painter runtime yang sama; detail mesh/grid mengikuti bidang depan, muka curl dan bibir bawah pada gambar idle.

Preview di atas membuktikan **pemetaan statis pada posisi idle saja**. Itu bukan persetujuan visual seluruh Tahap 1. Belum ada PNG untuk posisi feed, transisi selama feed, underside dinamis, kartu terakhir tetap di kotak oranye, kartu sebelumnya tertutup body secara progresif, atau hilang di balik body. Tahap 1 tetap belum selesai/diterima; Tahap 2 belum boleh dimulai; gerakan mencetak belum boleh dimulai.

### Status teknis C

- Koordinat lokal/material kertas dipisah dari koordinat layar menggunakan grid 15×11 yang telah diukur.
- Tekstur lokal dibangun satu kali dari background resmi; mesh/shader/boundary dipakai ulang oleh satu Canvas painter.
- Background resmi tidak diedit. Pada idle, tekstur/mesh kembali memetakan ke kontur kertas yang sama.
- Hasil unwrap menunjukkan pencahayaan/shading curl ikut tersimpan dalam tekstur material. Ini harus diperhitungkan sebelum membuat feed dinamis agar efek cahaya tidak tampak ikut berjalan bersama material secara tidak alami.
- Belum ada feed/occlusion dinamis. Lanjutkan hanya di branch C; baseline `d43810d` tetap tidak disentuh.
- Commit formatter otomatis dari Actions tercatat pada HEAD `fd22b43`; tidak mengubah arsitektur atau mengaktifkan APK.
