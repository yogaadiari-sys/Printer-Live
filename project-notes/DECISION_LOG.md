# DECISION_LOG — PFP Printer Android

Dokumen ini hanya menyimpan keputusan yang masih berlaku dan penolakan penting. Detail kebutuhan produk ada di `SPEC.md`; detail gerak ada di `M2_MOTION_DESIGN.md`; geometri ada di `MECHANISM_MAPPING.md`. Riwayat commit, Actions, audit harian, dan checkpoint yang sudah digantikan tidak disimpan di sini.

## 1. Tujuan dan batas proyek
- Aplikasi dibangun ulang dari nol. Source lama bukan fondasi implementasi, tetapi tampilan, artwork, dan perilaku yang sudah disetujui tetap menjadi persyaratan.
- Urutan milestone: M1 kebutuhan/fondasi → M2 mesin dan gerak → M3 queue/consumer produksi → M4 integrasi LIVE dan pengelolaan video → M5 uji perangkat → M6 APK final.
- Satu milestone dikerjakan sebagai rangkaian koheren; jangan membuat micro-task buatan.
- M1 selesai. Fokus aktif adalah M2 Task 1 Free/Gift Small.

## 2. Arsitektur
- Satu queue dan satu consumer produksi saat M3/M4 diaktifkan.
- Satu mesin cetak, satu controller/timebase/Ticker, satu Canvas renderer, satu player/decoder video, dan satu audio manager.
- Semua profil kartu memakai mesin yang sama. Perbedaan perilaku disediakan oleh data/profil, bukan mesin paralel.
- Default implementasi adalah Canvas 2D dan raster siap gambar. Jangan decode, komposisi ulang artwork, atau membuat bitmap besar pada setiap frame.
- Optimasi harus menjaga kualitas gambar dan realisme gerak. Klaim performa memerlukan pengukuran APK di perangkat sasaran.

## 3. Tampilan, artwork, dan mekanisme
- Tampilan aplikasi mengikuti referensi aplikasi lama; jangan mengganti susunan layar atau kontrol tanpa alasan dan persetujuan.
- Latar resmi 1536×1536 tidak diubah pada posisi awal. Layout Free/Small T1–T6 V3 diterima.
- Pasangan template gift: Small `02_small_rose`/`03_small_ribbon`; Large `04_large_spotlight`/`05_large_comet`; Very Large `06_very_large_emerald`/`07_very_large_diamond`; Super `08_super_ruby_crown`/`09_super_ruby_flourish`. Free memakai `01_free_classic`.
- Untuk setiap kartu gift berbayar, pilih salah satu dari dua template dengan peluang seimbang sekali saat kartu dibuat; simpan ID-nya. Pengulangan template sama diperbolehkan.
- `04_large_spotlight` memakai artboard 1640×1500, footer 390 px, baseline Follow 1436 px, serta Gratitude minimum 96 px. Jangan menimpa nilai ini dengan metadata arsip yang lama.
- Geometri mekanik, anchor, sambungan crossbar, slider, printhead, dan standby v2 sudah disetujui. Detail tunggal ada di peta mekanik v2; jangan mengubahnya.
- Lampu mati saat standby/perjalanan non-cetak dan menyala pada sapuan cetak.

## 4. Gerakan M2 — keputusan Task 1 dari percakapan pengguna

