# CURRENT_STATE — PFP Printer Android

> Snapshot kesinambungan diselaraskan 1 Januari 2027 setelah verifikasi ulang branch aplikasi, branch M2, dan branch dokumentasi. Selalu periksa ulang HEAD GitHub sebelum bekerja.

## Status utama

**Milestone aktif: M2 — AUDIT AWAL SELESAI; IMPLEMENTASI SOURCE BELUM DIMULAI. M1 SELESAI pada 1 Januari 2027.**

Fondasi Flutter/Android dan integrasi core M1 telah melewati validasi gabungan. Pemeriksaan aset media selesai; tidak ada video pendamping atau efek suara printer yang tersedia, dan pengguna telah menyetujui standar impor video serta pembagian kerja player M2/importer M4. Jangan mengulang pekerjaan core atau Flutter/Android yang sudah lulus.

Audit awal M2 selesai pada 1 Januari 2027. Verifikasi ulang terbaru memastikan source aplikasi masih belum memiliki renderer Canvas 2D, animasi mekanisme runtime, player video, atau audio manager; belum ada source M2 yang di-commit. **Fixture MP4 debug-only belum dibuat dan belum diuji.** Klaim pada sesi sebelumnya bahwa file MP4 uji sudah disiapkan adalah keliru; jangan menganggap file tersebut tersedia. Ketiadaan video/audio final bukan blocker M2: fixture sementara dapat dibuat pada batch M2 dan dikecualikan dari APK rilis; efek suara natural dipilih setelah fase/durasi gerak nyata tersedia.

## Repository dan checkpoint terverifikasi

- Repository resmi: `yogaadiari-sys/Printer-Live`; branch aplikasi: `main`; branch dokumentasi: `project-notes`.
- HEAD `main` yang diverifikasi saat penyelarasan ini: `256440f724df4758ddd3da17d5566ea7cc86427a` (commit `docs: update README after M2 audit`). Commit tersebut adalah pembaruan README/dokumentasi; tidak mengubah source aplikasi.
- Commit source/scaffold aplikasi M1 terakhir yang tercatat: `9a0324e7d5fd4f84fbb92a06e52444bad531fd3f`. Tidak ada perubahan source M2 setelahnya.
- Branch kerja yang sudah dibuat: `m2/engine-player-foundation-20270101`. Saat diverifikasi, HEAD-nya sama persis dengan `main`, yaitu `256440f724df4758ddd3da17d5566ea7cc86427a`; branch belum berisi commit implementasi atau perubahan source.
- HEAD `project-notes` sebelum penyelarasan dokumen ini: `63d5c50579dc622e8bbba121c88cd94d2b8dc119`. Setelah commit penyelarasan, chat baru wajib membaca HEAD aktual lagi.
- Commit PR #2 yang diuji oleh Actions: `bbc654a9554a3b81b471c097cf1078c225d26b9`. PR #2 telah di-squash-merge ke `main`; isinya memisahkan UI Pengaturan dari implementasi SQLite melalui `AppSettingsRepository`.
- GitHub Actions run #41 (ID `53125584286`): SUCCESS. Formatter/analyzer root, vendor, dan Flutter lulus; 96 tes root, 8 tes PirateTok, dan 4 tes Flutter lulus; build `flutter build apk --debug` sukses.
- Run #41 tidak mengunggah artifact APK. File APK dari run tersebut tidak tersedia sebagai unduhan dan tidak ada uji instalasi pada HP.
- Run #40 sebelumnya cancelled akibat pola tes widget yang menunggu SQLite dalam fake-async widget test. PR #2 memperbaiki akar masalah; jangan mengembalikan pendekatan `tester.runAsync`.
- Tidak ada hasil uji perangkat Android, pengukuran RAM/CPU/frame drop, atau pengujian force-stop pada HP sasaran.
- Tidak ada GitHub Actions M2 yang dijalankan, APK M2 yang dibuat, atau source M2 yang di-commit dalam sesi setelah audit. Beberapa draft kode yang pernah dibuat tidak masuk ke tree/commit/branch mana pun; jangan dipakai sebagai source implementasi.


## Audit awal M2 — selesai 1 Januari 2027

