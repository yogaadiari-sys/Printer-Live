# TASK 1 — Geometri Kertas, Mapping Artwork, dan Curl

Status: **Tahap 1 belum selesai/diterima. Tahap 2 belum dimulai.** Pendekatan B sedang disiapkan pada branch eksperimen terisolasi; belum ada source implementation pada branch tersebut.

## Repository dan acuan

- Repository: yogaadiari-sys/Printer-Live.
- Branch Run #71 yang dibekukan: m2/task1-grid-canvas2d-clean-20270102, HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d.
- Baseline pemulihan bersih: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65, branch m2/task1-paper-surface-rebuild-20270102. Branch ini tidak boleh diubah.
- Branch eksperimen B: m2/task1-approach-b-artwork-mesh-20270102, dibuat langsung dari SHA baseline yang sama.
- Baseline pembanding: 40c493bc9db722150f525aff672908ae596ce8da.
- Grid acuan pengguna: Library /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp, WEBP RGB 1536×1536.
- Seluruh 165 titik helper grid 15×11 telah diperiksa terhadap perpotongan garis grid pada acuan. Data koordinat helper valid sebagai hasil ukur; fungsi translasi Y seragam di checkpoint bukan deformasi final.
- Background resmi, komposisi statis Run #53, layout T1–T6 V3, Large+ V2, Dedication V2, dan anchor/standby mekanisme v2 harus dipertahankan.

## Dua tahap geometri — tetap dua tahap

### Tahap 1 — grid dan pembuktian mapping permukaan/curl

Tahap ini memvalidasi bagaimana raster artwork transparan dapat tampak tercetak pada bidang kertas dan mengikuti kontur curl. Kandidat yang diuji lebih dahulu adalah pendekatan B: satu raster artwork transparan dipetakan melalui satu 2.5D textured mesh di Canvas 2D, sementara gambar background resmi tetap menjadi bitmap statis yang tidak diubah.

Uji menggunakan grid dan pola diagnostik, bukan mengubah desain artwork Run #53. Buktikan perspektif, mapping koordinat material, foreshortening, kontinuitas, shading, dan occlusion. Hasil akhir harus memperlihatkan kartu terakhir tetap terlihat di kotak oranye muka curl sementara kartu-kartu sebelumnya masuk ke balik body dan menghilang.

Pendekatan B merupakan eksperimen, bukan solusi yang sudah diterima. Jika menghasilkan tampilan sticker, melayang, distorsi, seam, atau tidak dapat menjaga perilaku kartu terakhir, tolak pendekatan itu dan mulai percobaan berikutnya dari baseline bersih yang sama. Tidak perlu membuat clean plate untuk pendekatan B dan jangan mengedit background resmi.

PNG wajib berasal dari painter runtime aktual yang akan dipakai aplikasi. Tampilkan grid, komposit idle, transisi, muka curl, occlusion, beberapa posisi feed, dan posisi akhir. Seluruh PNG diinspeksi satu per satu sebelum pengguna menilai.

### Tahap 2 — integrasi artwork statis Run #53

Tahap 2 hanya dimulai setelah Tahap 1 diterima pengguna. Integrasikan artwork Run #53 tanpa menggambar ulang atau mengubah layout, foto, font, teks, ornamen, bingkai, ukuran, atau rasio. Gunakan mapping yang diterima untuk satu raster artwork komposit; verifikasi proporsi, keterbacaan, detail, tekstur visual, curl, dan occlusion dengan PNG runtime aktual.

Gerakan mencetak baru boleh dimulai setelah Tahap 1 dan Tahap 2 diterima.

## Perilaku feed dan kartu — keputusan pengguna

- Setelah seluruh slot satu lembar aktif selesai dicetak, printhead/rakitan kembali ke posisi standby. Baru sesudah return selesai, satu feed dilakukan.
- Kartu terakhir yang dicetak pada lembar itu tetap terlihat dan berhenti di muka curl, di dalam kotak oranye MUKA CURL / LENGKUNG DEPAN; tepi teratas kartu tidak boleh melewati batas atas kotak, sekitar Y=1300.
- Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir bergerak menuju body, tertutup secara progresif, lalu menghilang di balik body printer.
- Jangan membuat seluruh lembar atau kartu terakhir menghilang. Kartu terakhir dapat mengikuti kontur curl dan sebagian tertutup sesuai bentuk bibir, tetapi harus tetap terlihat pada posisi akhir.
- Tidak ada lengkungan balik keluar pada akhir jalur.
- Kartu tidak boleh tampak sebagai stiker datar, melayang, menembus kertas, melebar, terpotong tidak wajar, atau berubah proporsi.

## Hasil Run #71 — ditolak