- Tiga task gerak memakai mesin/timeline yang sama; fokus aktif sekarang hanya Task 1 Free/Gift Small.
- **Satu event menyelesaikan satu kartu penuh** dengan urutan foto profil+ornamen → nama/username → bingkai. Tidak boleh berpindah ke slot lain di tengah kartu. Jangan menunggu seluruh sheet terisi untuk mulai; setelah satu kartu selesai, tunggu event berikutnya.
- Foto profil dan ornamen dicetak melalui lima sapuan turun zig-zag: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. **Kelima arah aktif mencetak dan me-reveal**; tidak ada sapuan balik kosong. Ini mengoreksi catatan lebih lama yang hanya menyebut lima sapuan ke kanan.
- Nama dicetak sesudah foto/ornamen, dari kiri ke kanan, sedikit tersendat seperti menulis; reveal mengikuti printhead dan tidak bergerak mundur acak.
- Bingkai dicetak terakhir: kiri atas → kanan atas → kanan bawah → kiri bawah → kembali kiri atas; cepat dan berkesinambungan tanpa berhenti di sudut.
- Untuk sheet 4/5/6, urutan slot diacak satu kali sebelum mencetak sheet, setiap slot digunakan tepat sekali, dan posisi fisik template tidak berubah. Contoh: 4 slot 3→2→1→4; 5 slot 4→1→5→2→3; 6 slot 5→2→6→1→4→3. Jangan menyusun ulang slot menjadi urutan terdekat.
- Kertas tidak bergerak antar-kartu. Setelah semua slot sheet penuh, printhead/rakitan kembali ke posisi standby; baru setelah itu kertas feed sekali. Return dan feed tidak overlap. Satu feed membawa sheet penuh/kartu ke curl dan menyiapkan lembar kosong berikutnya.
- Kartu terakhir yang dicetak pada lembar aktif harus mengikuti kontur/perspektif curl, tetap terlihat, dan berhenti diam dalam kotak oranye muka curl tanpa melewati batas atas sekitar Y=1300. Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir masuk ke balik body, tertutup progresif, lalu menghilang. Zona transisi sekitar Y=1220–1300 dan muka curl sekitar Y=1300–1436.
- Performa ringan adalah syarat mutlak tanpa mengurangi kualitas visual/ketajaman/perspektif/kelancaran. Setiap Actions run yang mengubah atau memvalidasi gerakan Task 1 wajib membuat APK debug installable dari SHA yang sama; PNG juga wajib dalam run yang sama bila visual dinilai.
- Geometri dan standby tetap mengikuti mapping v2. Video menjadi referensi visual kualitatif; angka lintasan/timing/kecepatan runtime tidak disalin.
- Titik/koordinat rinci, jarak, timing, akselerasi, micro-stutter, kurva sudut, profil return, serta algoritme deformasi/occlusion belum diputuskan. Usulan 2D Canvas dengan deformasi lokal pernah dibahas, tetapi tidak boleh dianggap persetujuan pengguna atas implementasi spesifik.

## 5. Kertas dan curl
- Aturan lama bahwa kertas/curl selalu statis telah digantikan. Latar awal tetap sama, tetapi saat feed kertas dan seluruh kartu yang menempel harus bergerak bersama.
- Lingkungan printer, meja, dan rel tetap diam.
- Peta pengguna menandai transisi lengkung sekitar Y=1220–1300 dan muka curl sekitar Y=1300–1436 pada kanvas 1536×1536. Ini batas visual 2D, bukan ukuran fisik 3D.
- **Klarifikasi visual pengguna 2 Januari 2027:** bibir curl memang boleh menutupi sebagian kartu secara progresif ketika kartu ikut menggulung dan masuk ke belakang bibir. Itu bagian dari ilusi kertas menggulung/hilang dan tidak boleh salah dikategorikan sebagai clipping yang rusak. Proporsi kartu dan kesatuan kartu-kertas tetap harus terjaga; sambungan kertas yang tampak, distorsi/efek ceper yang tidak wajar, atau occlusion yang tidak mengikuti kontur curl tetap merupakan cacat.

## 6. Gift, coin, dan antrean
- Threshold bawaan berdasarkan harga satu Gift individual: Small 1–49; Large 50–299; Very Large 300–499; Super 500+ Coins. Pengguna dapat mengubah batas melalui Pengaturan.
- Harga satuan menentukan tier dan prioritas; jumlah combo tidak menaikkan harga satu gift.
- Harga Coins Indonesia hanya diterima jika giftId sama dan harga positif pada katalog regional cocok persis dengan nilai event per-unit. Region lain fail-closed; `panelPriceVerified=false`.
- Urutan antrean: Gift berbayar dengan harga satuan tertinggi lebih dahulu; FIFO untuk harga sama; Free setelah seluruh Gift berbayar yang menunggu. Job aktif harus selesai dan tidak boleh dipotong.
- Satu queue terbatas: kapasitas total 1.000, maksimal Free 800, cadangan Gift 200. Saat penuh, job baru ditolak; jangan retry otomatis atau menghilangkan job diam-diam.
- Join, Follow, Share, dan Comment: paling banyak satu klaim per viewer/kategori/sesi LIVE. Like: satu job setiap 100 total Like, termasuk semua milestone yang terlewati.
- Lima sakelar Free independen (Join, Follow, Share, Comment, Like), default OFF. Saat OFF, klaim/progres tetap dikonsumsi tetapi tidak membuat job dan tidak dicetak retroaktif ketika dinyalakan.
- Data identitas penonton mentah dan teks komentar tidak boleh keluar dari adapter; gunakan pseudonim yang telah ditetapkan, jangan menyebutnya anonimisasi.

