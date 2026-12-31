# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 1 Januari 2027. Periksa HEAD GitHub sebelum bekerja; bagian ini menggantikan snapshot lama, bukan menambah catatan harian.

## Status dan titik sambung chat berikutnya

**Milestone aktif: M1 — kunci kebutuhan dan siapkan fondasi aplikasi. Status: IN PROGRESS. M2 belum dimulai.**

### Repository dan commit terverifikasi
- Repository resmi: `yogaadiari-sys/Printer-Live` (tetap public; jangan membuat repository baru).
- Branch aplikasi: `main`. HEAD saat sinkronisasi ini: `939be7dd27fe7327469deef90d753b8df0bf5475` (README-only commit sesudah source SHA `177cf4a81ece7e255161ba2d263c913428d1f718` yang diuji).
- Branch dokumentasi: `project-notes`. HEAD sebelum sinkronisasi ini: `1e66cdc2f9fbfda85d37defffc8e4807374838dc`; snapshot ini diperbarui dalam satu commit dokumentasi sesudah HEAD tersebut.
- Jangan mengandalkan SHA di dokumen untuk menggantikan pemeriksaan HEAD terbaru pada chat berikutnya.

### Implementasi yang sudah ada di main
- Adapter `TikTokLiveConnector` meneruskan event internal yang telah dinormalkan; paket PirateTok 0.2.1 berada di dalam adapter. Enam ID transport disimpan terpisah: `commonMsgId`, `commonLogId`, `giftLogId`, `orderId`, `responseMessageMsgId`, dan `pushFrameLogId`.
- Konektor memiliki sinyal `liveEnded` yang terpisah dari putus jaringan biasa. Deduplikasi/combo tidak boleh dibersihkan hanya karena reconnect.
- `GiftEventProcessor.prepare` menghitung rencana transisi tanpa mengubah state memori. `GiftEventCoordinator` memproses event berurutan dan baru menerbitkan state baru setelah penyimpanan berhasil.
- `SqliteGiftEventStore` menyimpan ID pesan, kemajuan combo, dan seluruh PrintJob dalam satu transaksi SQLite. Kegagalan penulisan salah satu job harus me-rollback seluruh transaksi.
- Satu unit gift baru menghasilkan satu PrintJob dengan ID stabil. Pilihan satu dari dua template tier dilakukan satu kali saat job dibuat dan disimpan; dedication Large+ tetap mengikuti tier.
- Validasi combo fail-closed: `groupId` harus positif; `senderUserId` harus ada dan setelah trim bukan kosong/`0`; `repeatCount` harus positif; `repeatEnd` hanya menerima `0` atau `1`. Baris combo tersimpan yang malformed tidak dimuat kembali.
- Pencocokan harga hanya menerima `giftId` yang sama, harga dan nilai sumber per unit yang positif, serta kecocokan nilai sumber event dengan katalog. Ini validasi konsistensi data, bukan bukti bahwa suatu harga Coins benar di TikTok.
- Database menyimpan `queueSequence` otomatis untuk urutan masuk yang stabil. Ini belum merupakan antrean dispatch berdasarkan prioritas maupun consumer produksi.

### Bukti pengujian terbaru
- GitHub Actions run #16, ID `53014387828`, pada source SHA `177cf4a81ece7e255161ba2d263c913428d1f718` selesai **success**: formatter 16 file (0 berubah), analyzer root lulus, 34 tes root lulus, analyzer PirateTok lulus, dan 2 tes vendor lulus. Total **36 tes**.
- Tes transaksi menggunakan SQLite FFI pada runner Linux dan data lokal/fake. Tes membuktikan perilaku restart/replay, delta combo 1 → 2 → final menjadi 1 → 1 → 0, rollback ketika pembuatan/penulisan job gagal, dan state memori tidak berubah jika commit gagal.
- Delapan tes tambahan menutup celah lokal yang teridentifikasi: pemanggilan event bersamaan dan urutannya, isolasi data antar-room saat `liveEnded`, retry transaksi menggunakan coordinator yang sama, round-trip enam ID transport dan `queueSequence`, pemetaan Very Large/Super beserta dedication, serta input combo/harga yang malformed.
- Bukti ini **bukan** pengujian TikTok LIVE nyata, bukan pengujian SQLite Android, dan bukan bukti aplikasi siap mencetak.

