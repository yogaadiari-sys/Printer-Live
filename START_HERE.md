# START_HERE — PFP Printer Android

## Sumber kebenaran

- Repository resmi: https://github.com/yogaadiari-sys/Printer-Live.
- main berisi source aplikasi M1. Jangan mengubah source M1 atau menggabungkan implementasi M2 ke sana.
- project-notes berisi spesifikasi, keputusan, status, dan instruksi kerja.
- Branch Run #71 yang ditolak: m2/task1-grid-canvas2d-clean-20270102, HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d. Bekukan sebagai rekam jejak.
- Checkpoint pemulihan: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Ini bukan baseline kosong: berisi helper grid 15×11 dan tes Run #66.
- Seluruh 165 titik helper grid telah diperiksa terhadap titik persilangan garis pada gambar referensi asli. Data koordinatnya dapat dipertahankan; fungsi buildVertices dengan translasi Y seragam bukan deformasi final.
- Branch baseline bersih m2/task1-paper-surface-rebuild-20270102 menunjuk tepat ke d43810d. Jangan commit source atau eksperimen ke branch baseline ini.
- Branch B m2/task1-approach-b-artwork-mesh-20270102 berakhir di dd8b0d2 dan dihentikan setelah analyzer gagal; jangan lanjutkan atau port implementasinya.
- Branch C m2/task1-approach-c-paper-surface-first-20270102 dibuat langsung dari d43810d dan menjadi branch eksperimen aktif.
- Baseline pembanding sebelum helper grid: 40c493bc9db722150f525aff672908ae596ce8da.
- Aturan eksperimen: TASK1_APPROACH_EXPERIMENTS.md. Rencana pemulihan: TASK1_RECOVERY_PLAN.md.

## Urutan wajib untuk setiap chat baru

1. Periksa branch list dan HEAD live untuk main, project-notes, branch Run #71, baseline bersih, branch eksperimen aktif, dan branch arsip.
2. Baca README.md pada main.
3. Baca START_HERE.md, CURRENT_STATE.md, TASK1_RECOVERY_PLAN.md, dan TASK1_APPROACH_EXPERIMENTS.md pada project-notes.
4. Baca TASK1_PAPER_GEOMETRY.md, bagian relevan SPEC.md, dan DECISION_LOG.md.
5. Baca M2_MOTION_DESIGN.md, MECHANISM_MAPPING.md, dan MECHANISM_MAPPING_v2.json bila menyentuh mekanisme.
6. Audit source, asset, test, workflow, Actions, dan artifact aktual sebelum mengubah source. Catatan status bukan bukti fitur sudah terintegrasi.

## Status yang tidak boleh disalahartikan

- M1 selesai. M2 Task 1 Free/Gift Small aktif; Tahap 1 geometri belum selesai/diterima. Tahap 2 belum dimulai dan gerakan mencetak belum boleh dimulai.
- Run #71 SUCCESS secara teknis, tetapi hasil visual ditolak. Jangan menambal atau port implementasinya.
- Baseline d43810d dan branch baseline bersih sudah diverifikasi. Helper grid 15×11 cocok dengan seluruh 165 titik persilangan pada file Library Task1_Paper_Surface_Grid_Reference.webp.
- m2/task1-paper-surface-rebuild-20270102 adalah baseline referensi yang dibekukan, bukan branch kerja.
- m2/task1-approach-b-artwork-mesh-20270102 adalah eksperimen terdahulu yang dihentikan; jangan port kodenya.
- m2/task1-approach-c-paper-surface-first-20270102 adalah branch aktif, dibuat langsung dari baseline d43810d; source belum diubah.
- archive/rejected-m2-task1-attempt-20270102 dan m2/engine-player-foundation-20270101 adalah percobaan lama yang dilarang menjadi sumber implementasi.
- Source aplikasi main dan M1 tidak boleh diubah.

## Perilaku produk yang wajib dipertahankan

- Setelah semua slot satu lembar Free/Small selesai dicetak, printhead/rakitan kembali ke standby. Sesudah return selesai, lembar feed satu kali.
- Kartu terakhir yang dicetak pada lembar tersebut tetap terlihat dan berhenti di muka curl, di dalam kotak oranye. Tepi paling atas kartu tidak boleh melewati batas atas kotak (sekitar Y=1300).
- Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir bergerak bersama lembar ke arah body, tertutup secara progresif, lalu menghilang di balik body printer.
- Jangan membuat seluruh lembar/kartu menghilang sekaligus. Jangan membuat kartu terakhir ikut hilang. Tidak ada lengkungan balik keluar pada akhir jalur.
- Kartu mengikuti kontur curl dan tidak terlihat seperti stiker datar, melayang, menembus, atau terdistorsi tidak wajar.