### HEAD dan source aplikasi
- Audit awal dilakukan pada `main` `e1d17b13e83deee8a54da009a41387259de11713` dan `project-notes` `d2a5aab1ce22668a01fd283b3c35e53056b2607a`. Verifikasi ulang saat handoff ini: `main` dan branch M2 sama-sama `256440f724df4758ddd3da17d5566ea7cc86427a`; `project-notes` sebelum penyelarasan `63d5c50579dc622e8bbba121c88cd94d2b8dc119`.
- Pohon `app/` pada HEAD terbaru hanya berisi fondasi Pengaturan: `app/lib/main.dart`, `queue_settings_screen.dart`, `settings_repository.dart`, dan dua tes Flutter. `main.dart` masih membuka `QueueSettingsScreen`; belum ada layar printer utama, renderer Canvas 2D, controller/timebase gerak, ticker animasi, pemutar video, audio manager, maupun aset runtime printer di `app/`.
- Core M1 sudah mempunyai `PrintJob`, profil template, status, dan `PrintJobSheetSegmenter`. Segmenter hanya memberi assignment pada daftar job yang disediakan pemanggil; ia bukan queue atau consumer.
- `PrintJobFactory` Gift mensyaratkan identitas pesan terverifikasi. Untuk M2, gunakan objek/fixed fixture sintetis yang dibuat langsung untuk demo lokal; jangan memanggil jalur LIVE produksi, menyimpan demo sebagai transaksi produksi, atau mengubah `commonMsgIdVerified=false`.
- `app/pubspec.yaml` saat ini hanya memuat Flutter SDK, `material_ui`, path dependency `pfp_printer`, dan `sqflite`; belum ada dependency video/audio. `MainActivity.kt` masih `FlutterActivity` kosong, belum ada bridge Media3/ExoPlayer. Android build M1 pernah berhasil dengan Java/Kotlin 17; itu bukan validasi player atau engine M2.

### Aset dan integritas paket
- Folder Library `/PFP Printer - Aset APK Baru` berisi latar resmi `PFP_Printer_Static_Background_With_Paper.png` RGB 1536×1536, empat komponen mekanisme v4, enam plate panduan T1–T6, JSON pemetaan V3, bundle V3, dan preview Large+/Dedication V2.
- Dimensi komponen v4: crossbar 1490×54; slider kiri 252×265; slider kanan 253×265; printhead 476×309. Keempatnya RGBA transparan; alpha bounds menyisakan tepi transparan 10 px. Anchor harus diukur pada koordinat sumber yang ditentukan mapping, bukan berdasarkan kotak gambar saja.
- PNG T1–T6 adalah plate panduan 1536×1536 di atas latar kertas, bukan kartu final. Artwork runtime kartu adalah lapisan WebP transparan terpisah.
- Paket Library root `PFP_Printer_Visual_Motion_Assets_v2.zip` memuat master artwork v1.2 dan kandidat runtime. SHA-256 diverifikasi: runtime candidate 32/32 cocok, master artwork 54/54 cocok. Master mempunyai 12 ornament WebP lossless RGBA, 12 layout JSON, serta 12 SVG master dengan geometri vektor dan ornament tertanam; avatar dan teks pribadi tidak dibakar ke artwork.
- Runtime M2 harus mengambil 12 WebP ornament dan 12 JSON layout dari `assets/artwork/PFP_Printer_Artwork_Master_v1.2.zip`, lalu menggabungkannya dengan latar resmi 1536×1536 dan empat PNG mekanisme v4 dari folder aset utama. Jangan menyalin latar 720×800, komponen gerak `PFP_Rebuilt_*_v0.x`, atau CSV motion tracking v0.1 dari kandidat runtime lama; sumber itu telah digantikan.
- Plate T1–T6 tidak menggantikan artwork master. Komposisi kartu harus menempatkan avatar dinamis, ornament WebP, bingkai/ring vektor, nama, dan footer dinamis sesuai template; komposisi/raster dipersiapkan sebelum scan, bukan dibangun ulang setiap frame.
- Semua Free/Small T1–T6 sudah disetujui pengguna. JSON pemetaan V3 boleh dipakai sebagai basis runtime sesuai persetujuan terbaru. Field metadata status draft pada JSON jangan diubah diam-diam.
- Geometri Free/Small: artboard 1200×1200, frame source rect [70,70,1130,1130], avatar center [600,490], radius380, display-name baseline1040. Setiap slot memakai quadrilateral target V3 masing-masing melalui pemetaan perspektif; jangan ubah posisi/ukuran/gap atau meratakan perspektif.
- `04_large_spotlight` wajib memakai override yang disetujui: artboard 1640×1500, footer390 px, Follow baseline1436 px, minimum Gratitude96 px. Arsip master lama masih menyimpan canvas1640×1390 dan baseline/footer lama; jangan meregangkan ornament untuk memaksa ukuran lama. Pertahankan artwork pada ukuran sumber dan terapkan ruang/koordinat override 1500 px sesuai SPEC dan V3 mapping. Profil Large+/Dedication lain tetap1640×1390.
- Metadata layout arsip menulis Noto; Noto bukan font yang disetujui. Gunakan Roboto Serif Variable (normal/italic) dan Roboto Variable dari sumber resmi beserta lisensi. Jangan mengandalkan font perangkat atau mengunduh saat runtime. Bobot akhir harus dinilai pada hasil cetak HP.

