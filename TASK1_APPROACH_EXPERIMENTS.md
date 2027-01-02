# TASK1_APPROACH_EXPERIMENTS — Isolasi pendekatan geometri Task 1

Tanggal pembaruan: 2 Januari 2027

Dokumen ini mengatur percobaan teknis untuk Task 1 agar pendekatan yang gagal tidak mencemari baseline atau menjadi tambal sulam untuk pendekatan berikutnya.

## Baseline yang tidak boleh diubah

- Baseline SHA: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65.
- Branch baseline bernama: m2/task1-paper-surface-rebuild-20270102.
- Branch baseline harus tetap pada SHA tersebut. Jangan commit source, test, generator, asset, atau workflow percobaan ke sana.
- Baseline berisi helper grid 15×11 dan tes diagnostik Run #66. Seluruh 165 titik telah dicocokkan terhadap grid asli dan data koordinatnya dapat digunakan. Namun buildVertices(feedOffsetY:) hanya translasi Y seragam dan tidak boleh dianggap deformasi final.
- Baseline pembanding tanpa helper grid: 40c493bc9db722150f525aff672908ae596ce8da.

## Aturan membuat percobaan baru

1. Buat branch baru langsung dari SHA baseline d43810d, bukan dari percobaan lain.
2. Satu pendekatan = satu branch, satu set source/test/generator, satu rangkaian bukti.
3. Lakukan implementasi satu batch koheren pada branch itu. Jangan membuat micro-commit untuk variasi kecil.
4. Jika pendekatan gagal secara teknis atau visual, bekukan branch tersebut sebagai bukti. Jangan menambal cabang gagal menjadi pendekatan berbeda. Pendekatan berikutnya dimulai dari d43810d.
5. Hanya kode dari pendekatan yang diterima pengguna secara visual dan lolos audit teknis yang boleh dipertimbangkan untuk integrasi berikutnya. Jangan merge/port sebelum persetujuan.
6. Jangan menyentuh branch baseline, branch Run #71, source M1/main, branch engine lama, atau arsip rejected.
7. Pendekatan B yang sekarang diuji bukan keputusan produk atau solusi final. Ia adalah hipotesis implementasi yang harus dibuktikan lewat PNG runtime.

## Daftar percobaan

| Pendekatan | Branch | Base SHA | Status |
|---|---|---|---|
| Run #71 — translasi seluruh grid | m2/task1-grid-canvas2d-clean-20270102 | riwayat branch sendiri | Ditolak visual; dibekukan. |
| B — mesh hanya pada raster artwork | m2/task1-approach-b-artwork-mesh-20270102 | d43810d | Dihentikan/superseded pada dd8b0d2; Actions 53279546557 gagal analyzer. Jangan port/lanjutkan. |
| C — paper-surface-first | m2/task1-approach-c-paper-surface-first-20270102 | d43810d | Branch aktif; source belum diubah. Geometri/material kertas dahulu, artwork kemudian. |
| C — pendekatan alternatif | Belum dibuat | Harus d43810d | Hanya dibuat bila B gagal; tentukan berdasarkan bukti kegagalan B. |

## Pendekatan B — artwork mesh di atas background statis

Hipotesis: kartu dapat terlihat seperti benar-benar dicetak dan mengikuti curl dengan memetakan satu raster artwork transparan 1536×1536 melalui 2.5D textured mesh pada satu Flutter Canvas 2D, sementara background resmi (printer, meja, kertas, curl) tetap utuh dan statis.

Yang berubah: hanya cara raster artwork transparan dipetakan/ditampilkan pada koordinat material yang berbeda.

Yang tidak berubah: background resmi; geometri printer/meja/rel; layout dan artwork Run #53; mekanisme v2; satu Canvas renderer; satu controller/timebase/Ticker; pipeline cache raster.

Batas jujur eksperimen: pendekatan ini adalah ilusi komposit artwork di atas permukaan kertas/curl yang telah tampak pada background statis. Ia bukan simulasi fisik bahwa bitmap seluruh lembar kertas berubah bentuk. Apakah ilusi ini cukup meyakinkan harus dibuktikan visual. Bila tidak, tolak B dan mulai C dari baseline yang sama.

Pendekatan B tidak memerlukan clean plate. Jangan menghapus, memisahkan, mengedit, atau membuat ulang background resmi.

### Urutan pembuktian B