## 7. Keselamatan LIVE
- Konektor aktif pertama adalah PirateTok 0.2.1 di dalam adapter. Mesin, queue, PrintJob, dan UI hanya memakai model internal.
- `commonMsgIdVerified=false` wajib dipertahankan sampai replay/stabilitas identitas pesan terbukti dan perubahan gate disetujui secara terpisah.
- Selama gate false, Gift LIVE produksi tidak membuat PrintJob dan auto-print tetap nonaktif. Keberhasilan koneksi LIVE saja tidak cukup untuk membuka gate.
- `groupId`, `orderId`, timestamp, pengirim, atau harga tidak boleh dijadikan fallback ID pesan tanpa bukti.

## 8. Video dan audio
- Video pendamping adalah file milik pengguna yang diimpor dan disimpan lokal melalui Pengaturan M4; bukan video permanen bawaan aplikasi.
- Satu player/decoder aktif. Video default berjalan saat idle/Free; video tier Gift berubah hanya ketika job Gift benar-benar aktif. Audio bawaan video dibisukan.
- Profil impor yang disetujui: MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, target sekitar 2 Mbps; AAC-LC opsional. File non-16:9 memakai contain/letterbox; tidak ada transcode otomatis.
- Suara printer harus natural dan sinkron dengan timeline. Belum ada aset efek suara final; rekaman LIVE bukan sumber efek suara. Satu audio manager tetap digunakan.

## 9. Validasi dan penggunaan Actions
- Periksa source, import, dependensi, tes, konfigurasi, dan workflow sebelum menjalankan Actions. Gabungkan tes yang saling terkait dalam satu batch dan satu run yang siap.
- Jangan gunakan Actions untuk perubahan dokumentasi-only, eksperimen kecil, atau menemukan kesalahan yang dapat dicegah lewat audit.
- Tahap geometri-first sebelum uji perangkat memakai validasi PNG-only; tidak membangun APK. APK dan PNG wajib dibuat bersama dari satu SHA pada run yang disiapkan untuk menilai gerakan/audio aktual di perangkat. APK diaktifkan hanya oleh commit M2 yang pesan commit-nya memuat `[device-eval]`.
- Jangan menyebut hasil tes, APK, atau performa berhasil tanpa memeriksa hasil/artifact sebenarnya.

- **Keputusan pengguna 2 Januari 2027 — urutan validasi geometri-first:** benahi lebih dahulu geometri permukaan kertas, sambungan kertas, perspektif artwork/kartu, curl, lalu mekanisme. Selama tahap ini cukup PNG diagnostik; jangan membangun APK karena belum ada gerakan yang diminta untuk dinilai. APK dibuat pada gate berikutnya ketika pengguna akan menguji gerakan aktual di perangkat.

## 10. Keputusan ditolak atau digantikan
- Peta mekanik v1 salah pada titik sambungan crossbar-slider; gunakan v2 saja.
- Nilai dalam `motion_study_only`, GIF mekanisme, atau eksperimen gerak lama bukan parameter runtime.
- Asumsi bahwa kertas dan curl selalu menjadi gambar statis telah digantikan oleh feed kertas/kartu menuju curl.
- Jangan mengulang pendekatan yang sudah ditolak atau eksperimen lama tanpa alasan teknis baru.
- Jangan memakai source, run, atau APK eksperimen dari akun/repository lama sebagai dasar lintasan gerak runtime.
- **Penolakan evaluasi Run #58 (2 Januari 2027):** pengguna melaporkan APK Run #58 gagal saat dicoba dan menolak preview PNG-nya sebagai hasil yang rusak/tidak layak. Jangan menganggap pipeline CI SUCCESS sebagai bukti APK berfungsi atau gerakan diterima; jangan menjadikan PNG Run #58 sebagai referensi visual yang disetujui. Tahap/gejala APK dan akar kerusakan visual belum diketahui, sehingga diagnosis harus menunggu penjelasan pengguna dan pemeriksaan source/artefak. Penolakan ini hanya mengenai hasil implementasi/artefak Run #58; tidak membatalkan persetujuan sebelumnya atas layout statis T1–T6, geometri mekanisme v2, anchor, atau posisi standby.

## Keputusan pengguna — dua tahap geometri sebelum gerakan mencetak (2 Januari 2027)