### Mekanisme dan gerakan
- Peta aktif hanya `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json` dari branch `project-notes`; mapping v1 dilarang.
- Anchor PNG sumber: bore slider kiri (221.5,132.5), bore slider kanan (31.5,132.5), kuping printhead kiri (37,87), kanan (438,87).
- Posisi standby kanvas1536: crossbar [206,215,1125,41]; slider kiri [107,176,113,119]; kanan [1318,178,110,115]; printhead [670,200,195,127]. Lampu mati saat standby.
- Crossbar harus melalui pusat bore slider dan kuping printhead. Hitung ulang kedua ujung dan panjang batang dari pusat bore pada setiap posisi vertikal; jangan memakai tepi badan slider sebagai anchor. Layer order dan rel statis mengikuti mapping v2.
- GIF mekanisme v2 65 frame/2,13 detik hanya studi hubungan mekanik, bukan timing runtime. Seluruh gerakan runtime untuk Free/Small, Gift Small, Large+, dan Dedication—termasuk lintasan, kecepatan, akselerasi, durasi, jeda, travel, serta batas gerak—dibuat dari nol dan dikalibrasi di aplikasi/APK. Jangan memakai hasil run eksperimen lama atau akun GitHub yang sudah tidak tersedia sebagai acuan gerakan.
- Kertas dan curl tetap bagian latar statis. Jangan menambahkan gerak feed/kertas. Footprint tinta berasal dari area nozzle/inner printhead, bukan dari luar housing. Free/Small memakai sweep yang sudah diterima; Large+ memiliki sweep tambahan untuk teks di bawah frame; Dedication memiliki urutan teks tersendiri tetapi memakai timebase dan renderer yang sama.

### Video, suara, dan pilihan teknis
- Tidak ada video pendamping atau efek suara printer final. Rekaman LIVE root Library hanya referensi visual mekanisme; audio bawaannya bukan aset efek.
- Persyaratan satu player/decoder tetap berlaku. Audit API menunjukkan `VideoPlayerController.dataSource` pada Flutter `video_player` bersifat final/tanpa setter; pergantian sumber melalui controller tersebut berarti membuat controller/platform player baru. Rekomendasi teknis M2 adalah satu instance native AndroidX Media3 ExoPlayer dengan satu tampilan/platform view dan pergantian item melalui `Player.setMediaItem()`, lalu prepare/play pada instance yang sama. Ini temuan/rekomendasi teknis, bukan bukti performa; verifikasi satu instance, sumber switch, mute, loop, dan lifecycle pada APK/HP sebelum diterima.
- Referensi API: https://pub.dev/documentation/video_player/latest/video_player/VideoPlayerController-class.html ; https://developer.android.com/reference/androidx/media3/common/Player#setMediaItem(androidx.media3.common.MediaItem) ; https://developer.android.com/reference/androidx/media3/exoplayer/ExoPlayer.
- Video dimute secara default. M2 memakai klip uji sementara debug-only yang tidak masuk APK rilis; tidak membuat importer/pengelolaan video M4.
- Audio printer tetap satu audio manager dan harus memakai event fase dari timebase animasi yang sama. SoundPool hanya kandidat efek pendek; efek panjang/kontinu memerlukan jalur yang sesuai di manager yang sama. Pilih sumber efek natural dan lisensi setelah timeline gerak terukur; jangan menggunakan audio insidental rekaman LIVE.
- M2 memakai satu PrintJob contoh sintetis tanpa queue. Pemeriksaan visual T1–T6 tetap mencakup beberapa template/slot nyata melalui fixture rendering yang tidak disimpan sebagai job LIVE atau transaksi produksi.

