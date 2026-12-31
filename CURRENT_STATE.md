# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 1 Januari 2027, diselaraskan setelah pembuktian endpoint katalog Coins. Periksa HEAD GitHub sebelum bekerja; bagian ini menggantikan snapshot lama, bukan menambah catatan harian.

## Status dan titik sambung chat berikutnya

**Milestone aktif: M1 — kunci kebutuhan dan siapkan fondasi aplikasi. Status: IN PROGRESS. M2 belum dimulai.**

### Repository dan commit terverifikasi
- Repository resmi: `yogaadiari-sys/Printer-Live` (tetap public; jangan membuat repo baru).
- Branch aplikasi: `main`. HEAD terakhir diperiksa: `d4e99712bccef5257b2b8dcea0a40aab52abd565`.
- Branch dokumentasi: `project-notes`. HEAD wajib diperiksa langsung dari GitHub sebelum bekerja; catatan ini diperbarui pada branch tersebut.
- Commit `d4e99712` menambahkan `TikTokGiftCoinPriceCatalog`, fallback katalog regional Indonesia, dan empat tes unit. Validasi gabungan aplikasi pada Actions run #27 berhasil.
- Branch diagnostik terpisah `diagnostics/gift-coins-regional-catalog-20270101` menyimpan probe jaringan dan workflow sementara. Commit final probe: `8605bf396124d90351238e4ebce69ffa26c12053`. Jangan menganggap source pada branch diagnostik sudah masuk ke `main`.
- Perubahan pada branch `project-notes` tidak memicu workflow aplikasi. Jangan mengandalkan SHA di dokumen untuk menggantikan pemeriksaan HEAD terbaru pada chat berikutnya.

