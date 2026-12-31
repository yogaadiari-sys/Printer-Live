# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 1 Januari 2027, diperbarui setelah LIVE Observer #4 dan keputusan pengguna untuk menunda uji identitas lanjutan sampai APK tersedia. Periksa HEAD GitHub sebelum bekerja; bagian ini menggantikan snapshot lama, bukan menambah catatan harian.

## Hasil LIVE Observer #4 dan status gerbang identitas — 1 Januari 2027

- Source `main` tetap pada SHA `7bdea2cf8783cfea76fba8875c4d3427f06571ef`. Actions #30 (ID `53045267975`) success: 71 tes root + 8 tes vendor = 79; format, analyzer root/vendor, dan kedua test suite lulus.
- Decoder protobuf pada SHA tersebut memperbaiki pembacaan `commonLogId`, `giftLogId`, dan `orderId` menjadi string. `commonMsgId` tetap berasal dari `CommonMessageData.msgId` (field 2, int64); ID envelope/frame lain tetap terpisah. Statistik historis 0/109 dan 0/89 untuk tiga ID string adalah tidak valid karena decoder sebelumnya salah.
- LIVE Observer #4: [Actions run #4](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53048668480), success pada SHA `7bdea2c`; username publik `abukultsum116gmail.com`; handshake LIVE berhasil; observasi 300 detik; 123 gift diterima; disconnect 0; reconnect 0; error 0.
- Identitas #4: `commonMsgId` tersedia 123/123, fingerprint unik 123, pengulangan 0. `commonLogId` dan `giftLogId` masing-masing tersedia 123/123, unik 90, pengulangan 33. `orderId` tersedia 0/123. `responseMessageMsgId` tersedia 123/123 dan unik 123. `pushFrameLogId` tersedia 123/123, unik 92, pengulangan 31. `groupId` tersedia 117/123, unik 38, pengulangan 79.
- Combo #4: 112 event; 33 pertama terlihat; 79 pembaruan; 33 final; payload tidak valid 0; count turun 0; kandidat penggunaan ulang `groupId` 0; ID final sama muncul lagi 0. Penanda LIVE berakhir tidak terlihat sebelum durasi observasi habis.
- Retransmisi, reconnect nyata, dan penggunaan ulang `groupId` setelah final tidak teramati. Ini tidak membuktikan ketiganya mustahil. Shape/fingerprint berulang bukan bukti retransmisi pesan yang sama.
- **Keputusan pengguna:** hentikan observasi LIVE mandiri untuk mengejar bukti replay/reconnect. Tunda pengujian praktis identitas/replay/reuse/reconnect sampai APK tersedia untuk pengujian perangkat/integrasi. Penundaan ini tidak mengubah syarat teknis untuk mengaktifkan produksi.
- `commonMsgIdVerified=false` wajib dipertahankan. Tidak ada PrintJob produksi atau auto-print; jangan memakai fallback `groupId`, `orderId`, waktu, pengirim, atau harga.
- Observer memakai HMAC-SHA256 dengan secret acak per sesi, tidak menulis ID mentah/teks komentar/identitas penonton, membatasi detail 500 baris dan map 10.000 entri. Counter overflow untuk set tag identifier tidak tersedia; angka unik berpotensi tersaturasi. Shape dibandingkan dari field ternormalisasi, bukan byte protobuf mentah.
- `processed_messages` tidak memiliki TTL/batas row per room dan dibersihkan hanya oleh `liveEnded` eksplisit. Force-stop/sinyal akhir yang hilang dapat meninggalkan row. Saat gate false, event berhenti sebelum transaksi. Jangan menambah TTL/purge tanpa replay window dan siklus room yang jelas.

## Status dan titik sambung chat berikutnya

**Milestone aktif: M1 — kunci kebutuhan dan siapkan fondasi aplikasi. Status: IN PROGRESS. M2 belum dimulai.**