### Tes, workflow, dan status tindakan
- Tes M1 pada SHA sumber yang tidak berubah tetap dianggap lulus: 96 root, 8 PirateTok, 4 Flutter, formatter/analyzer; jangan diulang tanpa perubahan source terkait.
- Workflow `.github/workflows/dart-core-validation.yml` saat ini hanya trigger `push` ke branch `main` (path filter termasuk `app/**`). Saat ada perubahan `app/**`, job yang sama tetap menjalankan formatter/analyzer/tes root dan PirateTok serta Flutter tests/build; belum ada conditional skip untuk root/vendor. Langkah sinkronisasi setelah sukses mendorong `HEAD:main` secara hard-coded. Karena itu branch `m2/engine-player-foundation-20270101` belum memicu workflow. Sebelum validasi M2, pilih dengan sengaja: implementasi satu batch pada `main`, atau sesuaikan workflow sekali dalam batch agar branch M2 ikut tervalidasi dan hasil sinkronisasi tetap kembali ke branch yang sama. Jangan commit setengah jadi untuk mengetes trigger.
- Letakkan implementasi M2 di `app/` (Flutter renderer, Android Kotlin bridge, assets dan tests) agar sinkronisasi workflow `git add -- app` mencakup source baru. Bila ada perubahan root, update daftar staging workflow.
- Audit ini tidak mengubah source aplikasi, tidak membuat APK, dan tidak menjalankan GitHub Actions.

## Implementasi yang sekarang ada di main

### Konektor LIVE dan gift

- Satu TikTokLiveConnector memakai PirateTok lokal piratetok_live 0.2.1 melalui adapter internal.
- Satu LiveSessionManager memiliki satu konektor, satu SqliteGiftEventStore, dan satu GiftEventCoordinator.
- Event gift dinormalkan menjadi NormalizedGiftEvent; Join/Follow/Share/Comment/Like dinormalkan menjadi NormalizedLiveActivityEvent.
- Enam ID transport gift tetap terpisah: commonMsgId, commonLogId, giftLogId, orderId, responseMessageMsgId, dan pushFrameLogId.
- Disconnect/reconnect transport dibedakan dari sinyal liveEnded; state room tidak dibersihkan saat disconnect biasa.
- Katalog viewer Coins Indonesia sudah terintegrasi pada factory default dengan parser fail-safe, timeout, batas respons, dan cache 24 jam. Harga hanya diterima bila giftId, harga katalog positif, dan nilai sumber per-unit cocok. panelPriceVerified=false; ini bukan bukti tangkapan harga langsung panel akun pengguna. Region selain Indonesia tetap fail-closed.
- Pengaman wajib: commonMsgIdVerified=false. Gift LIVE masih ditahan sebelum transaksi: tidak membuat PrintJob Gift produksi, tidak menulis processed-message/combo/job dari event LIVE, dan tidak boleh auto-print.
- Jangan gunakan groupId, orderId, timestamp, pengirim, username, atau harga sebagai fallback ID pesan.
- Pengguna telah memilih menunda observasi LIVE mandiri tambahan untuk mencari replay/retransmisi/reuse/reconnect sampai APK siap pada tahap integrasi/perangkat. Jangan mengulang observer #1/#2/#4, audit decoder, atau probe katalog Coins tanpa kebutuhan/bukti baru.

### PrintJob, Free/Like, SQLite, dan kapasitas antrean