### Batas yang masih berlaku
- `commonMsgIdVerified` wajib tetap `false`. Belum ada payload LIVE nyata yang membuktikan `common.msgId` selalu tersedia, berbeda pada setiap update combo yang sah, dan sama saat retransmisi.
- Harga Coins per `giftId` belum diverifikasi; katalog unsigned belum diuji. `diamondCount` tetap data mentah, bukan harga Coins otomatis. Katalog default masih kosong; job tanpa harga valid berstatus `awaitingCoinPrice`.
- Pemakaian ulang gabungan room + pengirim + gift + `groupId` setelah combo final masih ditahan secara fail-closed. Jangan mengubahnya tanpa bukti LIVE.
- Belum ada PrintJob Free/Like, antrean produksi berbasis prioritas, kapasitas antrean, dispatch, consumer, Flutter UI, folder `android/`, plugin SQLite Flutter Android, APK baru, atau auto-print.
- Tes lifecycle memakai fake client. Adapter SQLite Android dan ketahanan database saat aplikasi dihentikan paksa belum diuji.
- M1 masih memiliki gerbang LIVE nyata, harga Coins, beberapa keputusan media/audio, izin publikasi aset, dan fondasi Flutter/Android. Jangan pindah ke M2 sebelum gerbang M1 terpenuhi atau penundaan disetujui secara eksplisit.

### Aturan wajib GitHub Actions
Efisiensi Actions adalah **syarat mutlak** untuk menghindari workflow yang tidak perlu dan mengurangi risiko pembatasan akun. Jangan menebak penyebab suspend terdahulu.
1. Sebelum run, inventarisasikan tes yang sudah lulus, belum diuji, gagal, dan hanya bisa diuji dengan LIVE/perangkat.
2. Jangan mengulang tes yang sudah lulus pada source terkait yang tidak berubah.
3. Audit semua tes dan tambahkan seluruh skenario otomatis yang benar-benar belum tercakup dalam satu batch source/test yang koheren.
4. Sebelum run, selesaikan audit source, format, import/path, dependency, konfigurasi, workflow, dan preflight pada satu SHA.
5. Satu batch siap = satu workflow validasi gabungan. Jangan membuat run per tes kecil, run diagnostik, run paralel, atau run untuk dokumentasi.
6. Bila gagal, baca seluruh log dan kumpulkan seluruh perbaikan/regresi terkait sebelum satu run berikutnya. Jangan memperbaiki kesalahan kecil satu per satu melalui run berulang.
7. Branch `project-notes` tidak boleh memicu workflow aplikasi. Workflow aktif hanya memantau path source/paket/workflow yang ditetapkan.