- Pengguna meminta isi geometri kertas yang sebelumnya dijabarkan menjadi banyak bagian disederhanakan menjadi **dua tahap pengerjaan saja**.
- **Tahap 1:** rekonstruksi grid dan pembentukan permukaan kertas. Mencakup perspektif, pemisahan layer, koordinat material, mesh, sambungan segmen, transisi, curl, dan underside yang masuk ke dalam.
- **Tahap 2:** integrasi artwork Run #53 tanpa membuat ulang desain, pemetaan artwork/kertas bersama, verifikasi proporsi, sambungan, tekstur, curl dan occlusion, serta PNG sampai pengguna menyetujui hasil.
- Gerakan mencetak baru boleh dimulai setelah kedua tahap geometri diterima pengguna.
- Pemeriksaan teknis di dalam dua tahap adalah checklist internal; bukan subtask, commit kecil, atau rangkaian persetujuan tambahan.
- Grid utama yang dipilih pengguna disimpan di Library: `/PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp` (WEBP RGB 1536×1536). Bagian bawah curl yang mungkin perlu lebih menjorok ke dalam harus diperiksa lewat overlay, bukan diubah menjadi angka tanpa verifikasi.
- Artwork/komposisi statis Run #53 tetap dipertahankan. Jangan mendesain ulang layout, foto, font, teks, ornamen, bingkai, rasio, atau posisi kartu.
- Dua tahap geometri menggunakan PNG-only; APK hanya dipertimbangkan setelah gerakan mencetak siap dievaluasi di perangkat.

## Cara memperbarui
Tambahkan entri hanya untuk keputusan baru yang dikonfirmasi pengguna, perubahan keputusan yang disetujui, atau penolakan yang perlu mencegah pengulangan. Jangan menyalin log Actions, audit source, atau checkpoint status ke sini; tempatkan status singkat di `CURRENT_STATE.md`.


## Klarifikasi pengguna — geometri Task 1 diringkas menjadi dua tahap (2 Januari 2027)

- Pengguna meminta isi geometri yang sebelumnya dijabarkan sebagai A1–A7 diringkas menjadi dua tahap pengerjaan saja agar aman, tidak terlalu lama, dan tidak berlebihan.
- Tahap 1: rekonstruksi grid dan pembentukan seluruh permukaan kertas, termasuk perspektif, layer, mesh/koordinat material, sambungan, transisi, curl, dan underside.
- Tahap 2: integrasi artwork Run #53 tanpa membuat ulang, pemetaan artwork/kertas bersama, verifikasi sambungan/proporsi/curl/occlusion, dan PNG sampai pengguna menyetujui hasilnya.
- Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima pengguna.
- Rincian pemeriksaan adalah checklist internal, bukan subtask terpisah, commit kecil, atau rangkaian approval tambahan.


## 5. Keputusan pemulihan Task 1 setelah Run #71 — 2 Januari 2027

- Pengguna telah menyetujui pembangunan ulang Task 1 dari checkpoint pre-Run #71, bukan tambal sulam pada branch implementasi Run #71.
- Run #71 lulus CI tetapi preview visual tidak diterima. Implementasi yang menggeser seluruh node mesh secara seragam bukan deformasi permukaan dan tidak boleh menjadi dasar solusi final.
- Branch `m2/task1-grid-canvas2d-clean-20270102` tetap disimpan pada HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d` sebagai rekam jejak; jangan force-reset, tambahkan patch, atau port kode darinya.
- Checkpoint pemulihan yang dipilih adalah `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. SHA ini adalah checkpoint sebelum Run #71, bukan baseline kosong: ia memuat helper grid 15×11/tes Run #66. Data grid harus dicocokkan kembali dengan aset referensi sebelum dipakai. `40c493bc9db722150f525aff672908ae596ce8da` tetap menjadi baseline pembanding.
- Pendekatan B artwork-only mesh pada raster yang sudah diproyeksikan ke artboard dihentikan/superseded. Pendekatan C paper-surface-first aktif; geometri/material kertas diselesaikan sebelum artwork. Tetap satu Canvas 2D dan satu controller/timebase/Ticker.
- Saat satu lembar penuh di-feed, kartu-kartu sebelumnya masuk ke belakang body dan menghilang secara progresif; kartu terakhir tetap terlihat dan berhenti di kotak oranye muka curl dengan batas atas sekitar Y=1300. Tidak ada pembalikan ke luar di akhir grid.
- Performa ringan adalah syarat. Cache tekstur; hindari decode/komposisi bitmap setiap frame dan efek mahal yang tidak diperlukan. Tidak ada klaim performa sebelum pengukuran di perangkat.
- Tahap 1 dan 2 tetap PNG-only; satu batch koheren, audit lengkap sebelum satu commit/Actions run. Dokumentasi ini tidak memerlukan Actions.
- Detail pemulihan, metode, batas performa, dan prompt handoff ada di `TASK1_RECOVERY_PLAN.md`.