- Model PrintJob sekarang dapat mewakili gift dan freeActivity pada satu tipe data dan tabel print_jobs; field yang khusus Gift atau Free tetap nullable/terpisah dan dibaca sesuai kind.
- SQLite schema saat ini version 4. Migrasi v3→v4 mengembangkan pengaturan Free menjadi lima sakelar kategori independen dan menambahkan penyimpanan batas antrean, sambil mempertahankan nilai master Free lama sesuai migrasi yang diuji.
- Join, Follow, Share, dan Comment: maksimal satu klaim per penonton, per kategori, per room/sesi LIVE. Viewer ID mentah tidak diteruskan keluar adapter; yang disimpan adalah SHA-256 pseudonim berbasis room + viewer ID. Ini pseudonimisasi, bukan anonimisasi kriptografis.
- Like: berdasarkan total Like sesi. Setiap kelipatan 100 menghasilkan satu milestone; jika total melonjak, semua milestone yang terlewati diproses sekali; total berulang/turun tidak memicu ulang.
- Lima pengaturan Free di UI adalah Join, Follow, Share, Comment, Like. Masing-masing independen dan default OFF.
- Perilaku kode saat kategori OFF: klaim viewer tetap dicatat atau progress maksimum Like tetap diperbarui, tetapi PrintJob tidak dibuat. Mengaktifkan kembali kategori tidak mencetak ulang event/milestone yang terjadi saat OFF.
- Klaim/progress Free dan penyimpanan Free PrintJob dilakukan dalam transaksi SQLite yang sama. Jadi hasil Free tidak lagi hanya dikirim melalui stream memory: Free job yang diterima disimpan persisten.
- Jika kapasitas penuh, Free job yang tidak dapat dimasukkan ditolak tanpa membuat job; klaim/progress yang telah diperbarui tetap dikonsumsi. Untuk Gift combo, semua delta ditolak sekaligus, bukan disisipkan sebagian. Ini adalah perilaku kode yang diuji, bukan scheduler/consumer aktif.
- PrintQueueSettings tersimpan dan dapat diubah lewat Pengaturan. Default:
  - Maksimum seluruh job menunggu: 1.000.
  - Maksimum job Free menunggu: 800.
  - Ruang cadangan minimum Gift berbayar: 200.
  - Validasi: Free + cadangan Gift tidak boleh melebihi maksimum total; job aktif tidak dihitung dalam batas menunggu.
- Aturan prioritas produk tetap: gift berbayar berdasarkan harga satu gift individual tertinggi; FIFO untuk harga sama; Free setelah semua gift berbayar yang masih menunggu; job aktif diselesaikan dan tidak dipotong.
- Batas penting: tabel print_jobs dan persistensi job bukan scheduler produksi. Belum ada dispatcher, consumer, pemilihan job runtime, status aktif/selesai yang dijalankan mesin, atau kontrol printer. Jangan mengklaim antrean produksi/auto-print sudah beroperasi.
- commonMsgIdVerified=false tetap menghalangi pembuatan PrintJob Gift dari LIVE; keberadaan model Gift dalam tabel tidak membuka gerbang produksi.

### Segmentasi lembar Free/Small dan Large+

- PrintJobSheetSegmenter bekerja pada satu daftar PrintJob menunggu yang telah diurutkan oleh pemanggil. Ia tidak membuat queue kedua dan tidak memulai pencetakan.
- Free dan Gift Small memakai lembar gabungan T1–T6; Large/Very Large/Super memakai lembar tersendiri dan menutup lembar Free/Small parsial.
- Saat lembar baru dibuka, hitung job Free/Small berurutan yang tersedia (termasuk job yang sedang ditempatkan): 1–4 memilih kapasitas 4; 5 memilih kapasitas 5; 6 atau lebih memilih kapasitas 6.
- Untuk kapasitas terpilih, satu dari pasangan template yang disetujui dipilih acak sederhana 50:50 sekali saat lembar dibuka dan tetap untuk seluruh isi lembar tersebut. T1/T2 untuk 4; T3/T4 untuk 5; T5/T6 untuk 6.
- Lembar parsial tetap terbuka; lembar penuh ditutup/digulung; Large+ mengakhiri lembar gabungan parsial dan berdiri sendiri; sinyal LIVE berakhir menutup lembar parsial.
- Geometri T1–T6 tidak berubah. Assignment segmenter masih logika/handoff; belum disimpan sebagai dispatch runtime dan belum menggerakkan printer/kertas secara fisik.

### Fondasi Flutter dan Android

- Aplikasi Flutter berada di folder app/; scaffold Android telah dibuat dan disimpan di app/android/.
- Aplikasi memakai Flutter stable 3.50.4 pada workflow; analyzer dan tes berjalan.
- UI awal memakai QueueSettingsScreen dengan lima switch Free independen dan tiga pengaturan kapasitas antrean.
- UI dipisahkan dari SQLite lewat kontrak AppSettingsRepository; aplikasi Android menggunakan SqliteAppSettingsRepository yang membungkus store SQLite asli.
- Tes widget menggunakan repository in-memory agar tidak menjalankan plugin database native dalam fake-async widget test. Tes adapter SQLite dilakukan secara async terpisah memakai sqflite_common_ffi dan menguji persistensi setelah database ditutup/dibuka ulang.
- UI yang tersedia saat ini hanya fondasi Pengaturan, bukan layar utama printer/LIVE atau UI pencetakan final.
- Build Android debug telah sukses, tetapi tes SQLite FFI terjadi pada runner Linux. Belum ada pengujian plugin SQLite pada perangkat Android, instalasi APK, koneksi LIVE dari APK, atau perilaku aplikasi setelah force-stop.