### Implementasi yang sudah ada di main
- Adapter `TikTokLiveConnector` meneruskan event internal yang telah dinormalkan; paket PirateTok 0.2.1 berada di dalam adapter. Enam ID transport disimpan terpisah: `commonMsgId`, `commonLogId`, `giftLogId`, `orderId`, `responseMessageMsgId`, dan `pushFrameLogId`.
- Konektor memiliki sinyal `liveEnded` yang terpisah dari putus jaringan biasa. Deduplikasi/combo tidak boleh dibersihkan hanya karena reconnect.
- `LiveSessionManager` kini memiliki satu `LiveConnector`, satu `SqliteGiftEventStore`, dan satu `GiftEventCoordinator`; ia berlangganan stream gift, akhir LIVE, dan error, sedangkan status koneksi serta aktivitas diteruskan.
- `LiveSessionManager.open()` membuka database dan memulihkan snapshot combo satu kali. `connect()` dilakukan eksplisit; manager tidak membuat koneksi kedua atau worker/queue tambahan.
- `GiftEventProcessor.prepare` menghitung rencana transisi tanpa mengubah state memori. `GiftEventCoordinator` memproses event berurutan dan baru menerbitkan state baru setelah penyimpanan berhasil.
- `SqliteGiftEventStore.commitEvent()` memakai snapshot committed dari satu coordinator; ia tidak memuat seluruh `combo_progress` pada setiap event. Event yang ditahan karena `commonMsgIdVerified=false` berhenti sebelum transaksi SQLite. Untuk event yang boleh disimpan, transaksi tetap memeriksa ID pesan dan menulis ID/combo/seluruh PrintJob secara atomik.
- Batas optimasi saat ini: `GiftEventProcessor.prepare` masih membuat salinan map snapshot immutable pada perubahan combo (`...snapshot.comboProgress`). Ini menghindari baca tabel SQLite berulang, tetapi masih menyalin state di memori dengan biaya yang mengikuti jumlah combo aktif. Belum ada pengukuran perangkat atau alasan terukur untuk mengganti model immutable tersebut.
- Pada `liveEnded`, manager menahan event lanjutan dari room tersebut, mengantrekan pembersihan setelah event yang lebih dahulu diterima, lalu memperbarui snapshot tanpa membaca ulang seluruh tabel. Disconnect/reconnect biasa tidak memanggil pembersihan.
- Satu unit gift baru menghasilkan satu PrintJob dengan ID stabil. Pilihan satu dari dua template tier dilakukan satu kali saat job dibuat dan disimpan; dedication Large+ tetap mengikuti tier.
- Validasi combo fail-closed: `groupId` harus positif; `senderUserId` harus ada dan setelah trim bukan kosong/`0`; `repeatCount` harus positif; `repeatEnd` hanya menerima `0` atau `1`. Baris combo tersimpan yang malformed tidak dimuat kembali.
- Pencocokan harga hanya menerima `giftId` yang sama, harga dan nilai sumber per unit yang positif, serta kecocokan nilai sumber event dengan katalog. Ini validasi konsistensi data, bukan bukti bahwa suatu harga Coins benar di TikTok.
- Database menyimpan `queueSequence` otomatis untuk urutan masuk yang stabil. Ini belum merupakan antrean dispatch berdasarkan prioritas maupun consumer produksi.
- `LiveConnector.activityEvents` menyediakan event internal privacy-minimized untuk Follow, Share, Like, Comment, dan Join dari koneksi PirateTok yang sama. Data pengirim dan teks komentar hanya menjadi penanda ketersediaan; tidak diteruskan sebagai ID/nama/isi.
- `tool/live_observer.dart` adalah program pengamatan mandiri; memakai konektor/adapter yang sudah ada, bukan APK atau aplikasi baru. Ia tidak memanggil GiftEventProcessor, tidak membuat PrintJob, dan tidak membuka database.
- Workflow `.github/workflows/tiktok-live-observer.yml` hanya manual `workflow_dispatch`, bukan otomatis. Default saat ini `eripras3_` dan 480 detik; pilihan durasi 180/300/480 detik. Tidak terhubung dengan trigger CI utama.
- Fingerprint identitas memakai HMAC-SHA256 dengan kunci acak yang hanya hidup di memori sesi; detail event dibatasi 500 baris dan tracking identitas berbeda dibatasi 10.000. Ringkasan GitHub hanya memuat jumlah agregat.
- `TikTokGiftCoinPriceCatalog` di `main` (commit `d4e99712`) masih memakai permintaan sederhana: mencoba katalog room lalu fallback regional, dengan batas respons 2 MiB dan header browser minimal. Kode ini belum memakai profil request yang terbukti berhasil pada probe terakhir.
- `LiveSessionManager.open()` masih membuat `PrintJobFactory()` default tanpa katalog harga terverifikasi dan menetapkan `commonMsgIdVerified=false`. Jadi keberhasilan pengambilan katalog belum mengaktifkan PrintJob maupun auto-print.
- Pencocokan harga harus tetap berdasarkan `giftId`, nilai katalog `diamond_count`, dan nilai mentah per-unit dari event. Kecocokan tiga sampel terdahulu adalah bukti konsistensi yang kuat, tetapi belum menggantikan pemeriksaan langsung harga Coins pada panel hadiah.

