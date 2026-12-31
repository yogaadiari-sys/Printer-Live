# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 1 Januari 2027. Periksa HEAD GitHub sebelum bekerja; bagian ini menggantikan snapshot lama, bukan menambah catatan harian.

## Status dan titik sambung chat berikutnya

**Milestone aktif: M1 — kunci kebutuhan dan siapkan fondasi aplikasi. Status: IN PROGRESS. M2 belum dimulai.**

### Repository dan commit terverifikasi
- Repository resmi: `yogaadiari-sys/Printer-Live` (tetap public; jangan membuat repository baru).
- Branch aplikasi: `main`. HEAD terverifikasi: `e016df25dd5f848beeef967762ec5d1de5911711`.
- Branch dokumentasi: `project-notes`. Selalu periksa HEAD branch ini langsung dari GitHub sebelum bekerja; snapshot ini diperbarui setelah sesi LIVE nyata run #1.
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
- `LiveConnector.activityEvents` menyediakan event internal privacy-minimized untuk Follow, Share, Like, Comment, dan Join dari koneksi PirateTok yang sama. Data pengirim dan teks komentar hanya menjadi penanda ketersediaan; tidak diteruskan sebagai ID/nama/isi.
- `tool/live_observer.dart` adalah program pengamatan mandiri; memakai konektor/adapter yang sudah ada, bukan APK atau aplikasi baru. Ia tidak memanggil GiftEventProcessor, tidak membuat PrintJob, dan tidak membuka database.
- Workflow `.github/workflows/tiktok-live-observer.yml` hanya manual `workflow_dispatch`, bukan otomatis. Username default sudah diisi `momskitchenponorogo`; durasi pilihan 180/300/480 detik dengan default 300 detik. Tidak terhubung dengan trigger CI utama.
- Fingerprint identitas memakai HMAC-SHA256 dengan kunci acak yang hanya hidup di memori sesi; detail event dibatasi 500 baris dan tracking identitas berbeda dibatasi 10.000. Ringkasan GitHub hanya memuat jumlah agregat.
- Katalog gift mencoba endpoint publik `webcast/gift/list/` tanpa cookie, session login, token, atau signing. Pencocokan memakai `giftId`, mempertahankan entri ganda sebagai ambigu, dan membandingkan nilai sumber dengan `diamond_count`; harga Coins tetap belum terverifikasi sampai dibandingkan dengan panel gift LIVE.

### Bukti pengujian terbaru
- GitHub Actions run #22, ID `53020594224`, pada commit `b9c110c43afdc87deb7d5eeaf6152511fac778d7` selesai **success**. Formatter: 22 file, 0 berubah; analyzer root: tanpa masalah; tes root: 46 lulus; analyzer PirateTok: tanpa masalah; tes vendor: 2 lulus. Total **48 tes**. Bukti ini tetap merujuk SHA tersebut.
- HEAD `main` saat ini `e016df25dd5f848beeef967762ec5d1de5911711`, hanya mengubah nilai default input workflow LIVE manual agar username sumber uji terisi otomatis; source Dart tidak berubah.
- Run #22 memvalidasi model/adapter Free Event, integrasi stream aktivitas pada konektor tunggal, pengamat CLI, parser katalog, privasi log/fingerprint, serta tes lama root dan vendor dalam satu workflow gabungan.
- Run #17–#20 gagal sebelum tes karena path/format belum siap; run #21 mencapai analyzer dan menemukan nilai Future katalog nullable. Semua penyebab tersebut diperbaiki sebelum run #22. Jangan mengulang percobaan ini.
- Tes pengamat/konektor dan parser katalog tetap memiliki cakupan lokal/fake, tetapi kini dilengkapi sesi LIVE nyata pada Actions run #1 (ID `53022745889`, SHA `e016df25dd5f848beeef967762ec5d1de5911711`), selesai **success**. Link: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53022745889. Handshake LIVE berhasil; observasi berlangsung 300 detik penuh setelah handshake; tidak ada error koneksi.
- Hasil LIVE nyata: Gift 109; Follow 5; Share 5; Like 121; Comment 30; Join 510. Semua enam jenis event berhasil diterima dari satu koneksi. Like melaporkan count 1.421 (bukan Like unik) dan total Like terakhir 61.871. Dari 30 komentar, teks tersedia pada payload tetapi tidak disimpan/dicetak.
- ID: `commonMsgId` tersedia 109/109 dan semuanya unik dalam sesi ini; `responseMessageMsgId` 109/109; `pushFrameLogId` 109/109 dengan satu fingerprint berulang. `commonLogId`, `giftLogId`, dan `orderId` tidak tersedia pada 109 event. Keunikan dalam satu sesi belum membuktikan perilaku retransmisi; `commonMsgIdVerified` tetap false.
- Combo: 108 event teramati; 1 event pertama yang terlihat sudah pada hitungan 101 dan 107 pembaruan delta; tidak ada event final, count turun, payload combo tidak valid, atau kandidat reuse groupId. Awal combo tidak diamati; reuse groupId dan retransmisi belum terbukti/tersangkal. Reconnect dan sinyal LIVE berakhir tidak muncul.
- Katalog unsigned mengembalikan data malformed; giftId 5655 dan 7934 tidak dapat dicocokkan. Harga Coins belum terverifikasi; `diamondCount=1` dari event bukan bukti harga Coins. Sesi ini tidak mengubah pemrosesan produksi, transaksi SQLite, PrintJob, queue, atau auto-print. Tidak ada APK yang dibuat.