## Pendekatan teknis yang sedang diuji

- Pendekatan C (aktif): selesaikan geometri permukaan kertas dan pemetaan material/teksturnya terlebih dahulu. Jangan memproyeksikan artwork ke artboard sebelum geometri siap. Gunakan grid/pola diagnostik tanpa desain kartu.
- Pendekatan B masih eksperimen, bukan keputusan final dan bukan persetujuan visual. Uji dahulu dengan grid/pola diagnostik di Tahap 1; artwork Run #53 baru diintegrasikan pada Tahap 2 setelah Tahap 1 diterima.
- Pendekatan B tidak memerlukan clean plate dan tidak boleh mengedit, menghapus, memisahkan, atau membuat ulang gambar statis resmi.
- Jika B gagal memenuhi visual/occlusion, biarkan branch B sebagai rekam jejak gagal. Buat branch pendekatan berikutnya dari SHA baseline d43810d, bukan dari branch eksperimen yang gagal.
- Detail perbandingan pendekatan, batas, dan prosedur branch dicatat di TASK1_APPROACH_EXPERIMENTS.md.

## Performa dan validasi

- Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu jalur gambar, serta cache raster/texture yang sudah di-decode. Jangan decode, komposisi ulang, atau membuat bitmap setiap frame.
- Tidak menambah engine 3D, physics engine penuh, renderer/controller/Ticker kedua, atau efek mahal tanpa bukti kebutuhan.
- Kedua tahap geometri PNG-only. BUILD_APK=false, tanpa [device-eval], dan tanpa klaim performa sebelum pengukuran perangkat pada gate yang sesuai.
- Satu batch implementasi koheren → audit lengkap → satu commit → satu Actions validation. Dokumentasi saja tidak memerlukan Actions.
- PNG untuk persetujuan harus berasal dari painter runtime aktual yang dipakai aplikasi dan seluruh file diperiksa satu per satu.

## Batas proyek

- Pertahankan background resmi, komposisi statis Run #53, layout T1–T6 V3, Gift Large+ V2, Dedication V2, dan geometri/anchor mekanisme v2.
- Task 2/3, M3, dan M4 bukan pekerjaan aktif.
- commonMsgIdVerified=false; Gift LIVE produksi dan auto-print tetap fail-closed.
- Perbarui CURRENT_STATE.md dan dokumen terkait setiap kali status/keputusan berubah. Perubahan dokumentasi saja tidak menjalankan Actions.


## Keputusan terbaru — paper-surface-first (2 Januari 2027)

- Arah aktif Task 1 adalah Pendekatan C: geometri dan material permukaan kertas diselesaikan dahulu; artwork belum diproyeksikan ke artboard.
- Branch C: m2/task1-approach-c-paper-surface-first-20270102, dibuat langsung dari baseline d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Source branch C belum diubah.
- Branch baseline m2/task1-paper-surface-rebuild-20270102 tetap persis di d43810d dan tidak boleh menerima commit percobaan.
- Branch B m2/task1-approach-b-artwork-mesh-20270102, HEAD dd8b0d237da589741c84a751c2845e6f64ffeee1, dihentikan sebagai eksperimen superseded. Actions 53279546557 gagal pada flutter analyze; test dan PNG tidak berjalan. Jangan memperbaiki atau port B ke C.
- Tahap 1 membangun satu sistem koordinat material/lokal kertas, mesh/UV, tekstur kertas dan kontur/occlusion dengan grid/pola diagnostik saja. Jangan memakai raster artwork yang sudah diproyeksikan ke artboard.
- Tekstur kertas bersumber dari media kertas pada background resmi. Gambar background tetap tidak diedit. Mesh harus menutup tepat area kertas statis pada posisi idle agar tidak terjadi double-paper, ghost, offset atau seam.
- Jika deformasi membuka meja yang sebelumnya tertutup kertas, jangan mengarang meja atau menganggap background statis cukup. Identifikasi dan buktikan kebutuhan layer lingkungan secara terpisah.
- Setelah geometri diterima, Tahap 2 menempatkan artwork Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa menggambar ulang desain. Mesh yang sama memetakan tekstur kertas dan artwork ke layar.
- Kartu terakhir tetap terlihat dan berhenti di muka curl dalam kotak oranye, batas atas sekitar Y=1300. Kartu sebelumnya menghilang progresif di balik body.
- Tetap satu Flutter Canvas, satu controller/timebase/Ticker, cache image/texture, PNG-only, BUILD_APK=false, tanpa [device-eval].
- Jika C gagal, bekukan C dan buat pendekatan berikutnya langsung dari SHA baseline yang sama.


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