### Bukti pengujian terbaru
- GitHub Actions run #22, ID `53020594224`, SHA `b9c110c43afdc87deb7d5eeaf6152511fac778d7`: success; 46 tes root + 2 tes vendor = 48.
- GitHub Actions run #23, ID `53026115199`, SHA `41212d9293e6f027bdf79850d054a91d8945ab06`: success; 55 tes root + 2 tes vendor = 57. Batch ini mencakup parser katalog dan tes konektor tambahan.
- GitHub Actions run #24, ID `53026738174`, SHA `1dbb3854c234aaead9faf87a83dbb67b3c0b9cbd`: success; 55 tes root + 8 tes vendor = 63.
- Run #25, ID `53033074747`, SHA `c81e66e245055b3c5ae3065672d0cf996293c6e9`: gagal hanya pada analyzer karena satu import `gift_event_processor.dart` tidak dipakai; format dan verifikasi format lulus, tes tidak dijalankan.
- Run #26, ID `53033220614`, SHA `0e5be017f370280827b9ddc7917ef1c8ef9b54c7`: success; formatter dan pemeriksaan format lulus, analyzer root/vendor tanpa masalah, 58 tes root + 8 tes vendor = 66.
- Run #27, ID `53037163007`, SHA `d4e99712bccef5257b2b8dcea0a40aab52abd565`: success; 62 tes root + 8 tes vendor = 70; formatter, analyzer root, dan analyzer vendor lulus. Formatter mengubah 7 file pada worktree runner; perubahan format itu belum disalin ke `main` dan jangan disinkronkan lewat workflow khusus.
- Formatter pada run #26 mengubah enam file di worktree sementara runner (`test/live/gift_catalog_fetch_test.dart`, tes manager baru, `test/live/tiktok_live_connector_test.dart`, `tool/live_observer.dart`, serta dua tes vendor PirateTok). Perubahan format runner tidak disalin kembali ke GitHub. Jangan membuat Actions khusus format; sinkronkan bersama batch source berikutnya yang memang diperlukan.
- Pengujian LIVE nyata #1, ID `53022745889`, akun publik `momskitchenponorogo`, success; handshake berhasil dan pengamatan berjalan 300 detik. Hasil: Gift 109, Follow 5, Share 5, Like 121, Comment 30, Join 510.
- Pengujian LIVE nyata #2, ID `53028585435`, akun publik `eripras3_`, success; durasi diminta 480 detik. Pengamatan aktif sekitar 3 menit 31 detik lalu berhenti karena penanda LIVE berakhir diterima. Tidak ada error atau reconnect tercatat.
- Hasil event LIVE #2: Gift 89, Follow 17, Share 8, Like 196, Comment 458, Join 208 (976 event). Like `count` terlapor 2.164 dan total Like terakhir 160.515; keduanya bukan jumlah Like unik. Isi komentar tidak disimpan atau dicetak.
- Identitas LIVE #2: `commonMsgId` tersedia 89/89 dan 89 fingerprint unik; `responseMessageMsgId` 89/89 dan 89 unik; `pushFrameLogId` 89/89, 84 unik/5 pengulangan. `commonLogId`, `giftLogId`, `orderId` tidak tersedia 89/89.
- Combo LIVE #2: `groupId` tersedia 85/89, 9 fingerprint unik dan 76 pengulangan; 85 event combo, 9 pertama terlihat, 76 pembaruan, 8 final. Tidak ada payload invalid, count turun, kandidat reuse `groupId`, atau ID final sama yang muncul lagi.
- Katalog LIVE #2: HTTP 200, `application/json`, content-length 0, bytes diterima 0, `invalid_json`; sembilan giftId yang teramati tidak dapat dicocokkan. Penyebab respons kosong belum diketahui.
- Pengamat LIVE adalah program diagnostik mandiri, bukan APK. Ia tidak memanggil `GiftEventProcessor`/`GiftEventCoordinator`, tidak membuat PrintJob/SQLite/antrean, dan tidak menjalankan auto-print.

### Batas yang masih berlaku
- `commonMsgIdVerified` wajib tetap `false`. Dua sesi nyata menunjukkan `commonMsgId` tersedia dan unik dalam masing-masing sampel (109/109 dan 89/89), tetapi retransmisi jaringan tidak tertangkap. Keunikan satu sesi belum membuktikan identitas aman untuk deduplikasi permanen.
- Final combo sekarang sudah teramati pada 8 event di run #2. Namun penggunaan ulang kombinasi room + pengirim + gift + `groupId` setelah final belum terbukti. Pertahankan fail-closed; jangan mengizinkan hitung ulang hanya berdasarkan dugaan.
- Reconnect nyata belum teramati. Run #2 membuktikan sinyal `liveEnded` diterima ketika LIVE berakhir; ini tidak membuktikan mekanisme reconnect.
- Endpoint katalog regional sudah terbukti dapat diakses dengan profil browser lengkap pada probe #4 (897 gift rows, 889 ID harga valid; 3/3 sampel nilai event cocok). Harga Coins pada panel hadiah Indonesia belum dibandingkan langsung. `EmptyGiftCoinPriceCatalog` masih menjadi default saat `LiveSessionManager` membuat `PrintJobFactory()`; `diamondCount` tidak boleh otomatis dianggap harga Coins tanpa syarat pencocokan dan bukti panel.
- Event Follow/Share/Like/Comment/Join dapat diamati dan dinormalkan, tetapi belum menghasilkan PrintJob Free/Like. Tidak ada queue produksi, kapasitas antrean final, dispatch, atau consumer produksi.
- `TikTokLiveConnector` kini disambungkan melalui `LiveSessionManager` ke satu coordinator dan store. Ini membangun jalur penerimaan gift LIVE M1, bukan aktivasi auto-print.
- Tes SQLite saat ini menggunakan `sqflite_common_ffi` pada runner Linux. Adapter SQLite Android dan ketahanan database ketika aplikasi dihentikan paksa belum diuji.
- Belum ada Flutter UI, scaffold Android lengkap, APK, renderer, atau pengukuran RAM/CPU pada HP. Core yang lulus tes bukan bukti performa APK.
- Arah performa yang sudah ditetapkan: metode paling ringan dan mudah dipelihara dengan kualitas visual maksimal. Jangan menurunkan resolusi/detail/kelancaran untuk mengejar RAM/CPU; optimasi harus mengurangi pekerjaan berulang dan dibuktikan dengan pengukuran perangkat.
- Fokus kerja pengguna saat ini hanya penyelesaian sumber harga Coins pada M1. Jangan mengulang observasi LIVE, jangan mengubah fitur LIVE lain, dan jangan membuka pekerjaan non-LIVE M1, Dropbox/aset/audio, APK, atau M2 tanpa arahan baru.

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