1. Verifikasi grid dan koordinat material dari helper.
2. Gunakan raster diagnostik transparan (garis grid, batas kartu, dan pola yang membuat stretch terlihat); jangan integrasikan ulang artwork Run #53 pada Tahap 1.
3. Petakan raster melalui satu mesh; jangan gunakan offset seragam atau sekadar transformasi global.
4. Pertahankan perspektif/lebar permukaan, bentuk tepi kartu, garis/frame, dan keterbacaan. Tidak boleh tampak seperti stiker, melayang, menembus atau terdistorsi berlebihan.
5. Uji feed: kartu-kartu sebelumnya masuk ke balik body dan menghilang progresif; kartu terakhir tetap terlihat serta berhenti di kotak oranye muka curl, tepi atas sekitar Y=1300 atau lebih rendah.
6. Ekspor PNG dari painter runtime aktual: idle, grid, transisi, curl, beberapa posisi feed, occlusion, serta posisi akhir. Inspeksi setiap PNG, bukan hanya contact sheet.
7. Minta penilaian pengguna untuk Tahap 1. Jangan mulai Tahap 2 sebelum diterima.

## Performa dan Actions

- Gunakan 165 titik helper sebagai kandidat resolusi awal, bukan alasan menambah titik tanpa bukti visual.
- Load/decode raster sekali dan cache; artwork disiapkan sebelum animasi. Jangan decode, parse JSON, generate bitmap, atau compose ulang setiap frame.
- Per-frame hanya hitung posisi mesh dan lakukan operasi gambar yang perlu.
- Tidak menambah engine 3D/physics penuh, renderer, controller, ticker, atau jalur render kedua.
- Tahap 1/2 PNG-only: BUILD_APK=false, tanpa [device-eval].
- Sebelum satu commit: audit import/tipenya, formatter, analyzer, semua test/fixture, manifest/archive aset, integrasi painter, workflow, generator dan semua PNG. Lalu satu Actions validation.
- Perubahan dokumentasi saja tidak memerlukan Actions. Jangan jalankan Actions untuk sekadar update catatan.


## Pendekatan B dihentikan; Pendekatan C menjadi aktif — 2 Januari 2027

Pendekatan B memetakan raster artwork yang sudah diproyeksikan ke artboard melalui mesh. Urutan tersebut dihentikan atas arahan pengguna karena geometri kertas belum selesai. Branch B dibiarkan sebagai rekam jejak dan tidak boleh diperbaiki atau dipakai sebagai sumber kode. Actions 53279546557 berakhir failure pada flutter analyze; test dan preview PNG tidak berjalan.

### Pendekatan C — paper-surface-first

1. Definisikan sistem koordinat lokal/material kertas yang terpisah dari koordinat layar. Gunakan grid 15×11 terukur sebagai acuan awal; setiap node memiliki posisi material/UV dan posisi layar/permukaan.
2. Selesaikan satu mesh permukaan kertas dari bidang datar melalui transisi, muka curl, underside dan kontur yang berhubungan dengan body. Hindari translasi seragam.
3. Sumber tekstur adalah media kertas yang terlihat pada background statis resmi. Pada idle, hasil mesh harus cocok dengan posisi, kontur, perspektif dan tonalitas kertas asli tanpa offset, double-paper, ghost atau seam. Background statis tidak diedit.
4. Tahap 1 memakai tekstur kertas dan grid/pola diagnostik saja; tidak ada raster artwork kartu yang telah diproyeksikan ke artboard.
5. Pastikan mesh menutup area kertas statis pada background. Jika deformasi membuka area meja yang semula tertutup, jangan mengarang meja. Buktikan kebutuhan layer environment/clean plate dari aset nyata sebelum mengerjakannya.
6. Ekspor PNG runtime untuk idle, bidang datar, transisi, muka curl, underside, occlusion, dan posisi akhir. Tahap 1 baru diterima setelah penilaian visual pengguna.
7. Tahap 2 baru dimulai setelah Tahap 1 diterima. Tempatkan artwork Run #53 dalam koordinat material/lokal yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Mesh permukaan yang sama memetakan tekstur kertas dan artwork ke layar.
8. Kartu terakhir tetap terlihat dan berhenti di kotak oranye muka curl (batas atas sekitar Y=1300). Kartu sebelumnya masuk ke balik body dan menghilang progresif.

Tidak menambah engine 3D/physics, renderer, controller atau Ticker kedua. Pertahankan satu Canvas, satu controller/timebase/Ticker dan cache raster/texture. Jika C gagal, bekukan branch C dan mulai pendekatan berikutnya dari SHA baseline d43810d.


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
