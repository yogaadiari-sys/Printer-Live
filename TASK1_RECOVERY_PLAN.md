# TASK 1 — Rencana Pemulihan dan Eksperimen Geometri

Tanggal pembaruan: 2 Januari 2027

Dokumen ini adalah rencana kerja kanonis setelah Run #71. Ikuti bersama START_HERE.md, CURRENT_STATE.md, TASK1_APPROACH_EXPERIMENTS.md, TASK1_PAPER_GEOMETRY.md, SPEC.md, dan DECISION_LOG.md. Repository live mengalahkan ringkasan chat.

## 1. Fakta dan keputusan yang tetap berlaku

- Run #71 SUCCESS secara teknis, tetapi preview visual Tahap 1 ditolak.
- Kesalahan utama Run #71: seluruh titik mesh hanya digeser dengan offset Y seragam. Itu tidak membentuk deformasi permukaan, curl, dan kontinuitas material.
- Branch m2/task1-grid-canvas2d-clean-20270102 harus tetap pada HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d. Jangan menambal, reset, force-push, atau port implementasinya.
- Checkpoint pemulihan d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 adalah baseline bersih untuk percobaan baru, bukan baseline kosong. Ia berisi helper grid 15×11 dan tes Run #66.
- Audit seluruh 165 titik grid helper terhadap file referensi asli telah dilakukan. Titik-titik mengikuti perpotongan garis grid pada referensi; data pengukuran dapat dipakai. Hal ini tidak membuktikan algoritme deformasi atau feed.
- 40c493bc9db722150f525aff672908ae596ce8da adalah pembanding sebelum helper grid.
- Metode wajib tetap memakai Canvas 2D yang sudah ada, satu jalur renderer dan satu controller/timebase/Ticker. Metode spesifik yang sedang diuji tidak otomatis menjadi keputusan final.

## 2. Peta branch

| Branch/ref | SHA | Tujuan |
|---|---|---|
| m2/task1-grid-canvas2d-clean-20270102 | 826884467a72cf627e6c5b4b949d2344aea39a4d | Rekam jejak Run #71 yang ditolak; dibekukan. |
| m2/task1-paper-surface-rebuild-20270102 | d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Baseline pemulihan bersih; tidak boleh menerima commit percobaan. |
| m2/task1-approach-b-artwork-mesh-20270102 | d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Branch uji terisolasi pendekatan B; implementasi belum dimulai. |
| Baseline pembanding | 40c493bc9db722150f525aff672908ae596ce8da | Baseline sebelum helper grid. |

Branch lama m2/engine-player-foundation-20270101 dan archive/rejected-m2-task1-attempt-20270102 dilarang menjadi sumber kode/geometri. Keputusan produk dan aset resmi yang telah disetujui tetap berlaku.

## 3. Aturan eksperimen supaya tidak terjadi tambal sulam

1. Baseline immutable untuk semua pendekatan adalah SHA d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Branch m2/task1-paper-surface-rebuild-20270102 disimpan sebagai penunjuk baseline yang mudah dikenali.
2. Setiap pendekatan memiliki branch eksperimennya sendiri, dibuat langsung dari SHA baseline tersebut. Jangan membuat eksperimen baru dari branch eksperimen lain.
3. Semua perubahan source, test, generator, preview, dan workflow untuk satu pendekatan berada pada branch pendekatan itu saja.
4. Jika satu pendekatan gagal secara teknis atau visual, bekukan branch tersebut sebagai bukti. Jangan menambal cabang gagal menjadi pendekatan berbeda. Pendekatan berikutnya dimulai dari d43810d.
5. Hanya kode dari pendekatan yang diterima pengguna secara visual dan lolos audit teknis yang boleh dipertimbangkan untuk integrasi berikutnya. Jangan merge/port sebelum persetujuan.
6. Branch baseline dan branch Run #71 tidak boleh diubah. Branch main/M1 tidak disentuh.
7. Pendekatan B yang sekarang diuji bukan keputusan produk atau solusi final. Ia adalah hipotesis implementasi yang harus dibuktikan lewat PNG runtime.

## 4. Pendekatan B — artwork mesh di atas background resmi statis

Tujuan eksperimen: menguji apakah ilusi kartu tercetak yang menyatu dengan kertas dan mengikuti curl dapat dicapai lebih sederhana dengan mendeformasi raster artwork saja, sambil mempertahankan gambar statis resmi tanpa perubahan.