### Hasil batch LIVE M1 terbaru — 1 Januari 2027
1. Integrasi satu `LiveConnector` → `LiveSessionManager` → `GiftEventCoordinator` → SQLite telah dibuat dan divalidasi pada main SHA `0e5be017f370280827b9ddc7917ef1c8ef9b54c7`; commit katalog `d4e99712` kemudian menambahkan kelas katalog dan tes tanpa mengubah gerbang identitas.
2. Snapshot combo dipulihkan satu kali saat coordinator dibuka, lalu dipakai sebagai state committed selama satu sesi. `commitEvent()` tidak lagi membaca seluruh tabel `combo_progress` per event. `GiftEventProcessor` masih menyalin map snapshot immutable di memori saat combo berubah; ini belum diukur dan tidak boleh diklaim optimal.
3. Tiga tes integrasi mencakup burst 30 gift dengan identitas belum diverifikasi (tidak ada row/job), reconnect/disconnect tanpa menghapus state, dan `liveEnded` yang membersihkan hanya room terpilih sambil menyimpan riwayat PrintJob. Tes combo/rollback terdahulu tetap dipakai.
4. Validasi aplikasi terbaru adalah Actions run #27: 62 tes root + 8 tes vendor = 70; analyzer root/vendor lulus.
5. Jangan ulangi dua sesi LIVE yang sudah selesai dan jangan menjalankan sesi LIVE ketiga. Tidak ada bukti retransmisi natural atau reconnect nyata. `commonMsgIdVerified=false` tetap dipertahankan sehingga gift belum menghasilkan PrintJob produksi.
6. Fokus aktif pengguna saat ini hanya penyelesaian sumber harga Coins. Jangan membuka ulang pekerjaan LIVE lain, UI, APK, M2, audio, atau aset tanpa arahan baru.