## Aset visual dan keputusan yang tidak boleh dibuka ulang tanpa instruksi

- Latar statis resmi PFP_Printer_Static_Background_With_Paper.png, 1536×1536; kertas dan curl menyatu dengan latar dan tetap statis.
- Empat komponen mekanik dinamis v4: crossbar, slider kiri, slider kanan, printhead. Peta aktif: MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json; peta v1 sudah superseded.
- Posisi standby: printhead di tengah atas crossbar; lampu bawah printhead mati saat standby dan hanya menyala pada sapuan cetak mendatar.
- Sumber aset resmi pekerjaan ini adalah Library folder `/PFP Printer - Aset APK Baru`; di sana sudah tersedia latar statis resmi, empat PNG mekanisme v4, paket dinamis, Free/Small T1–T6 V3 beserta JSON/bundle, serta layout Large+ V2 dan Dedication V2. Tidak perlu mencari aset di tempat lain.
- Seluruh template Free/Small T1–T6 revisi V3 telah disetujui pengguna pada 1 Januari 2027. Pemetaan JSON V3 boleh menjadi dasar implementasi M2; posisi, ukuran, gap, dan geometri yang disetujui wajib dipertahankan. Verifikasi APK hanya memeriksa hasil implementasi, bukan membuka ulang persetujuan desain.
- Large+/Dedication V2 telah disetujui sebagaimana keputusan sebelumnya. Jangan ubah geometri, ukuran, gap, bingkai, atau urutan layer tanpa instruksi.
- Template Free tetap 01_free_classic; pasangan gift berbayar tetap tercantum di SPEC §13.3 dan dipilih 50:50 per kartu individual saat job dibuat.
- Audit GiftTierOverrides lama sudah dilakukan sampai batas bukti. Simbol ditemukan, tetapi nilai/daftar override dan pemetaan konfigurasi lama tidak dapat dipulihkan. Jangan mengarang override.
- Area visual printer adalah 50% tinggi area konten APK; lebarnya hampir penuh. Bukan 50% lebar panel.

## Media — keputusan final M1 dan tanggung jawab M2/M4

**Hasil inventaris aktual:**
- Tidak ada video pendamping atau file audio/efek suara printer yang disediakan pengguna.
- Screen recording TikTok LIVE di Library adalah referensi visual mekanisme portrait 720×1600 dengan overlay/chat; track AAC-nya audio insidental, bukan efek printer.
- Folder /PFP Printer - Aset APK Baru berisi artwork statis, empat PNG komponen mekanik, layout, JSON, GIF dan ZIP; tidak ada media pendamping.

**Keputusan pengguna yang disetujui pada 1 Januari 2027:**
**Standar impor video — DISETUJUI pengguna pada 1 Januari 2027:**
- Container MP4, video H.264/AVC Baseline, rasio 16:9, 1280×720, 30 fps, target bitrate sekitar 2 Mbps.
- Audio AAC-LC boleh ada atau tidak; audio bawaan video dibisukan.
- File non-16:9 ditampilkan dengan contain/letterbox agar seluruh gambar tetap terlihat; jangan meregangkan atau memotong otomatis.
- File yang codec-nya tidak didukung ditolak dengan pesan jelas. Tidak ada transcode/konversi otomatis.
- 1080p dan codec/profil lain hanya dapat diterima setelah uji kompatibilitas dan performa pada HP sasaran di M2/M5.
- Ini profil target yang disetujui, bukan jaminan universal semua file MP4/codec-level bisa diputar. Android reference: https://developer.android.com/media/platform/supported-formats.
- Video pengguna dimasukkan dan dikelola sendiri melalui Pengaturan M4, disalin ke penyimpanan lokal aplikasi. Video pengguna/fixture tidak dibundel permanen sebagai konten produk.
- Ada satu slot default dan empat slot gift: Small, Large, Very Large, Super.
- Default berulang saat idle atau Free job aktif. Video tier berganti ketika Gift PrintJob benar-benar mulai aktif/dicetak, bukan saat diterima atau menunggu. Gift berikutnya dapat langsung mengganti tier tanpa flash default. Default kembali saat tidak ada Gift PrintJob aktif.
- Audio bawaan video dibisukan secara default.