### Batas yang masih berlaku
- `commonMsgIdVerified` wajib tetap `false`. Pada sampel nyata run #1, `commonMsgId` tersedia dan unik pada 109/109 event gift. Namun belum ada retransmisi atau sampel final combo yang membuktikan semantik, keunikan antar-update yang terjamin, dan stabilitas saat pengiriman ulang.
- Harga Coins per `giftId` belum diverifikasi. Pada sesi nyata, permintaan katalog unsigned mengembalikan data malformed dan giftId yang teramati belum dapat dicocokkan. `diamondCount` tetap nilai sumber mentah, bukan harga Coins otomatis. Katalog produksi tetap kosong.
- Pemakaian ulang gabungan room + pengirim + gift + `groupId` setelah combo final masih ditahan secara fail-closed. Pengamat hanya menandai kandidat reuse; tidak mengubah aturan produksi.
- Event Free sudah dapat diterima dan diamati, tetapi belum menghasilkan PrintJob Free/Like. Follow, Share, Like, Comment, dan Join dalam pengamat adalah observasi saja; antrean produksi, kapasitas, dispatch, consumer, dan aturan klaim Free belum dibuat.
- Pengamat sudah diuji pada akun LIVE publik `momskitchenponorogo` selama 300 detik setelah handshake. Perilaku reconnect, sinyal LIVE berakhir, retransmisi, event final combo, penggunaan ulang `groupId`, dan harga Coins masih belum diamati atau tidak dapat disimpulkan.
- Tidak ada payload mentah, ID pribadi, username/nama tampilan penonton, atau isi komentar yang ditulis oleh program ke log/ringkasan. Username akun publik tetap menjadi input workflow manual.
- Tes lifecycle memakai fake client. Adapter SQLite Android dan ketahanan database saat aplikasi dihentikan paksa belum diuji.
- M1 masih memiliki bukti LIVE lanjutan (retransmisi, final combo, reuse `groupId`, reconnect, akhir LIVE), harga Coins, keputusan media/audio, izin publikasi aset, dan fondasi Flutter/Android. Sesi LIVE pertama telah membuktikan penerimaan event, tetapi belum menutup semua gerbang M1. Jangan pindah ke M2 sebelum gerbang M1 terpenuhi atau penundaan disetujui secara eksplisit.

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
1. Jangan mengulang audit source/test atau CI run #22 selama source terkait tidak berubah. Audit aman, alat, tes, dan workflow manual sudah tersedia.
2. Tunggu sampai pengguna memberikan username akun publik yang sedang LIVE; baru jalankan workflow manual untuk mengumpulkan bukti gift, Free Event, identitas pesan, combo, reconnect, dan katalog. Jangan meminta username sebelum pengguna siap melakukan sesi LIVE.
3. Jika sesi LIVE belum tersedia, lanjutkan gerbang M1 non-LIVE yang masih terbuka (keputusan media/audio dan izin publikasi aset). Jangan mulai M2, membuat APK, atau membuat PrintJob Free/Like dari event observasi.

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
| M1 — Kunci kebutuhan dan fondasi aplikasi | Kunci kebutuhan/asset/media, identitas event dan harga, fondasi Flutter/Android, serta kontrak inti | IN PROGRESS; adapter LIVE, lifecycle, pemroses transisi murni, transaksi SQLite, kontrak awal PrintJob gift, 48 tes otomatis lulus pada run #22, dan sesi LIVE nyata pertama menerima keenam jenis event. Bukti lanjutan identitas/combo, harga Coins, keputusan media/audio, hak publikasi aset, scaffold Android, dan verifikasi perangkat masih terbuka |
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