### Bukti katalog Coins dari probe jaringan — 1 Januari 2027
- Empat run diagnostik dilakukan pada branch terpisah. Run #1 memakai parameter minimal dan menghasilkan HTTP 200 dengan body 0 byte. Run #2 dan #3 memakai profil browser lengkap tetapi pembacaan probe terhenti karena batas 2 MiB. Ketiganya bukan bukti bahwa TikTok tidak menyediakan katalog.
- Run #4 berhasil: Actions ID `53038597658`, commit probe `8605bf396124d90351238e4ebce69ffa26c12053`. Satu permintaan GET ke endpoint katalog global `https://webcast.tiktok.com/webcast/gift/list/` memakai profil browser TikTokLive Python v7 yang disesuaikan untuk Indonesia: 27 parameter browser, header browser, region `ID`, bahasa `id`, serta cookie routing statis `tt-target-idc=useast1a`. Tidak memakai username LIVE, sesi login, cookie `sessionid`, API key, signing service, proxy, atau koneksi WebSocket.
- Hasil: HTTP 200, `status_code=0`, JSON valid 3.906.705 byte, 897 baris gift. Sebanyak 889 ID memiliki satu harga positif yang tidak ambigu; 4 ID ganda dikecualikan.
- Tiga sampel dari log LIVE lama cocok persis antara nilai mentah per-unit event dan `diamond_count` katalog: `17359` Caterpillar Chaos = 149, `10716` Blow a kiss = 1, dan `1546655` Nusantara Coin = 1. Hasilnya 3/3 cocok.
- Ini membuktikan endpoint dan profil request bisa menghasilkan katalog serta membuktikan konsistensi ketiga sampel event. Ini **belum** menjadi pemeriksaan langsung atas harga Coins yang tampak pada panel hadiah Indonesia. Jangan menyebut seluruh harga telah diverifikasi sampai bukti panel tersedia.
- Implementasi katalog pada `main` belum diselaraskan dengan request sukses: batasnya masih 2 MiB, header/parameter belum lengkap, dan katalog belum disuntikkan ke `LiveSessionManager`. Probe final hanya referensi implementasi di branch diagnostik; jangan menyalin run gagal atau menggabungkan workflow diagnostik ke aplikasi.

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
- Kecocokan harga Coin tetap memerlukan `giftId` yang sama, nilai per-unit event, dan nilai katalog/panel yang dapat ditelusuri. Endpoint katalog global TikTok `webcast/gift/list/` sudah terbukti menghasilkan JSON untuk Indonesia dengan request browser lengkap (lihat bukti probe pada bagian atas dan SPEC 13.2). Source pada `main` belum memakai request profile yang berhasil dan belum memiliki batas baca 8 MiB; jangan menganggap data dari implementasi lama sudah siap produksi. Jangan memakai sign-server berbayar atau layanan katalog pihak ketiga.
- Kuantitas combo pada kontrak gift sudah ditetapkan sebagai satu PrintJob per unit delta baru. Integrasi ke pola lembar Free/Small 4/5/6 serta pembentuk job Free/Like belum dibuat.
- Kontrak konektor yang dapat diganti sudah ditetapkan: PirateTok 0.2.1 menjadi adapter pertama, sedangkan queue/mesin cetak hanya menerima event internal. Source tepat v0.2.1 telah diperiksa; decoder membuang identitas pesan dari protobuf sebelum callback. `GiftStreakTracker` hanya menyimpan `groupId`/`repeatCount` di memori, bukan deduplikasi permanen. Manifest testdata publik juga memperlihatkan `groupId = 0` pada beberapa gift non-combo yang berbeda; karena itu groupId tidak boleh menjadi kunci anti-duplikat universal.
- Kapasitas antrean dan kebijakan saat antrean penuh.

Konsekuensi prioritas Free: bila gift berbayar terus masuk dan antreannya tidak pernah kosong, job Free dapat tertunda. Sebelum M3, selesaikan keputusan material yang masih terbuka dan jangan menyisipkan default tersembunyi ke perilaku produksi.

## Roadmap resmi dan status saat ini

Pengguna telah menyetujui roadmap berikut pada 31 Desember 2026: **M1 → M2 → M3 → M4 → M5 → M6**. Pembagian ini adalah keputusan resmi, bukan lagi usulan. Semua chat wajib mengikuti urutan dan batas kerja dalam SPEC.md.

| Milestone | Tugas utama dan batasnya | Status |
|---|---|---|
| M1 — Kunci kebutuhan dan fondasi aplikasi | Kunci kebutuhan/asset/media, identitas event dan harga, fondasi Flutter/Android, serta kontrak inti | IN PROGRESS; adapter/lifecycle LIVE, pemroses transisi murni, transaksi SQLite, kontrak PrintJob gift, dua pengamatan LIVE, dan validasi CI #27 (70 tes) tersedia. Endpoint katalog Coins Indonesia berhasil diprobe dan 3 sampel event cocok; integrasi request yang berhasil, verifikasi panel harga, serta beberapa pekerjaan M1 lain masih terbuka |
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

Fokus berikutnya adalah **menyelaraskan implementasi katalog Coin di `main` dengan satu request profile yang telah terbukti berhasil**. Jangan mengulang sesi LIVE atau mengubah fitur LIVE lain.