### Aset dan keputusan visual yang sudah disetujui
- Latar printer resmi: `PFP_Printer_Static_Background_With_Paper.png` 1536×1536; kertas dan curl sudah menyatu dan tetap statis.
- Empat aset mekanik dinamis v4: crossbar, slider kiri, slider kanan, dan printhead. Gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`; jangan gunakan peta v1.
- Hubungan mekanik v2 disetujui: crossbar masuk ke lubang besar kedua slider dan melewati kuping hitam printhead; panjang crossbar mengikuti jarak antarslider saat rakitan turun. Lampu printhead mati saat standby dan menyala hanya selama sapuan cetak.
- Layout Free/Small T1–T6 revisi v3 telah disetujui; Large+ dan Dedication v2 telah disetujui. Jangan mengulang atau mengubah pemetaan tanpa instruksi baru.
- Setiap tier gift berbayar memilih satu dari dua template dengan peluang seimbang 50:50 sekali saat kartu/job dibuat; pilihan berulang diperbolehkan. Template tidak diacak ulang per frame.
- Untuk detail artwork, ukuran, aset, dan batas visual, gunakan SPEC serta peta mekanik yang aktif; jangan mengarang angka/dimensi.

### Pekerjaan berikutnya — jangan mengulang tahap yang sudah selesai
1. Audit source dan semua tes aktual di `main`. Buat matriks cakupan: sudah lulus pada SHA sekarang, belum tercakup, dan memerlukan LIVE/perangkat.
2. Periksa secara khusus skenario konkurensi/pengurutan event, isolasi room saat `liveEnded`, percobaan ulang pada coordinator yang sama setelah transaksi gagal, round-trip keenam ID transport dan `queueSequence`, pemetaan tiap tier/dedication, kecocokan `giftId` dengan harga, serta validasi identitas/combo yang malformed. Daftar ini adalah checklist audit, bukan klaim bahwa setiap kasus pasti belum dites. Tambahkan hanya celah yang nyata.
3. Satukan semua tes otomatis aman yang benar-benar kurang, beserta perbaikan yang terkait, dalam satu batch. Lakukan preflight menyeluruh sebelum satu workflow gabungan. Jangan membangun APK.
4. Setelah pekerjaan source/test aman selesai, lanjutkan pembuktian pada LIVE nyata untuk `common.msgId`, retransmisi, combo/`groupId` reuse, reconnect, dan harga Coins per `giftId`. Jika room LIVE sumber uji belum tersedia, jangan mengarang payload atau hasil; minta satu detail uji hanya saat benar-benar diperlukan.
5. Tutup keputusan video/audio serta izin publikasi aset; setelah prasyarat M1 siap, siapkan scaffold Flutter/Android. M2 tetap menunggu M1.

## Persyaratan produk yang sudah ditetapkan

- Aplikasi Android menampilkan simulasi printer kartu PFP dengan proses cetak yang realistis, bukan sekadar galeri gambar.
- Jenis kartu yang harus didukung: Free Classic, Small Rose, Small Ribbon, Gift Small, Gift Large+, dan dedication.
- Arsitektur: satu print queue, satu consumer, satu Canvas 2D renderer, satu controller/timebase, dan satu ticker.
- Default metode: komposisi raster disiapkan sebelum animasi, lalu Canvas menampilkan hasil dengan clipping/reveal dan transformasi ringan.
- Tidak ada decode gambar, parse layout, komposisi ulang, atau pembuatan bitmap besar setiap frame.
- Cache dan resource harus dibatasi; ukuran raster/cache ditetapkan dari aset dan pengukuran perangkat, bukan tebakan.
- Bingkai wajib memakai piksel/geometri artwork asli. Stroke 32 px dan 48 px dari eksperimen lama ditolak.
- Scan dan reveal harus sinkron dari satu progres/timebase. Efek cetak tampak berasal dari area nozzle bagian dalam printhead.
- Lampu bawah printhead mati saat standby dan menyala hanya pada fase cetak yang tepat.
- Kertas dan lengkungan depannya sudah menjadi bagian dari gambar latar statis resmi; jangan membuat layer kertas bergerak atau ticker kertas.
- Kartu yang dicetak harus tampak menempel pada permukaan kertas dan mengikuti perspektif serta lengkungan statis, bukan sekadar digeser sebagai gambar datar.
- Kecepatan sapuan cetak dan gerak SCAN harus dirancang serta dikalibrasi dari awal. APK lama bukan sumber angka kecepatan maupun lintasan. Jangan menetapkan angka final sebelum hasil uji visual ditinjau dan disetujui pengguna.
- Prinsip sambungan kertas bergerak Run #179 adalah referensi historis dan tidak lagi menjadi perilaku runtime yang diminta setelah keputusan kertas statis.
- Gift Large+ memiliki sapuan tambahan untuk area bawah frame. Dedication memiliki urutan cetak teks tersendiri dengan renderer/timebase yang sama.
- Setiap penilaian visual yang membutuhkan pengguna wajib memakai APK yang bisa dipasang dan diuji langsung di HP. Pada M2, APK uji menjadi hasil utama untuk penilaian visual.
- Perangkat sasaran yang pernah tercatat: Redmi 13C, Android 15, RAM 6 GB. Verifikasi kembali sebelum menjadikan spesifikasi ini batas performa final.

Detail teknis dan kriteria penerimaan berada di SPEC.md; keputusan terdahulu berada di DECISION_LOG.md.

## Tampilan aplikasi yang harus dipertahankan

Pengguna telah menetapkan bahwa tampilan aplikasi baru harus mengikuti tampilan PFP Printer sebelumnya. Kode dibuat dari nol, tetapi desain dan pengalaman pengguna tidak boleh diganti sesuka hati.

### Screenshot referensi yang diberikan pengguna

- Screenshot portrait berukuran 691 × 1536 piksel.
- Urutan layout: header aplikasi → area printer utama yang paling dominan → area video pendamping 16:9 → area kontrol bawah.
- Header aplikasi memuat tulisan "PFP PRINTER" di kiri dan indikator koneksi di kanan.
- Area printer memakai latar statis resmi yang sudah memuat meja, rel kiri-kanan, kertas, dan lengkungan depan. Crossbar, slider kiri-kanan, serta print head ditampilkan di atasnya sebagai komponen terpisah.
- Area video pendamping berada tepat di bawah visual printer dan berformat 16:9.
- Jam, notifikasi, baterai, sinyal, Wi-Fi, dan ikon sistem paling atas adalah milik Android, bukan bagian APK.
- Tombol "SIMULASIKAN GIFT LARGE" dan pesan kegagalan di sebelahnya adalah alat/teks pengujian sementara, bukan desain kontrol produksi yang wajib dipertahankan.

Ukuran screenshot hanya acuan perbandingan. Jangan menetapkan ukuran tetap berdasarkan 691 × 1536; tampilan harus menyesuaikan layar ponsel sambil mempertahankan proporsi dan urutan bagian.

Tombol tes bukan kontrol produksi. Video kini memiliki aturan dasar yang sudah ditetapkan; pemetaan video ke gift, waktu pergantian, perilaku beberapa gift menunggu, dan suara asli video masih harus dikunci pada M1.


## Video pendamping dan suara printer

**Sudah ditetapkan pengguna:**
- Video 16:9 di bawah area printer terus mengulang video default ketika tidak ada gift yang sedang diproses.
- Ketika ada gift, video berganti otomatis; setelah cetakan gift selesai, kembali ke video default.
- Pengguna memasukkan dan mengatur video melalui menu Pengaturan.
- Video tidak perlu HD; harus jelas, tidak buram, dan tidak patah-patah.
- Suara printhead, proses cetak, dan slider/rel harus natural serta sinkron dengan gerakan. Suara kertas tidak boleh menyiratkan gerakan kertas yang tidak terlihat.
- Metode pemutaran video dan suara wajib ringan.

**Aturan performa:** satu pemutar video aktif; satu pengelola suara sederhana; tidak memproses media setiap frame. Gunakan ukuran video sesuai area tampil dan uji video, suara, serta animasi bersama pada HP sasaran.

**Belum dikunci di M1:** pemetaan video untuk gift, kapan pergantian dilakukan, perilaku jika beberapa gift menunggu, apakah suara bawaan video diputar atau dibisukan, sumber efek suara, dan kebutuhan pengatur volume/senyap.

**Ukuran area printer:** pengguna mengonfirmasi bahwa area visual printer menempati 50% dari tinggi area konten APK (di bawah status bar Android); lebarnya hampir selebar layar seperti screenshot. Ini bukan lebar panel 50%.

## Status bisnis gift dan antrean

**Sudah ditetapkan pengguna:**
- Prioritas gift ditentukan oleh harga satu gift individual (`individualCoinPrice`), bukan total combo/event.
- Job gift berbayar yang masih menunggu diurutkan dari harga satuan tertinggi ke terendah; gift lebih mahal dicetak lebih dahulu.
- Job Free berada setelah semua job gift berbayar yang masih menunggu. Free dipilih ketika sudah tidak ada job gift berbayar yang menunggu; bila gift berbayar baru masuk sebelum Free mulai, gift itu kembali didahulukan.
- Semua job tetap memakai satu queue dan satu consumer.
- Kuantitas/combo dihitung terpisah sebagai jumlah unit baru; tidak meningkatkan harga satu gift atau tier/prioritas unit.
- Event duplikat tidak boleh menghasilkan cetakan ganda.
- Untuk harga satu gift sama, FIFO berlaku: yang masuk lebih dahulu dicetak lebih dahulu.
- Job yang sudah mulai dicetak diselesaikan sampai tuntas; gift lebih mahal yang datang saat itu tidak memotong cetakan dan dipilih pada giliran berikutnya setelah job aktif selesai.

**Belum final dan tidak boleh ditebak:**
- Kecocokan sumber harga coin harus tetap diverifikasi pada payload TikTok LIVE dan harga gift panel/catalog untuk `giftId` yang sama sebelum angka mentah `diamondCount` dipakai sebagai `individualCoinPrice`. PirateTok tidak mengambil katalog; kandidat metode adalah endpoint TikTok `webcast/gift/list/` tanpa tanda tangan terlebih dahulu, lalu gunakan cache lokal dan mapping `giftId → coinPrice` tervalidasi jika endpoint gagal/kosong. Jangan memakai sign-server berbayar atau layanan katalog pihak ketiga.
- Kuantitas combo pada kontrak gift sudah ditetapkan sebagai satu PrintJob per unit delta baru. Integrasi ke pola lembar Free/Small 4/5/6 serta pembentuk job Free/Like belum dibuat.
- Kontrak konektor yang dapat diganti sudah ditetapkan: PirateTok 0.2.1 menjadi adapter pertama, sedangkan queue/mesin cetak hanya menerima event internal. Source tepat v0.2.1 telah diperiksa; decoder membuang identitas pesan dari protobuf sebelum callback. `GiftStreakTracker` hanya menyimpan `groupId`/`repeatCount` di memori, bukan deduplikasi permanen. Manifest testdata publik juga memperlihatkan `groupId = 0` pada beberapa gift non-combo yang berbeda; karena itu groupId tidak boleh menjadi kunci anti-duplikat universal.
- Kapasitas antrean dan kebijakan saat antrean penuh.

Konsekuensi prioritas Free: bila gift berbayar terus masuk dan antreannya tidak pernah kosong, job Free dapat tertunda. Sebelum M3, selesaikan keputusan material yang masih terbuka dan jangan menyisipkan default tersembunyi ke perilaku produksi.

## Roadmap resmi dan status saat ini

Pengguna telah menyetujui roadmap berikut pada 31 Desember 2026: **M1 → M2 → M3 → M4 → M5 → M6**. Pembagian ini adalah keputusan resmi, bukan lagi usulan. Semua chat wajib mengikuti urutan dan batas kerja dalam SPEC.md.

| Milestone | Tugas utama dan batasnya | Status |
|---|---|---|
| M1 — Kunci kebutuhan dan fondasi aplikasi | Kunci kebutuhan/asset/media, identitas event dan harga, fondasi Flutter/Android, serta kontrak inti | IN PROGRESS; adapter LIVE, lifecycle, pemroses transisi murni, transaksi SQLite, kontrak awal PrintJob gift, dan 36 tes otomatis lulus pada run #16. Audit coverage source/test aman sudah selesai. Gerbang LIVE nyata, harga Coins, keputusan media/audio, hak publikasi aset, scaffold Android, dan verifikasi perangkat masih terbuka |
| M2 — Mesin cetak, video dasar, dan suara gerakan | Satu mesin cetak, tampilan utama, satu pemutar video 16:9 diuji dengan gift contoh, suara yang mengikuti gerakan, dan APK uji untuk penilaian langsung di HP. | Menunggu M1 |
| M3 — Antrean gift dan prioritas | Satu antrean dan satu consumer; keluarkan status job aktif/selesai untuk dipakai tampilan video. Gunakan data contoh, tanpa platform live. | Menunggu M1 dan M2 |
| M4 — Hubungkan event, video, dan Pengaturan | Hubungkan platform sebenarnya, status antrean ke video, dan menu untuk memasukkan/mengelola video. Tidak membuat ulang M2/M3. | Menunggu M1–M3 |
| M5 — Uji dan perbaiki seluruh aplikasi | Uji alur utuh, semua kartu, antrean, video, suara melalui APK di HP, kelancaran, memori, dan perangkat sasaran. | Menunggu M4 |
| M6 — APK final | Siapkan rilis, cek izin/media, buat dan uji APK, lalu serahkan APK. | Menunggu M5 |

### Hubungan tahap dan cara mencegah blocker

- M1 mengunci masukan untuk semua tahap: aset, aturan gift, video, suara, pemetaan video, dan bentuk data. Pertanyaan penting tidak boleh ditunda ke M3/M4.
- M2 memakai PrintJob dan perintah gift contoh. Mesin cetak, video default/pergantian simulasi, dan suara gerakan dapat diuji tanpa platform gift live.
- M3 membangun antrean dan hanya memberikan status job aktif/selesai. M3 tidak membuat pemutar video atau sistem suara.
- M4 menyambungkan sumber gift sebenarnya, status antrean, pemutar video yang sudah ada, dan Pengaturan untuk memasukkan/mengelola video. Tidak membuat ulang mesin/antrean/pemutar/suara.
- M5 menguji video, suara, dan gerakan secara bersamaan pada HP sasaran; M6 mengemas hasil yang sudah lolos pemeriksaan.

Jika suatu aturan video atau suara belum dapat dipastikan, tanyakan pada M1 atau sepakati secara tertulis penundaannya. Jangan biarkan menjadi blocker tak terduga pada M4.

Persiapan dokumentasi dan pembuatan repository tidak dihitung sebagai penyelesaian M1. Milestone hanya boleh dinyatakan selesai setelah hasilnya benar-benar ada dan diperiksa.


## Pekerjaan berikutnya yang paling berguna

Audit source dan coverage tes aman yang diminta pada sesi ini sudah selesai. Batch source/test tersimpan pada commit `177cf4a81ece7e255161ba2d263c913428d1f718` dan lulus pada Actions run #16 (36 tes). Jangan mengulang pekerjaan atau menjalankan ulang validasi tersebut bila source terkait tidak berubah.

1. Lanjutkan pembuktian TikTok LIVE nyata: apakah `common.msgId` tersedia, berbeda untuk tiap update combo sah, dan stabil pada retransmisi; periksa update/final combo, penggunaan ulang `groupId`, reconnect, serta keenam ID transport.
2. Verifikasi harga Coins satu per satu per `giftId` dari payload/panel/catalog nyata. Jangan menyimpulkan `diamondCount` otomatis harga Coins; katalog default tetap kosong.
3. Jika belum ada room LIVE sumber uji, minta satu informasi yang benar-benar diperlukan ketika LIVE menjadi pekerjaan aktif. Jangan mengarang payload, harga, atau hasil uji.
4. Selesaikan keputusan media/audio dan izin publikasi aset yang masih menjadi gerbang M1. Setelah seluruh gerbang M1 siap, baru siapkan fondasi Flutter/Android sesuai kebutuhan. M2 dan APK tetap ditahan.

Jika room LIVE belum tersedia, lanjutkan hanya gerbang M1 non-LIVE yang masih terbuka. Minta satu informasi uji ketika pembuktian LIVE benar-benar menjadi pekerjaan aktif.

## Status pengujian dan deliverable

**Aturan mutlak penggunaan GitHub Actions:** sebelum run apa pun, inventarisasikan tes lulus/belum diuji; kumpulkan tes otomatis baru yang benar-benar belum tercakup ke satu batch; audit source/format/import/dependency/workflow; lalu jalankan satu workflow gabungan pada satu SHA. Jangan menjalankan ulang bukti yang masih berlaku untuk source tak berubah. Jangan menggunakan Actions untuk dokumentasi, debugging bertahap, atau satu tes kecil.

- HEAD `main` sekarang: `939be7dd27fe7327469deef90d753b8df0bf5475`. Commit ini hanya memperbarui README. Source/test terakhir yang divalidasi berada pada `177cf4a81ece7e255161ba2d263c913428d1f718`.
- GitHub Actions run #16, ID `53014387828`, memvalidasi SHA source `177cf4a` dan selesai **success**: formatter 16 file tanpa perubahan; analyzer root tanpa masalah; 34 tes root lulus; analyzer PirateTok tanpa masalah; 2 tes PirateTok lulus. Total **36 tes**.
- Batch tersebut hanya mengubah lima file source/test dalam satu commit: gift_event_processor.dart, print_job.dart, gift_event_processor_test.dart, gift_event_store_test.dart, dan print_job_test.dart. Delapan tes baru membuktikan konkurensi dan urutan event, pembersihan satu room tanpa menghapus room lain, retry dengan coordinator yang sama, round-trip enam ID serta queueSequence, Very Large/Super beserta dedication, dan input identitas/combo/harga yang tidak valid.
- Root pubspec.yaml menetapkan Dart SDK >=3.0.0 <4.0.0, PirateTok melalui path lokal, sqflite_common ^2.5.19, sqflite_common_ffi ^2.4.8 untuk tes, dan test ^1.24.0. pubspec.lock belum dikomit. Belum ada plugin SQLite Flutter Android.
- Tes transaksi memakai sqflite_common_ffi pada runner Linux dan data lokal/fake. Tes membuktikan restart/replay, delta combo 1 → 2 → 2-final menjadi 1 → 1 → 0, rollback, pemulihan retry coordinator yang sama, urutan enqueue saat beberapa event diterima berdekatan, isolasi room, dan pembacaan ulang enam ID serta queueSequence dari SQLite.
- GiftEventProcessor.prepare menghitung GiftProcessingPlan dari snapshot lama tanpa memutasi memori. SqliteGiftEventStore menulis processed_messages, combo_progress, dan print_jobs dalam satu transaksi. GiftEventCoordinator hanya menerbitkan snapshot baru setelah commit sukses. Default commonMsgIdVerified tetap false.
- Validasi combo sekarang fail-closed pada groupId tidak positif, pengirim kosong/0, repeatCount tidak positif, dan repeatEnd di luar 0/1. Snapshot combo tersimpan yang malformed diabaikan. Validasi harga menolak katalog yang tidak cocok dengan giftId, harga tidak positif, atau nilai sumber per unit yang tidak cocok/tidak positif. Tes harga memakai fixture lokal; bukan bukti harga Coins nyata.
- Profil Small, Large, Very Large, dan Super tercakup dalam tes. Template/dedication yang diuji berasal dari katalog fixture yang ditulis untuk tes; belum ada gift Coins yang dapat dinyatakan terverifikasi untuk produksi.
- Tidak ada payload TikTok LIVE nyata untuk menguji ketersediaan/stabilitas common.msgId, retransmisi, update/final combo, penggunaan ulang groupId, reconnect, atau harga Coins. commonMsgIdVerified wajib tetap false. Koneksi atau data fake tidak boleh dianggap bukti LIVE.
- SQLite Android, penghentian paksa aplikasi pada perangkat, Flutter UI, folder android/, scaffold Android, PrintJob Free/Like, queue prioritas produksi, batas antrean, dispatch, consumer, APK baru, dan auto-print belum dibuat/diuji.
- M1 tetap IN PROGRESS. Gerbang LIVE/harga, keputusan media/audio, izin publikasi aset, serta fondasi Flutter/Android masih terbuka. M2 belum dimulai.
- Run #8–#10 dan #12–#14 adalah riwayat run gagal/terhenti saat perbaikan format dilakukan bertahap. Run #15 adalah validasi penuh sebelumnya untuk 28 tes pada source lama; run #16 adalah validasi penuh terbaru untuk batch baru. Jangan menyimpulkan penyebab suspend akun dari riwayat tersebut. Workflow hanya memvalidasi Dart core dan tidak membangun APK.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.