## Keputusan pengguna — percobaan teknis harus terisolasi pada baseline bersih (2 Januari 2027)

- Pengguna meminta pendekatan eksperimen tidak mencemari kode lain atau baseline. Setiap pendekatan harus dibuat pada branch tersendiri dari checkpoint bersih yang sama.
- SHA baseline: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Branch m2/task1-paper-surface-rebuild-20270102 dibekukan sebagai penunjuk baseline; jangan commit percobaan ke branch ini.
- Pendekatan B diuji pada m2/task1-approach-b-artwork-mesh-20270102, dibuat langsung dari baseline. Jika gagal, pertahankan branch B sebagai rekam jejak dan buat pendekatan berikutnya dari SHA baseline yang sama.
- Pendekatan B hanya mengubah cara raster artwork transparan dipetakan melalui mesh pada Canvas 2D. Background statis resmi dipertahankan utuh; tidak memerlukan clean plate dan tidak boleh diedit.
- Pendekatan B masih eksperimen. Tidak ada penerimaan visual/teknis sampai PNG runtime aktual dinilai pengguna. Jangan menganggap pendekatan ini mengubah persyaratan perilaku feed/kartu.
- Satu Canvas renderer, satu controller/timebase/Ticker, cache raster, dua tahap geometri PNG-only, dan satu batch implementasi/Actions validation tetap berlaku.


## Keputusan terbaru — paper-surface-first (2 Januari 2027)

Arah aktif Task 1 adalah **Pendekatan C: geometri dan material permukaan kertas diselesaikan lebih dahulu; artwork ditempatkan kemudian**. Keputusan ini supersedes deskripsi lebih lama yang mengarahkan raster artwork hasil pre-projection untuk diuji pada Tahap 1.

- Branch C aktif: m2/task1-approach-c-paper-surface-first-20270102, HEAD fd22b43388493118bb545e5e60d3a683ae2e9cdc. Fondasi local-material mesh dan unwrap texture sudah terimplementasi; Run #76 lulus 33 tests. Tahap 1 belum diterima.
- Baseline m2/task1-paper-surface-rebuild-20270102 harus tetap di d43810d. Branch B m2/task1-approach-b-artwork-mesh-20270102 pada dd8b0d2 dihentikan/superseded. Actions 53279546557 gagal saat flutter analyze; test dan preview tidak berjalan. Jangan lanjutkan, tambal, atau port B.
- Tahap 1 memakai sistem koordinat material/lokal kertas, mesh/UV kontinu dan tekstur kertas asli dari area kertas pada background resmi. Background tidak diedit. Uji dengan grid/pola diagnostik, tanpa artwork yang sudah diproyeksikan ke artboard.
- Idle mesh wajib menutup tepat area kertas statis, tanpa double-paper, ghost, offset atau seam. Bila area meja yang tadinya tertutup terekspos oleh deformasi, jangan mengarang meja; buktikan kebutuhan layer lingkungan dari aset asli.
- Tahap 2 baru setelah Tahap 1 diterima: masukkan artwork Run #53 pada koordinat material yang sama, tanpa pre-projection ke artboard dan tanpa redraw. Kertas dan artwork dipetakan oleh mesh permukaan yang sama.
- Kartu terakhir tetap terlihat dan berhenti di kotak oranye muka curl, batas atas sekitar Y=1300; kartu sebelumnya menghilang progresif di balik body.
- Satu Canvas, satu controller/timebase/Ticker, cache asset, PNG-only, BUILD_APK=false, tanpa [device-eval]. Jika C gagal, branch C dibekukan dan pendekatan selanjutnya dibuat dari SHA baseline yang sama.


## Keputusan/checkpoint — paper-surface-first dan Run #76 (2 Januari 2027)

