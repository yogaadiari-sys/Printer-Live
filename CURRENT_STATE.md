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
| main | 82e813fa38ba1f3f00f41b29fc2861276e538dac | README status Pendekatan C diperbarui; source aplikasi M1 tetap tidak berubah. |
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