**Pembagian implementasi:**
- M2 membangun satu player 16:9 dan kontrak katalog, diuji dengan klip fixture sementara yang dikecualikan dari APK rilis. Tidak membutuhkan video final pengguna atau UI impor.
- M2 membangun gerakan dan satu timeline; sumber suara natural dipilih setelah durasi/fase nyata diketahui, lalu diintegrasikan melalui satu audio manager. SoundPool hanya untuk efek pendek yang sesuai.
- M3 membangun satu queue/consumer dan menyediakan lifecycle job stabil (queued, started/active, completed, failed); status cancelled hanya bila kebijakan pembatalan disetujui.
- M4 membuat UI impor/pengelolaan file dan katalog lokal pada kontrak M2, lalu menghubungkan lifecycle M3 ke player M2. Tidak membuat player kedua.
- M5 menguji file pengguna, suara, gerakan dan performa bersama pada HP sasaran.

**Status:** keputusan media M1 selesai. Tidak ada file final yang perlu disediakan sebelum M2; ketiadaan media final merupakan penundaan yang disetujui, bukan blocker.

## Status gerbang identitas dan produksi

- commonMsgIdVerified=false tetap wajib. Replay/retransmisi ID pesan, perilaku tiap update combo, reuse groupId setelah final, dan reconnect nyata belum terbukti.
- Keputusan pengguna: tunda observasi LIVE mandiri tambahan sampai tersedia APK untuk uji integrasi/perangkat. Ini bukan izin membuka gate lebih awal.
- Tidak ada Gift PrintJob produksi dari event LIVE, tidak ada auto-print, dan tidak ada consumer/dispatcher produksi.
- Pengujian/observasi sebelumnya tidak boleh diulang tanpa alasan baru. Bukti lama dan batasnya tercatat di DECISION_LOG.md.

## Langkah berikutnya

**Langsung mulai implementasi M2 dalam satu batch koheren. Audit awal sudah selesai; jangan mengulang audit M1 atau meminta ulang keputusan yang telah disetujui.**

1. Verifikasi ulang HEAD `main`, `m2/engine-player-foundation-20270101`, dan `project-notes`. Gunakan branch M2 yang sudah ada sebagai ruang kerja kecuali ada alasan teknis jelas untuk bekerja di `main`. Jangan menganggap branch M2 berisi kode: saat handoff ia masih identik dengan `main`.
2. Siapkan aset runtime dari Library `/PFP Printer - Aset APK Baru` ke `app/`: latar statis resmi, empat PNG mekanisme v4, 12 ornament WebP + 12 layout JSON dari master artwork v1.2, font Roboto yang disetujui beserta lisensinya, dan data pemetaan yang dibutuhkan. Jangan mengambil latar/komponen gerak lama dari kandidat ZIP runtime yang sudah digantikan. Jangan mengubah metadata status draft JSON V3.
3. Bangun satu jalur mesin: komposisi/raster kartu sebelum animasi, satu Canvas renderer, satu controller/timebase, satu ticker, gerak mekanisme sesuai `MECHANISM_MAPPING.md` + `MECHANISM_MAPPING_v2.json`, reveal dan fase kartu seluruh tier. Pertahankan geometri layout yang telah disetujui; gunakan SCAN Free/Small yang telah diterima tanpa rekonstruksi/retune tanpa bukti baru. Latar, kertas, curl, dan rel tetap statis.
4. Integrasikan satu player video dan katalog slot default/Small/Large/Very Large/Super. Audit awal merekomendasikan satu native AndroidX Media3 ExoPlayer melalui satu bridge/view, dengan perpindahan media pada instance yang sama; buktikan lifecycle, loop, mute, switch slot, dan satu decoder. Buat fixture MP4 debug/test-only karena fixture belum tersedia; pastikan tidak masuk APK rilis dan jangan membuat UI importer M4.
5. Setelah timeline gerak nyata tersedia, pilih sumber efek printer yang natural dan berlisensi, lalu integrasikan melalui satu audio manager yang mengikuti fase dari timebase yang sama. SoundPool hanya kandidat untuk efek pendek; jangan paksakan untuk suara panjang/kontinu.
6. Jalankan satu PrintJob contoh sintetis tanpa LIVE/queue. Uji beberapa variasi Free/Small (target 4–6 pola T1–T6), Large+, Very Large, Super, dan Dedication; buat APK debug pada satu titik penilaian visual yang utuh.
7. Sebelum satu workflow gabungan, audit seluruh source/import/path/dependency/manifest/Gradle/assets/licence/tests dan workflow. Root/PirateTok M1 tidak perlu diulang bila source-nya tidak berubah. Selesaikan formatter/analyzer/tes relevan lebih dulu; pastikan hasil APK benar-benar diunggah sebagai artifact yang dapat diunduh. Workflow saat ini perlu penyesuaian yang telah dicatat di atas bila branch M2 akan digunakan.
8. Jangan membuat queue/consumer produksi (M3), UI importer/katalog persisten (M4), player/renderer/controller/ticker/audio manager kedua, PrintJob Gift LIVE produksi, atau auto-print. `commonMsgIdVerified=false` tetap wajib.