Pengamatan LIVE nyata pertama telah selesai pada Actions run #1. Konektor berhasil menerima Gift dan seluruh lima Free Event dari satu koneksi selama 300 detik. Jangan mengulang sesi yang sama atau menjalankan Actions lagi tanpa alasan bukti yang jelas.

1. Pertahankan `commonMsgIdVerified=false`; sesi pertama hanya membuktikan field tersedia dan unik di sampel, bukan semantik retransmisi atau identitas yang aman untuk deduplikasi permanen.
2. Selesaikan masalah katalog unsigned yang mengembalikan data malformed. Jangan menebak harga Coins atau memakai signing service; bila perlu, cocokkan giftId dengan harga yang terlihat di panel gift.
3. Buktikan perilaku yang belum teramati (retransmisi, final combo, reuse groupId, reconnect, sinyal LIVE berakhir) hanya melalui sesi tambahan yang memang diperlukan dan direncanakan, bukan pengulangan tanpa hipotesis.
4. Lanjutkan gerbang M1 non-LIVE yang masih terbuka, terutama keputusan media/audio dan izin publikasi aset. Jangan membangun APK atau memulai M2.

## Status pengujian dan deliverable

**Aturan mutlak penggunaan GitHub Actions:** inventarisasikan cakupan sebelum run; satu workflow validasi gabungan pada satu SHA setelah preflight source/format/dependensi/workflow. Jangan mengulang bukti yang masih berlaku dan jangan memakai Actions untuk debugging bertahap atau dokumentasi.

- HEAD `main`: `e016df25dd5f848beeef967762ec5d1de5911711`. Branch `project-notes` memuat snapshot ini; periksa HEAD aktual langsung dari GitHub.
- GitHub Actions run #22, ID `53020594224`, memvalidasi SHA `b9c110c43afdc87deb7d5eeaf6152511fac778d7` dan selesai **success**: formatter 22 file tanpa perubahan; analyzer root lulus; 46 tes root lulus; analyzer PirateTok lulus; 2 tes vendor lulus. Total **48 tes lulus**.
- Root dependency menambahkan `crypto ^3.0.6` untuk fingerprint HMAC bersalt per sesi. Paket PirateTok tetap menggunakan path lokal; tidak ada token/kredensial baru.
- File utama baru: `lib/src/live/normalized_live_activity_event.dart`, `lib/src/live/piratetok_live_activity_payload_adapter.dart`, `test/live/piratetok_live_activity_payload_adapter_test.dart`, `test/live/live_activity_connector_test.dart`, `test/live/live_observer_test.dart`, `tool/live_observer.dart`, dan `.github/workflows/tiktok-live-observer.yml`. Kontrak `LiveConnector` dan `TikTokLiveConnector` diperluas dengan `activityEvents`; tidak ada koneksi kedua.
- Workflow LIVE manual tidak termasuk trigger otomatis CI utama. Tidak ada schedule, push, atau pull_request trigger untuk pengamat. Durasi observasi 180/300/480 detik; timeout langkah 11 menit dan job 12 menit.
- Pengamat menghasilkan log konsol yang disanitasi dan ringkasan agregat GitHub Actions; tidak mengunggah artifact payload. Detail event dibatasi, fingerprint berakhir bersama sesi, katalog dibatasi 2 MiB, dan katalog dipanggil hanya setelah gift pertama.
- GitHub Actions run #17–#20 berhenti sebelum seluruh tes karena kegagalan path/format; run #21 berhenti pada analyzer karena null-safety katalog. Perbaikannya dikumpulkan sebelum run #22. Catatan ini disimpan agar chat berikutnya tidak mengulang diagnosis.
- Pengujian akun publik nyata selesai pada Actions run #1, ID `53022745889`, status **success**, observasi 300 detik setelah handshake. Hasil rinci dan batas bukti tercantum di atas serta pada SPEC §13.1.5.
- Koneksi publik memakai mekanisme transport anonim PirateTok yang memperoleh cookie transport `ttwid` melalui permintaan publik. Alat tidak meminta/menggunakan cookie sesi login, password, session ID akun, token pribadi, atau signing service.
- Event Free hanya dinormalkan untuk observasi; PrintJob Free/Like, antrean produksi, consumer, Flutter UI, Android SQLite, scaffold Android, APK, dan auto-print belum dibuat. M1 tetap IN PROGRESS; M2 belum dimulai.
- Tes root/vendor dan parser katalog bersifat lokal/fake. Uji LIVE nyata terpisah pada run #1 membuktikan penerimaan keenam jenis event pada satu sesi 300 detik, tetapi bukan seluruh variasi protokol atau harga Coins. SQLite Android, perilaku perangkat, dan kesiapan mencetak otomatis tetap belum diuji.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.