### Repository dan commit terverifikasi
- Repository resmi: `yogaadiari-sys/Printer-Live` (tetap public; jangan membuat repo baru).
- Branch aplikasi: `main`. HEAD saat handoff adalah `2d976cd4e910049544210989515e36d285aef9da` (commit README dokumentasi saja); source aplikasi yang terakhir tervalidasi tetap `7bdea2cf8783cfea76fba8875c4d3427f06571ef` (Actions #30). Source M1 terakhir diformat pada `3de4a08b3acac0869ac1de56f3d979c8d18184ab`; implementasi semantik harga ada pada `1aecfb5c21a58b03c155cd3b2edc62a850dc1def`.
- Branch dokumentasi: `project-notes`. HEAD wajib diperiksa langsung dari GitHub sebelum bekerja; catatan ini diperbarui pada branch tersebut.
- Commit `6ab2e2d` menyelaraskan request katalog global, parser, cache 24 jam, batas streaming 8 MiB, serta injeksi ke `LiveSessionManager`. Commit `1aecfb5` menambahkan bukti semantik harga Coins Indonesia dan tes pemetaan tiga sampel; commit `3de4a08` menyimpan hasil formatter M1.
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
- Pencocokan harga menerima `giftId` yang sama, harga positif, nilai sumber per unit positif yang sama persis dengan event, dan basis bukti harga yang sesuai region. Model memisahkan semantik field katalog dari pemeriksaan langsung panel pengguna.
- Database menyimpan `queueSequence` otomatis untuk urutan masuk yang stabil. Ini belum merupakan antrean dispatch berdasarkan prioritas maupun consumer produksi.
- `LiveConnector.activityEvents` menyediakan event internal privacy-minimized untuk Follow, Share, Like, Comment, dan Join dari koneksi PirateTok yang sama. Data pengirim dan teks komentar hanya menjadi penanda ketersediaan; tidak diteruskan sebagai ID/nama/isi.
- `tool/live_observer.dart` adalah program pengamatan mandiri; memakai konektor/adapter yang sudah ada, bukan APK atau aplikasi baru. Ia tidak memanggil GiftEventProcessor, tidak membuat PrintJob, dan tidak membuka database.
- Workflow `.github/workflows/tiktok-live-observer.yml` hanya manual `workflow_dispatch`, bukan otomatis. Default saat ini `eripras3_` dan 480 detik; pilihan durasi 180/300/480 detik. Tidak terhubung dengan trigger CI utama.
- Fingerprint identitas memakai HMAC-SHA256 dengan kunci acak yang hanya hidup di memori sesi; detail event dibatasi 500 baris dan tracking identitas berbeda dibatasi 10.000. Ringkasan GitHub hanya memuat jumlah agregat.
- `TikTokGiftCoinPriceCatalog` pada `main` memakai satu request global TikTok tanpa `room_id`, profil browser lengkap dari probe, batas streaming keras 8 MiB, timeout, parser fail-safe, penolakan ID ganda, dan cache lokal 24 jam.
- `LiveSessionManager.open()` memuat katalog Indonesia ke `PrintJobFactory` default. `commonMsgIdVerified=false` tetap dipertahankan sehingga integrasi harga tidak mengaktifkan PrintJob produksi atau auto-print.
- Bukti harga disimpan dalam dua tingkat: `coinPriceSemanticsVerified` untuk pemetaan field katalog yang telah dikonfirmasi bagi region Indonesia; `panelPriceVerified` hanya untuk pemeriksaan langsung pada panel pengguna dan tetap false.

### Bukti pengujian terbaru
- GitHub Actions run #22, ID `53020594224`, SHA `b9c110c43afdc87deb7d5eeaf6152511fac778d7`: success; 46 tes root + 2 tes vendor = 48.
- GitHub Actions run #23, ID `53026115199`, SHA `41212d9293e6f027bdf79850d054a91d8945ab06`: success; 55 tes root + 2 tes vendor = 57. Batch ini mencakup parser katalog dan tes konektor tambahan.
- GitHub Actions run #24, ID `53026738174`, SHA `1dbb3854c234aaead9faf87a83dbb67b3c0b9cbd`: success; 55 tes root + 8 tes vendor = 63.
- Run #25, ID `53033074747`, SHA `c81e66e245055b3c5ae3065672d0cf996293c6e9`: gagal hanya pada analyzer karena satu import `gift_event_processor.dart` tidak dipakai; format dan verifikasi format lulus, tes tidak dijalankan.
- Run #26, ID `53033220614`, SHA `0e5be017f370280827b9ddc7917ef1c8ef9b54c7`: success; formatter dan pemeriksaan format lulus, analyzer root/vendor tanpa masalah, 58 tes root + 8 tes vendor = 66.
- Run #27, ID `53037163007`, SHA `d4e99712bccef5257b2b8dcea0a40aab52abd565`: success; 62 tes root + 8 tes vendor = 70; formatter, analyzer root, dan analyzer vendor lulus. Formatter mengubah 7 file pada worktree runner; perubahan format itu belum disalin ke `main` dan jangan disinkronkan lewat workflow khusus.
- Run #28, ID `53041204867`, SHA `6ab2e2d0e35d55e774edb99929b29cc10664ec7d`: success; 70 tes root + 8 tes vendor = 78; analyzer root/vendor lulus.
- Run #29, ID `53043311271`, diuji pada SHA `1aecfb5c21a58b03c155cd3b2edc62a850dc1def`: success; 71 tes root + 8 tes vendor = 79; formatter/verifikasi format dan analyzer root/vendor lulus. Step terakhir menyinkronkan empat file format M1 ke commit `3de4a08` tanpa memicu Actions kedua.\n- Run #30, ID `53045267975`, pada SHA `7bdea2cf8783cfea76fba8875c4d3427f06571ef`: success; 71 tes root + 8 tes vendor = 79; memvalidasi perbaikan tipe string decoder dan seluruh tes root/vendor.
- Formatter pada run #29 mengubah 9 file di worktree sementara, tetapi hanya empat file format yang terkait M1 disinkronkan ke `main` melalui step terakhir. Lima file lain yang tidak terkait M1 sengaja tidak ikut diubah. Tidak ada workflow formatter-only.
- Pengujian LIVE nyata #1, ID `53022745889`, akun publik `momskitchenponorogo`, success; handshake berhasil dan pengamatan berjalan 300 detik. Hasil: Gift 109, Follow 5, Share 5, Like 121, Comment 30, Join 510.
- Pengujian LIVE nyata #2, ID `53028585435`, akun publik `eripras3_`, success; durasi diminta 480 detik. Pengamatan aktif sekitar 3 menit 31 detik lalu berhenti karena penanda LIVE berakhir diterima. Tidak ada error atau reconnect tercatat.\n- Pengujian LIVE nyata #4, ID `53048668480`, akun publik `abukultsum116gmail.com`, success pada decoder yang telah diperbaiki; handshake LIVE berhasil, observasi 300 detik, 123 gift, tidak ada disconnect/error/reconnect. Identitas dan combo dirinci di bagian awal CURRENT_STATE dan DECISION_LOG BH.
- Hasil event LIVE #2: Gift 89, Follow 17, Share 8, Like 196, Comment 458, Join 208 (976 event). Like `count` terlapor 2.164 dan total Like terakhir 160.515; keduanya bukan jumlah Like unik. Isi komentar tidak disimpan atau dicetak.
- Identitas LIVE #2: `commonMsgId` tersedia 89/89 dan 89 fingerprint unik; `responseMessageMsgId` 89/89 dan 89 unik; `pushFrameLogId` 89/89, 84 unik/5 pengulangan. Laporan lama bahwa commonLogId/giftLogId/orderId tidak tersedia 89/89 tidak valid karena decoder salah membaca field string.
- Combo LIVE #2: `groupId` tersedia 85/89, 9 fingerprint unik dan 76 pengulangan; 85 event combo, 9 pertama terlihat, 76 pembaruan, 8 final. Tidak ada payload invalid, count turun, kandidat reuse `groupId`, atau ID final sama yang muncul lagi.
- Katalog LIVE #2: HTTP 200, `application/json`, content-length 0, bytes diterima 0, `invalid_json`; sembilan giftId yang teramati tidak dapat dicocokkan. Penyebab respons kosong belum diketahui.
- Pengamat LIVE adalah program diagnostik mandiri, bukan APK. Ia tidak memanggil `GiftEventProcessor`/`GiftEventCoordinator`, tidak membuat PrintJob/SQLite/antrean, dan tidak menjalankan auto-print.

### Batas yang masih berlaku
- `commonMsgIdVerified` wajib tetap `false`. Dua sesi nyata menunjukkan `commonMsgId` tersedia dan unik dalam masing-masing sampel (109/109 dan 89/89), tetapi retransmisi jaringan tidak tertangkap. Keunikan satu sesi belum membuktikan identitas aman untuk deduplikasi permanen.
- Final combo sekarang sudah teramati pada 8 event di run #2. Namun penggunaan ulang kombinasi room + pengirim + gift + `groupId` setelah final belum terbukti. Pertahankan fail-closed; jangan mengizinkan hitung ulang hanya berdasarkan dugaan.
- Reconnect nyata belum teramati. Run #2 membuktikan sinyal `liveEnded` diterima ketika LIVE berakhir; ini tidak membuktikan mekanisme reconnect.
- Endpoint katalog global TikTok berhasil untuk Indonesia: 897 gift rows, 889 ID dengan satu harga positif yang tidak ambigu, 4 ID duplikat dikecualikan. Runtime main sudah memuatnya dengan cache 24 jam dan parser fail-safe.
- Pemetaan `diamond_count` → viewer Coins untuk Indonesia telah dikonfirmasi secara semantik oleh dokumentasi teknis web-player dan katalog regional independen. Tiga sampel LIVE lama cocok 3/3: Caterpillar Chaos 149, Blow a kiss 1, Nusantara Coin 1. Flag `panelPriceVerified` tetap false karena tangkapan langsung panel pengguna tidak tersedia.
- Region selain Indonesia tidak mendapat status semantik Coin price tanpa bukti regional tersendiri. `commonMsgIdVerified=false` tetap menjadi pengunci runtime; tidak ada PrintJob produksi atau auto-print.
- Tes SQLite saat ini menggunakan `sqflite_common_ffi` pada runner Linux. Adapter SQLite Android dan ketahanan database ketika aplikasi dihentikan paksa belum diuji.
- Belum ada Flutter UI, scaffold Android lengkap, APK, renderer, atau pengukuran RAM/CPU pada HP. Core yang lulus tes bukan bukti performa APK.
- Arah performa yang sudah ditetapkan: metode paling ringan dan mudah dipelihara dengan kualitas visual maksimal. Jangan menurunkan resolusi/detail/kelancaran untuk mengejar RAM/CPU; optimasi harus mengurangi pekerjaan berulang dan dibuktikan dengan pengukuran perangkat.
- Pengguna menyetujui penundaan uji praktis replay/reconnect/reuse identitas sampai APK tersedia. Jangan menjalankan observer LIVE mandiri lagi hanya untuk mengejar kondisi yang tidak muncul; jangan mengulang audit decoder atau katalog Coins. `commonMsgIdVerified=false` tetap wajib dan tidak boleh dibuka hanya karena Run #4 sukses.\n- **Langkah berikutnya: tuntaskan sisa M1 dalam satu rangkaian kerja yang koheren.** Audit pembentukan job Free/Like dan integrasi unit delta ke lembar Free/Small 4/5/6; tetapkan kapasitas antrean dan penanganan saat penuh; periksa aset video/audio yang benar-benar tersedia dan kunci aturan video, suara, serta perilaku beberapa gift menunggu; telusuri apakah override gift warisan dapat dipastikan; lalu siapkan fondasi Flutter/Android minimal dan verifikasi build dasar. Jangan mulai renderer/animasi M2 sebelum M1 memenuhi kriteria roadmap. APK untuk penilaian visual pengguna menjadi deliverable M2.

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
1. Katalog global TikTok tanpa `room_id` sudah terintegrasi ke `LiveSessionManager` → `PrintJobFactory` default. Request memakai profil browser yang terbukti, batas streaming keras 8 MiB, timeout 18 detik, parser fail-safe, dan cache 24 jam.
2. Pemetaan field `diamond_count` sebagai harga viewer Coins sudah dikonfirmasi untuk region Indonesia melalui dokumentasi teknis web-player dan katalog harga Indonesia independen. Tiga sampel event lama cocok 3/3 berdasarkan `giftId` dan nilai per-unit: Caterpillar Chaos 149, Blow a kiss 1, Nusantara Coin 1.
3. Factory kini mengeluarkan `individualCoinPrice` dan tier untuk gift Indonesia ketika `giftId` sama dan nilai mentah per-unit cocok. Bukti semantik regional dipisahkan dari bukti panel langsung; `panelPriceVerified=false` tetap benar karena tidak ada rekaman panel pengguna. Region lain tetap tertahan.
4. Tes baru memverifikasi ketiga sampel hingga job berstatus ready dan memastikan katalog US tidak otomatis dipakai sebagai Coin price. Actions #29 sukses: 71 tes root + 8 tes vendor = 79; formatter dan analyzer root/vendor lulus.
5. Workflow Actions menyimpan empat file M1 yang diformat dalam commit `3de4a08`; lima file lain yang kebetulan diformat di runner tidak ikut diubah.
6. `commonMsgIdVerified=false` tetap utuh. Harga/tier factory yang siap tidak berarti manager menerima atau menyimpan event produksi, dan tidak mengaktifkan auto-print. Tidak ada LIVE baru atau probe jaringan baru.

### Bukti katalog Coins dari probe jaringan — 1 Januari 2027
- Empat run diagnostik dilakukan pada branch terpisah. Run #1 memakai parameter minimal dan menghasilkan HTTP 200 dengan body 0 byte. Run #2 dan #3 memakai profil browser lengkap tetapi pembacaan probe terhenti karena batas 2 MiB. Ketiganya bukan bukti bahwa TikTok tidak menyediakan katalog.
- Run #4 berhasil: Actions ID `53038597658`, commit probe `8605bf396124d90351238e4ebce69ffa26c12053`. Satu permintaan GET ke endpoint katalog global `https://webcast.tiktok.com/webcast/gift/list/` memakai profil browser TikTokLive Python v7 yang disesuaikan untuk Indonesia: 27 parameter browser, header browser, region `ID`, bahasa `id`, serta cookie routing statis `tt-target-idc=useast1a`. Tidak memakai username LIVE, sesi login, cookie `sessionid`, API key, signing service, proxy, atau koneksi WebSocket.
- Hasil: HTTP 200, `status_code=0`, JSON valid 3.906.705 byte, 897 baris gift. Sebanyak 889 ID memiliki satu harga positif yang tidak ambigu; 4 ID ganda dikecualikan.
- Tiga sampel dari log LIVE lama cocok persis antara nilai mentah per-unit event dan `diamond_count` katalog: `17359` Caterpillar Chaos = 149, `10716` Blow a kiss = 1, dan `1546655` Nusantara Coin = 1. Hasilnya 3/3 cocok.
- Probe ini membuktikan endpoint/profil request menghasilkan katalog dan tiga sampel event cocok. Ini bukan tangkapan layar panel akun pengguna; `panelPriceVerified` tetap false. Namun bukti semantik web-player dan pembanding regional mendukung pemetaan `diamond_count` sebagai harga viewer Coins untuk region Indonesia, dan status itu telah diterapkan terpisah melalui `coinPriceSemanticsVerified` (lihat SPEC 13.2 dan DECISION_LOG BE). Jangan memperluas klaim ini menjadi pemeriksaan panel langsung atau pencocokan independen setiap 889 ID satu per satu.
- Implementasi pada `main` sekarang memakai profil request yang terbukti, batas streaming 8 MiB, timeout, parser fail-safe, cache 24 jam, serta injeksi katalog Indonesia ke factory default `LiveSessionManager` (implementasi katalog pada `6ab2e2d`, semantik harga pada `1aecfb5`, sinkronisasi formatter pada `3de4a08`). Branch diagnostik tetap hanya menyimpan probe/artefak sementara dan bukan dependency runtime. Jangan menggabungkan workflow diagnostik ke aplikasi.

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
- Sumber harga Coins Indonesia sudah diintegrasikan dan divalidasi: katalog global TikTok `webcast/gift/list/` memakai profil browser yang terbukti, batas streaming 8 MiB, timeout, parser fail-safe, dan cache 24 jam. `coinPriceSemanticsVerified` hanya aktif untuk region `ID`; factory tetap mensyaratkan `giftId` sama, harga positif, dan kecocokan persis nilai event per-unit. `panelPriceVerified=false` karena panel akun pengguna tidak direkam langsung, tetapi hal itu bukan lagi blocker pemetaan semantik Indonesia. Jangan mengaktifkan region lain tanpa bukti regional dan jangan memakai sign-server berbayar atau API katalog pihak ketiga.
- Kuantitas combo pada kontrak gift sudah ditetapkan sebagai satu PrintJob per unit delta baru. Integrasi ke pola lembar Free/Small 4/5/6 serta pembentuk job Free/Like belum dibuat.
- Kontrak konektor yang dapat diganti sudah ditetapkan: PirateTok 0.2.1 menjadi adapter pertama, sedangkan queue/mesin cetak hanya menerima event internal. Source tepat v0.2.1 telah diperiksa; decoder membuang identitas pesan dari protobuf sebelum callback. `GiftStreakTracker` hanya menyimpan `groupId`/`repeatCount` di memori, bukan deduplikasi permanen. Manifest testdata publik juga memperlihatkan `groupId = 0` pada beberapa gift non-combo yang berbeda; karena itu groupId tidak boleh menjadi kunci anti-duplikat universal.
- Kapasitas antrean dan kebijakan saat antrean penuh.

Konsekuensi prioritas Free: bila gift berbayar terus masuk dan antreannya tidak pernah kosong, job Free dapat tertunda. Sebelum M3, selesaikan keputusan material yang masih terbuka dan jangan menyisipkan default tersembunyi ke perilaku produksi.

## Roadmap resmi dan status saat ini

Pengguna telah menyetujui roadmap berikut pada 31 Desember 2026: **M1 → M2 → M3 → M4 → M5 → M6**. Pembagian ini adalah keputusan resmi, bukan lagi usulan. Semua chat wajib mengikuti urutan dan batas kerja dalam SPEC.md.

| Milestone | Tugas utama dan batasnya | Status |
|---|---|---|
| M1 — Kunci kebutuhan dan fondasi aplikasi | Kunci kebutuhan/asset/media, identitas event dan harga, fondasi Flutter/Android, serta kontrak inti | IN PROGRESS; fondasi LIVE, decoder enam ID, katalog Coins Indonesia, kontrak PrintJob gift, dan 79 tes otomatis tersedia. LIVE Observer #1/#2/#4 berhasil; #4 menerima 123 gift. Uji replay/reconnect/reuse ditunda sampai APK tersedia, dengan `commonMsgIdVerified=false` tetap wajib. Sisa M1: Free/Like dan integrasi lembar 4/5/6, kapasitas antrean, keputusan video/audio berbasis aset nyata, audit override gift, serta fondasi Flutter/Android minimal. |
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

Harga Coins Indonesia telah selesai; jangan ulangi probe atau integrasinya.

Fokus berikutnya adalah observasi LIVE setelah perbaikan decoder:
1. Gunakan workflow manual dengan username akun publik yang sedang LIVE dan relevan untuk gift/combo. Jangan otomatis mengulang akun sesi #1/#2. Observasi baru diperlukan untuk mengukur commonLogId/giftLogId/orderId setelah decoder benar.
2. Untuk ID update combo, amati scope room+sender+gift+groupId yang sama dengan repeatCount meningkat/final; commonMsgId setiap pesan harus berbeda.
3. Untuk replay stability, perlu satu pesan logis yang diketahui benar-benar dikirim ulang transport/server atau packet replay yang asal pengulangannya terbukti. Shape sama saja bukan bukti.
4. Untuk reuse groupId, perlu streak baru setelah final pada scope sama, commonMsgId baru, dan pola awal combo. Untuk reconnect, perlu gangguan jaringan nyata ketika combo aktif lalu bukti event/count setelah tersambung.
5. Pertahankan commonMsgIdVerified=false; jangan fallback ke groupId/orderId/waktu/nama/harga; jangan aktifkan PrintJob produksi/auto-print. Retensi tanpa TTL harus dinilai bersama replay window.

Workflow manual: https://github.com/yogaadiari-sys/Printer-Live/actions/workflows/tiktok-live-observer.yml

## Status pengujian dan deliverable

**GitHub Actions:**
- `main` HEAD terakhir diperiksa: `7bdea2cf8783cfea76fba8875c4d3427f06571ef` (commit terakhir hanya README; source/test M1 terformat pada `3de4a08b3acac0869ac1de56f3d979c8d18184ab`; integrasi semantik harga pada `1aecfb5c21a58b03c155cd3b2edc62a850dc1def`).
- Run #22 `53020594224`: 46 root + 2 vendor = 48 tes; success.
- Run #23 `53026115199`: 55 root + 2 vendor = 57 tes; success.
- Run #24 `53026738174`: 55 root + 8 vendor = 63 tes; success.
- Run #25 `53033074747`: analyzer gagal karena satu import tidak terpakai; tes dilewati.
- Run #26 `53033220614`: 58 root + 8 vendor = 66 tes; success.
- Run #27 `53037163007`: 62 root + 8 vendor = 70 tes; success pada SHA `d4e99712bccef5257b2b8dcea0a40aab52abd565`.
- Sinkronisasi formatter yang tertinggal diselesaikan oleh Actions #29: empat file M1 berubah pada commit `3de4a08`; file format lain yang tidak terkait M1 sengaja tidak disertakan. Tidak ada Actions formatter-only.
- Workflow LIVE manual `.github/workflows/tiktok-live-observer.yml` hanya memakai `workflow_dispatch`, pilihan 180/300/480 detik, default saat ini `eripras3_` dan 480 detik. Tidak terhubung ke trigger CI utama.

**Pengamatan LIVE nyata:**
- Run #1 `53022745889`, `momskitchenponorogo`: 300 detik, 109 Gift, Follow 5, Share 5, Like 121, Comment 30, Join 510.
- Run #2 `53028585435`, `eripras3_`: 480 detik diminta, 3 menit 31 detik aktif sampai LIVE berakhir. 89 Gift, Follow 17, Share 8, Like 196, Comment 458, Join 208. Terdapat 85 event combo dengan 8 final. `liveEnded` diterima; tidak ada error/reconnect. Permintaan katalog dari observer lama memakai profil minimal dan menghasilkan body kosong; hasil ini sudah diselidiki terpisah oleh probe katalog global dengan profil browser lengkap.
- Kedua sesi adalah pengamatan publik tanpa login pribadi dan tidak membuat PrintJob, SQLite produksi, antrean, atau auto-print.

**Yang belum tersedia atau belum diuji:**
- Flutter UI, scaffold Android lengkap, adapter SQLite Android, renderer/animasi, queue scheduler/consumer produksi, APK, dan pengukuran RAM/CPU/frame drop pada HP.
- Retransmisi `commonMsgId`, reuse `groupId` setelah final, dan reconnect nyata belum teramati. Pemeriksaan langsung panel pengguna tidak tersedia, tetapi pemetaan semantik Coins region Indonesia sudah didukung bukti regional dan terintegrasi; `panelPriceVerified=false` bukan blocker untuk mapping tersebut.
- Event Free/Like production PrintJob dan auto-print tetap tidak dibuat.
- M1 masih IN PROGRESS; M2 belum dimulai. Fokus kerja berikutnya: gerbang identitas dan deduplikasi LIVE, bukan pengulangan katalog Coins.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.