1. Audit source katalog pada `main` (`lib/src/live/tiktok_gift_coin_price_catalog.dart`), kode probe final pada branch `diagnostics/gift-coins-regional-catalog-20270101` commit `8605bf396124d90351238e4ebce69ffa26c12053`, dan source TikTokLive Python v7 yang menjadi acuan.
2. Ganti percobaan request minimal/room-first dengan satu pengambilan katalog global tanpa `room_id` memakai profil browser lengkap yang berhasil. Pertahankan batas respons keras 8 MiB, batas waktu, penanganan error, dan parser yang menolak ID ganda atau harga tidak positif. Jangan menyimpan body mentah atau mencetak data pribadi.
3. Satukan tes fake HTTP untuk query/header request, parsing bentuk `data.gifts`, jumlah respons besar, ID duplikat, harga invalid, status HTTP, dan kecocokan `giftId` + nilai mentah event. Semua tes baru yang relevan harus masuk ke batch yang sama.
4. Pertahankan `commonMsgIdVerified=false` dan katalog kosong sebagai default sampai kelas katalog berhasil dipakai secara aman oleh jalur runtime. Jangan membuat PrintJob atau mengaktifkan auto-print hanya karena probe jaringan berhasil.
5. Bukti katalog 3/3 cocok belum menggantikan pemeriksaan langsung harga Coins pada panel hadiah. Gunakan bukti panel yang sudah tersedia; jangan menjalankan observasi LIVE baru tanpa arahan pengguna. Jika tidak ada bukti panel, nyatakan batas itu dengan jelas dan jangan menaikkan tingkat kepastian.
6. Lakukan audit statis/format/dependency dan preflight seluruh batch sebelum **satu** workflow validasi gabungan pada satu SHA. Jangan menjalankan probe jaringan lagi, jangan mengulang LIVE, dan jangan membuat run khusus dokumentasi.

Probe final: [Actions run #4](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53038597658). Validasi source `main`: [Actions run #27](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53037163007).

## Status pengujian dan deliverable

**GitHub Actions:**
- `main` HEAD terakhir diperiksa: `d4e99712bccef5257b2b8dcea0a40aab52abd565`.
- Run #22 `53020594224`: 46 root + 2 vendor = 48 tes; success.
- Run #23 `53026115199`: 55 root + 2 vendor = 57 tes; success.
- Run #24 `53026738174`: 55 root + 8 vendor = 63 tes; success.
- Run #25 `53033074747`: analyzer gagal karena satu import tidak terpakai; tes dilewati.
- Run #26 `53033220614`: 58 root + 8 vendor = 66 tes; success.
- Run #27 `53037163007`: 62 root + 8 vendor = 70 tes; success pada SHA `d4e99712bccef5257b2b8dcea0a40aab52abd565`.
- Lima file pernah diformat di worktree sementara oleh run #23/#24; run #26 memformat enam file tambahan di worktree sementara. Hasil formatter tidak disalin ke repository; sinkronkan hanya bersama batch source berikutnya yang substantif, tanpa run formatter-only.
- Workflow LIVE manual `.github/workflows/tiktok-live-observer.yml` hanya memakai `workflow_dispatch`, pilihan 180/300/480 detik, default saat ini `eripras3_` dan 480 detik. Tidak terhubung ke trigger CI utama.

**Pengamatan LIVE nyata:**
- Run #1 `53022745889`, `momskitchenponorogo`: 300 detik, 109 Gift, Follow 5, Share 5, Like 121, Comment 30, Join 510.
- Run #2 `53028585435`, `eripras3_`: 480 detik diminta, 3 menit 31 detik aktif sampai LIVE berakhir. 89 Gift, Follow 17, Share 8, Like 196, Comment 458, Join 208. Terdapat 85 event combo dengan 8 final. `liveEnded` diterima; tidak ada error/reconnect. Permintaan katalog dari observer lama memakai profil minimal dan menghasilkan body kosong; hasil ini sudah diselidiki terpisah oleh probe katalog global dengan profil browser lengkap.
- Kedua sesi adalah pengamatan publik tanpa login pribadi dan tidak membuat PrintJob, SQLite produksi, antrean, atau auto-print.

**Yang belum tersedia atau belum diuji:**
- Flutter UI, scaffold Android lengkap, adapter SQLite Android, renderer/animasi, queue scheduler/consumer produksi, APK, dan pengukuran RAM/CPU/frame drop pada HP.
- Retransmisi `commonMsgId`, reuse `groupId` setelah final, verifikasi langsung harga Coins pada panel, dan integrasi katalog hasil probe ke runtime.
- Event Free/Like production PrintJob dan auto-print tetap tidak dibuat.
- M1 masih IN PROGRESS; M2 belum dimulai. Fokus aktif pengguna: LIVE M1 saja.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.