- Run #71 SUCCESS untuk formatter/analyzer/30 tes, tetapi preview visual tidak diterima.
- Semua node memakai translasi Y seragam, sehingga mesh tidak membentuk deformasi yang benar.
- Clean plate sintetis dan crop occlusion Run #71 belum diterima; jangan port kode atau aset percobaan tersebut.
- Artifact pfp-m2-visual-previews-71, ID 18453297723, hanya rekam jejak kegagalan.
- Tidak ada APK/performa perangkat dari Run #71.

## Performa, source, dan batas integrasi

- Pertahankan satu Canvas 2D, satu renderer, satu controller/timebase/Ticker, dan satu jalur gambar.
- PrinterArtworkComposer sudah bisa menyiapkan raster transparan 1536×1536 sebelum animasi. Pertahankan komposer dan artwork Run #53; jangan redraw.
- PrinterStage saat checkpoint masih menggambar artwork sebagai gambar datar; mesh belum diintegrasikan.
- PrinterEngineCanvas sudah memiliki satu controller/Ticker, tetapi perlu menerima hasil resolver frame. Jangan menambah controller/Ticker kedua.
- Background resmi dipertahankan sebagai gambar statis. Pendekatan B hanya memetakan raster artwork transparan; tidak membuat clean plate, tidak menghapus kertas dari latar, dan tidak mengedit/me-render ulang gambar printer.
- Load/decode raster dan aset sekali, lalu cache. Jangan decode, membuat bitmap, parse JSON, atau menyusun ulang artwork setiap frame.
- Per frame cukup menghitung posisi titik/mesh yang dibutuhkan dan operasi gambar terukur. Hindari blur, saveLayer, dan efek mahal tanpa manfaat nyata.
- Jangan mengklaim APK ringan/lancar tanpa pengukuran nyata pada perangkat sasaran.

## Gate dan cara kerja

- Tahap 1/2 PNG-only. BUILD_APK=false; jangan memakai [device-eval].
- Setiap pendekatan dikerjakan pada branch terisolasi dari SHA d43810d. Baseline tidak menerima commit percobaan.
- Satu batch koheren → audit source/import/asset/test/workflow/generator/PNG → satu commit → satu Actions validation.
- Dokumentasi-only tidak memerlukan Actions. Jangan membuat micro-commit atau Actions berulang untuk kesalahan preflight.
- Jangan mengubah source main, M1, Task 2/3, M3/M4, atau mekanisme standby/anchor v2.


## Keputusan terbaru — paper-surface-first (2 Januari 2027)

Arah aktif Task 1 adalah **Pendekatan C: selesaikan geometri dan material permukaan kertas dahulu, baru tempatkan artwork**. Bagian lama dokumen yang menyebut Pendekatan B sebagai kandidat aktif atau mengarahkan pre-projection artwork ke artboard telah superseded oleh keputusan ini.

- Branch aktif: m2/task1-approach-c-paper-surface-first-20270102, dibuat langsung dari SHA baseline d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Source branch C belum diubah.
- Branch baseline m2/task1-paper-surface-rebuild-20270102 tetap di d43810d dan tidak boleh menerima implementasi percobaan.
- Branch B m2/task1-approach-b-artwork-mesh-20270102 berakhir pada dd8b0d237da589741c84a751c2845e6f64ffeee1 dan dihentikan/superseded. Actions 53279546557 gagal saat flutter analyze; test dan ekspor PNG tidak berjalan. Jangan menambal atau port B ke C.
- Tahap 1 membangun mesh satu permukaan kertas dalam koordinat material/lokal, dengan UV/material mapping kontinu. Gunakan grid/pola diagnostik dan tekstur kertas saja; jangan gunakan raster artwork yang sudah diproyeksikan ke artboard.
- Tekstur kertas bersumber dari media kertas pada gambar statis resmi. Gambar background resmi tidak diedit. Mesh harus mereproduksi posisi/kontur/perspektif kertas pada idle dan menutup seluruh area kertas statis tanpa offset, ghost, double-paper atau seam.
- Jika deformasi membuka meja yang sebelumnya tertutup, jangan mengarang meja. Buktikan dahulu kebutuhan layer environment/clean plate dari aset nyata.
- Tahap 2 baru dimulai setelah Tahap 1 diterima: tempatkan artwork asli Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Satu mesh permukaan memetakan tekstur kertas dan artwork ke layar.
- Perilaku akhir tetap: kartu terakhir terlihat dan berhenti di muka curl dalam kotak oranye dengan batas atas sekitar Y=1300; kartu sebelumnya masuk ke balik body dan menghilang progresif.
- Tetap satu Canvas renderer, satu controller/timebase/Ticker, cache texture, PNG-only, BUILD_APK=false, tanpa [device-eval]. Jika C gagal, bekukan branch dan mulai pendekatan berikutnya dari SHA baseline d43810d.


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