**Status media yang perlu diingat:** belum ada video pendamping atau file efek suara printer final. Ini bukan blocker; video uji sementara dibuat sebagai fixture non-rilis saat batch M2. Jangan memakai audio dari rekaman LIVE sebagai efek printer.


## Roadmap dan kontrak antar-milestone

| Milestone | Tanggung jawab | Keluaran yang menjadi input tahap berikutnya |
|---|---|---|
| M1 | Kunci core, aturan bisnis, kontrak media, keselamatan | PrintJob dan aturan; kontrak video/audio; pemisahan player M2 vs impor M4 |
| M2 | Mesin satu-job, gerakan/timeline, satu player, satu audio manager | Engine yang menerima PrintJob contoh; fase animasi; test catalog video; audio terintegrasi; APK uji |
| M3 | Satu queue dan satu consumer, prioritas dan deduplikasi | Job lifecycle status stabil: queued/started-active/completed/failed |
| M4 | Integrasi LIVE + M2/M3, UI impor dan pengelolaan video lokal | Video default/tier dari file pengguna; pemetaan berbasis job aktif; integrasi aman |
| M5 | Uji terpadu pada HP dan perbaikan | Bukti kualitas, sinkronisasi, performa dan status gate Gift |
| M6 | Pengemasan release | APK final terverifikasi |

**Jalur uji agar tidak saling memblokir:** M2 memakai PrintJob contoh dan test catalog, tanpa queue M3 atau UI impor M4. M3 memakai event contoh, menguji queue lalu mesin M2, tanpa koneksi LIVE nyata. M4 menghubungkan lifecycle M3 ke player M2 dan membuat katalog file lokal, tanpa membuat engine baru. M5 menguji keseluruhan aplikasi pada perangkat sasaran.

M2 tidak memerlukan video final pengguna: player dibuktikan dengan fixture sementara yang dikecualikan dari APK rilis. M4 tidak membangun player; hanya importer, penyimpanan katalog lokal, dan UI pengelolaan. Suara printer dibuat bersama gerakan M2 setelah timeline nyata tersedia; SoundPool kandidat untuk efek pendek saja.

## Aturan GitHub Actions untuk pekerjaan berikutnya

- Efisiensi Actions adalah syarat mutlak; tidak ada run per perubahan kecil.
- Sebelum satu run, inventarisasikan tes yang sudah lulus, yang berubah, dan yang memang perlu diulang.
- Selesaikan audit source, import/path, dependency, konfigurasi, formatter, analyzer, tes relevan, serta workflow preflight sebelum menjalankan satu workflow gabungan pada satu SHA.
- Perubahan dokumentasi di project-notes dan README saja tidak boleh memicu workflow aplikasi.
- Build APK hanya bila dibutuhkan untuk uji perangkat atau deliverable tahapnya; run #41 hanya memverifikasi kompilasi debug, tidak menyediakan APK unduhan.


## Koreksi hasil sesi sebelum handoff

- Tidak ada file MP4 fixture yang berhasil dibuat pada sesi sebelumnya. Klaim bahwa fixture sudah disiapkan telah dikoreksi; file tersebut belum ada di repository dan belum diuji.
- Tidak ada source M2 yang berhasil di-commit. Branch M2 hanya dibuat dan masih menunjuk ke commit dasar yang sama dengan `main`.
- Tidak ada GitHub Actions M2 atau APK M2. Validasi terakhir yang benar-benar berhasil tetap Actions #41 untuk fondasi M1.
- Draft kode yang hanya dibuat sebagai Git blob tanpa tree/commit/ref bukan source proyek dan tidak boleh dipulihkan tanpa audit serta penulisan ulang yang bersih.