- Urutan yang dipilih pengguna: geometri dan material kertas diselesaikan dahulu; artwork baru ditempatkan setelahnya. Raster artwork yang sudah diproyeksikan ke artboard bukan input geometri Tahap 1.
- B dihentikan. C aktif pada branch `m2/task1-approach-c-paper-surface-first-20270102`, HEAD `fd22b43388493118bb545e5e60d3a683ae2e9cdc`, dibuat langsung dari baseline bersih `d43810d`.
- Run #76 `53282350372` SUCCESS: formatter, analyzer, 33 tests. Artifact `18458094821` berisi tiga PNG paper-surface yang sudah diperiksa.
- Idle mapping tampak selaras dengan background statis. Unwrapped texture menunjukkan gradien lighting/shadow kuat pada bagian bawah/curl; belum menjadi base paper albedo.
- Langkah selanjutnya adalah menganalisis piksel aset, memisahkan base paper texture dari illumination/shadow map, dan merekonstruksi idle. Baru setelah itu lanjutkan feed/deformasi/shading dan occlusion tanpa artwork.
- Tes ekspor preview/komposisi Task 1 wajib memakai `test()` async biasa dan memanggil painter produksi via `Canvas(PictureRecorder)`. Jangan gunakan `testWidgets`/`tester.runAsync` untuk preview; pola tersebut berulang kali macet/timeout.
- APK tidak dibangun; `BUILD_APK=false`.


## Checkpoint validasi material split — 2 Januari 2027

- Source C aktif pada HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`; parent fd22 checkpoint. Baseline `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` tetap immutable.
- Run #77 gagal analyzer; kesalahan penempatan ColorFilter dan null assertion diperbaiki pada source final.
- Run #78: formatter/analyzer SUCCESS; 32 pass, 1 idle reconstruction fail; MAE `25.504168175245514` (target <1.5). Artifact preview tidak diunggah.
- Keputusan: idle split belum diterima; jangan turunkan threshold, jangan mulai artwork/feed/underside/motion. Isolasi UV/sampling, alpha/coverage, compositing dan mask sebelum perubahan metode berikutnya.
- Gaussian sigma5 adalah hipotesis frequency split, bukan albedo fisik. APK tidak dibuat (`BUILD_APK=false`).

## Checkpoint Run #83 — uji UV feed awal (2 Januari 2027)

- Source test commit: `b131afba3737f06848466d9b43992ee9ba1fb619`; workflow Run #83 ID `53295990430` SUCCESS. Actions kemudian membuat commit sinkronisasi formatter-only `b1dc65523c87cd22167cab1117c005c4c0981b1a`, yang kini menjadi HEAD branch C.
- Formatter, Flutter analyzer, seluruh Flutter tests, dan unggah artifact sukses. `BUILD_APK=false`; APK tidak dibuat. Baseline immutable tetap `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- Artifact `pfp-m2-visual-previews-83`, ID `18465380596`, berisi 10 PNG 1536×1536: 5 posisi progress (0%, 25%, 50%, 75%, 100%), masing-masing surface dan diagnostic grid.
- Temuan visual: patch Run #83 hanya menggeser sampling UV material pada screen-space grid yang tetap. Siluet/posisi vertex, boundary, kontur curl dan underside tidak berubah; tidak ada occlusion/feed edge yang bergerak. Grid diagnostik memperlihatkan sebagian garis material bergeser/keluar, tetapi bukan bukti bahwa lembar kertas benar-benar bergerak pada permukaan.
- Karena itu Run #83 adalah uji teknis awal untuk perpindahan sampling material, **bukan implementasi feed geometris dan bukan penerimaan Tahap 1**. Jangan menyebutnya feed kertas selesai atau menggunakannya sebagai hasil visual final.
- Kode `paperFeedProgress` pada branch C adalah scaffolding percobaan. Perbaikan selanjutnya harus menghasilkan posisi mesh dan kontur permukaan yang dinamis; jangan sekadar menggeser UV sambil mempertahankan seluruh permukaan statis.
- Belum ada model underside, lip continuation/occlusion dinamis, atau pembuktian area yang masuk ke belakang body. Jangan membuka meja atau membuat backing/clean plate sintetis.
- PNG Run #83 diserahkan kepada pengguna untuk inspeksi. Tidak ada persetujuan visual yang diasumsikan dari status CI.

## Evaluasi Run #83 — bukan feed geometris

Uji UV-only tidak memenuhi kebutuhan feed. Seluruh vertex permukaan dan kontur layar tetap statis; hanya koordinat sampling material bergeser. Jangan menganggap CI SUCCESS sebagai penerimaan geometri. Tahap 1 tetap terbuka sampai PNG menunjukkan lembar bergerak kontinu, perubahan kontur curl yang benar, dan bagian kertas menghilang progresif di balik body tanpa clean plate buatan.