- Gunakan PFP_Printer_Static_Background_With_Paper.png sebagai background resmi yang tetap utuh dan statis. Jangan hapus/pisahkan kertas dari gambar, jangan membuat clean plate, jangan mengedit atau membuat ulang printer/meja/rel.
- Gunakan satu raster artwork transparan 1536×1536 yang disiapkan PrinterArtworkComposer sebelum animasi. Untuk Tahap 1, gunakan raster/pola diagnostik agar mapping dinilai tanpa mengintegrasikan ulang desain Run #53.
- Petakan raster artwork transparan dengan satu 2.5D textured mesh memakai koordinat material kontinu. Titik mesh pada posisi layar harus mengikuti peta bidang datar → transisi → muka curl; bukan translasi seragam dan bukan sekadar rotate/scale seluruh raster.
- Raster artwork tetap satu material; jangan membuat renderer atau mesh terpisah untuk setiap kartu tanpa bukti kebutuhan.
- Gunakan grid 15×11 sebagai data ukur terverifikasi, tetapi uji interpolasi, topologi, dan pemetaan UV agar tidak terjadi stretch/crease tidak alami. Jumlah titik dapat disesuaikan hanya dengan alasan visual yang terbukti.
- Occlusion harus membuat kartu-kartu sebelumnya masuk ke balik body secara progresif. Kartu terakhir pada lembar harus tetap terlihat dan berhenti di dalam kotak oranye muka curl, tepi atas sekitar Y=1300 atau lebih rendah. Jangan menyembunyikan kartu terakhir.
- Shading dan foreshortening harus membuat artwork terasa dicetak di permukaan, bukan sticker/overlay datar. Pertahankan bentuk, proporsi, garis bingkai, teks, dan detail artwork.
- Batas jujur: pada eksperimen B, background/kertas di gambar resmi tetap statis. Mesh hanya membentuk dan memindahkan tampilan artwork relatif terhadap surface yang sudah terlihat. Ini pendekatan visual/komposit, bukan simulasi fisik lembar kertas yang benar-benar berubah bentuk. Nilai apakah ilusi ini cukup meyakinkan; bila tidak, tolak B dan mulai pendekatan lain dari baseline.
- Clean plate tidak diperlukan untuk B. Jangan menghabiskan waktu membuatnya.

## 5. Dua tahap Task 1 — tetap dua tahap besar

### Tahap 1 — grid dan pembuktian mapping curl

- Pertahankan data grid yang telah diverifikasi dan tentukan mapping geometri/UV yang benar.
- Implementasikan kandidat B hanya di branch eksperimennya.
- Uji dengan tekstur/pola diagnostik yang mencakup garis grid dan batas kartu agar perspektif, distorsi, kontinuitas, dan clipping terlihat jelas.
- PNG berasal dari painter runtime yang sama dengan aplikasi; tunjukkan idle, transisi, curl, posisi feed antara, kartu-kartu sebelumnya yang menghilang, dan kondisi akhir dengan kartu terakhir tetap terlihat di kotak oranye.
- Tahap 1 baru diterima setelah pengguna memeriksa PNG aktual.

### Tahap 2 — integrasi artwork statis Run #53

- Mulai hanya setelah Tahap 1 diterima.
- Gunakan artwork/komposisi Run #53 tanpa redraw, perubahan layout, rasio, font, foto, teks, ornamen, bingkai, atau posisi.
- Gunakan mapping yang diterima untuk raster artwork; periksa seluruh template Free/Small yang relevan, proporsi, perspektif, ketajaman, curl, occlusion, dan keterbacaan.
- Hasil PNG runtime aktual harus diperiksa satu per satu sebelum persetujuan.

Gerakan mencetak, lintasan printhead, timing, speed, acceleration, return, audio/video, dan pengujian APK bukan bagian dari dua tahap geometri. Gerakan mencetak baru dimulai setelah Tahap 1 dan Tahap 2 diterima.

## 6. Performa wajib

- Satu Canvas renderer/painter, satu controller/timebase/Ticker, satu jalur gambar.
- Artwork dirasterkan satu kali sebelum animasi; image/texture di-load/decode sekali dan di-cache.
- Per frame hanya hitung posisi mesh yang diperlukan dan lakukan draw terukur. Jangan decode file, parse JSON, compose artwork, generate bitmap, atau allocate buffer besar setiap frame.
- Tidak menambah engine 3D, physics penuh, renderer/controller/Ticker kedua, blur/saveLayer mahal, atau manipulasi pixel per frame.
- Jangan mengurangi kualitas mesh/tekstur tanpa pembuktian visual. Jangan klaim performa APK sebelum pengukuran di perangkat sasaran.

## 7. Audit, commit, dan Actions

- Kerjakan satu batch implementasi koheren pada branch pendekatan aktif.
- Sebelum push, audit import/tipenya, formatter, analyzer, seluruh test/fixture, manifest dan archive aset, integrasi painter, generator/ekspor PNG, serta workflow.
- Satu commit implementasi setelah preflight bersih, lalu satu Actions validation. Dokumentasi-only tidak memerlukan Actions.
- Selama Tahap 1/2: BUILD_APK=false, tanpa [device-eval], tanpa APK. PNG diagnostik wajib berasal dari painter runtime aktual.
- Jangan mengubah aturan concurrency workflow tanpa kebutuhan terbukti. Jangan membuat micro-commit atau Actions run untuk masalah yang seharusnya ditemukan sebelum push.
- CI SUCCESS bukan penerimaan visual dan bukan bukti performa perangkat.

## 8. Perilaku kartu dan feed yang tidak boleh berubah

Setelah semua slot lembar aktif dicetak, printhead/rakitan kembali standby, lalu satu feed berlangsung. Kartu terakhir yang dicetak pada lembar tersebut tetap terlihat dan berhenti di muka curl dalam kotak oranye, dengan tepi atas tidak melewati batas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakangnya bergerak ke balik body, tertutup secara progresif, dan menghilang. Jangan membuat seluruh lembar langsung hilang, jangan menghilangkan kartu terakhir, dan jangan membuat kertas kembali keluar di ujung jalur.

## 9. Instruksi chat lanjutan

Baca urutan wajib di START_HERE.md. Verifikasi HEAD branch baseline dan eksperimen. Kerjakan pendekatan B hanya pada m2/task1-approach-b-artwork-mesh-20270102; jangan coding di branch baseline. Bila B gagal, tandai hasilnya, buat pendekatan berikutnya dari SHA d43810d, dan jangan menambal B. Jangan mulai Tahap 2 sebelum persetujuan visual Tahap 1.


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
