# CURRENT_STATE — PFP Printer Android

> Snapshot kesinambungan diperbarui 1 Januari 2027 setelah jalur tunggal timeline/Ticker ke Canvas M2 tersambung dan Run #47 lulus. Selalu periksa ulang HEAD GitHub sebelum bekerja.

## Status utama

**Milestone aktif: M2 — jalur satu controller/timebase/Ticker ke satu Canvas stage sudah tersambung dan lolos tes Flutter; komposisi kartu, reveal, rancangan gerak, integrasi media dan alur PrintJob visual masih berlanjut. M1 SELESAI pada 1 Januari 2027.**

Fondasi Flutter/Android dan integrasi core M1 telah melewati validasi gabungan. Implementasi awal M2 sudah dikomit pada branch `m2/engine-player-foundation-20270101`: bundle aset, panggung printer Canvas, kerangka timeline/Ticker, PrintJob sintetis, bridge native satu Media3 ExoPlayer, dan pengelola audio. Commit terbaru menyambungkan timeline/controller yang sudah ada ke satu Canvas stage melalui `PrinterEngineCanvas`; ini belum menjadi alur cetak visual end-to-end karena resolver gerak dan komposisi kartu belum dibuat. Jangan mengulang M1 atau fondasi M2 yang sudah ada; lanjutkan dari HEAD branch M2.

Branch M2 saat ini memuat `PrinterStage` dengan CustomPainter untuk latar dan posisi standby, `PrintTimeline` serta satu `Ticker`, loader arsip 32 aset, `SyntheticPrintJob`, controller video Flutter, pengelola audio Flutter, dan bridge Android Media3/SoundPool. Fixture MP4 H.264 sudah ada di `app/android/app/src/debug/assets/pfp_m2_fixture.mp4` dan hanya untuk build debug. Belum ada gerakan runtime yang dikalibrasi, renderer kartu yang mengomposisikan artwork dan reveal, layar printer yang memakai engine, atau alur satu PrintJob dari awal sampai selesai. Tidak ada aset video/audio produk final; ini bukan blocker. Semua gerakan runtime harus dirancang dari nol.

**Audit aset renderer (1 Januari 2027):** bundle runtime M2 berisi 32 entri: 12 lapisan ornament WebP, 12 layout JSON, mapping V3, latar resmi, empat komponen mekanisme v4, README, dan checksum. Di luar bundle 32 entri tersebut, font Roboto Variable dan Roboto Serif Variable (normal + italic) kini disimpan pada `app/assets/fonts/`, lisensi OFL keduanya disertakan, dan seluruh keluarga didaftarkan pada `app/pubspec.yaml`. Sumber Google Fonts dipatok pada revision `d50d12f162efc7bde4ce60f64b03949c56c9f317` dan hash file diverifikasi oleh workflow. Metadata Noto pada JSON adalah label lama; jangan gunakan Noto atau font perangkat sebagai fallback. Bobot dan penggunaan axis final belum dikunci.

## Repository dan checkpoint terverifikasi

- Repository resmi: `yogaadiari-sys/Printer-Live`; branch utama aplikasi: `main`; branch implementasi M2 yang sedang berjalan: `m2/engine-player-foundation-20270101`; branch dokumentasi: `project-notes`.
- HEAD `main`: `08448cdfbe3bdcc7636264b155c75ff66bf8fbf5`.
- HEAD branch M2: `4e194975da19f0121ee57caecc2101a1d86c20e6`; branch berada 18 commit di depan dan 0 commit di belakang `main`. M2 belum digabung ke `main`.
- Workflow saat ini sudah memakai sakelar `BUILD_APK: 'false'` di kedua branch. Commit awal workflow-switch: `8340a80ea2d97c31bcc5342314c7f9aed529d583` (main) dan `7807c6854c9d2569f7149b5f052efcdb5f3c0149` (M2); README diselaraskan kemudian dan branch M2 disinkronkan melalui merge. HEAD terbaru ada pada poin di atas.
- Riwayat source/scaffold M1 tetap menjadi bagian dasar; jangan mengulang perubahan M1 yang sudah lulus.
- HEAD `project-notes` harus selalu diperiksa ulang ketika chat baru dimulai.
- GitHub Actions #42–#44 tetap tercatat sebagai riwayat perbaikan sebelumnya. Run #45 (ID `53155384221`) berhasil pada commit pemicu `d03bfbe27fc18663c46afd41d10014dc35c89f8a`; workflow menyinkronkan font dan input hasil validasi sehingga HEAD M2 menjadi `315886c19f3e84992fef0fed2dd094830cda7a04`.
- Run #45: formatter, Flutter analyzer, tes Flutter, dan build APK debug seluruhnya sukses. Tes root/PirateTok dilewati karena source terkait tidak berubah.
- Run #45 tidak mengunggah artifact APK. Tidak ada APK yang tersedia untuk diunduh. Tidak ada uji visual/performa di HP.
- Tidak ada hasil uji perangkat Android, pengukuran RAM/CPU/frame drop, atau uji lifecycle player pada HP sasaran.
- Run #45 sudah selesai; tidak ada workflow aktif/queued pada pemeriksaan terakhir.
- **Koreksi workflow sudah diterapkan:** kedua branch tetap memakai pemicu `push`. Sakelar `BUILD_APK: 'false'` membuat push normal menjalankan format/analyzer/tes yang relevan dan melewati build/upload APK. Saat APK diperlukan, ubah sakelar ke `'true'` pada branch target dan push; workflow yang sama akan membangun serta mengunggah APK sebagai artifact `pfp-printer-debug-<run_number>` selama 7 hari. Kembalikan sakelar ke `'false'` setelah run agar push berikutnya tidak ikut build. Tidak ada `workflow_dispatch` untuk build APK.
- Action upload dipatok pada SHA `cf430e030ddbb5b0abf93d22962f4752f3646cd9` (v7.0.2). Perubahan workflow/README memakai `[skip ci]`; tidak ada Actions run atau APK build baru yang terpicu. Konfigurasi diperiksa statis; belum ada validasi runtime setelah koreksi.


## Checkpoint terbaru setelah Actions #45 — 1 Januari 2027

- Font teknis selesai tersedia di branch M2: empat TTF variable (Roboto + Roboto Serif, normal + italic), dua lisensi OFL, catatan sumber/pinned revision, deklarasi keluarga font di `app/pubspec.yaml`, dan tes aset.
- Font families sudah terdaftar, tetapi bobot akhir, nilai axis variable, dan pemetaan gaya setiap elemen kartu belum disetujui/ditetapkan. Jangan menganggap pendaftaran asset sebagai penerimaan tipografi final.
- Actions #45 sukses; build APK yang ikut berjalan tidak menghasilkan artifact unduhan dan tidak menguji perilaku pada perangkat.
- Source M2 masih berupa fondasi: `PrinterStage` statis, kerangka timeline/Ticker, asset archive, PrintJob sintetis, dan bridge video/audio. Belum ada komposisi kartu lengkap, renderer/reveal terpadu, runtime motion profile, atau alur cetak end-to-end.
- Langkah kerja berikutnya: lanjutkan pekerjaan M2 yang sudah ada. Push normal tetap digunakan untuk validasi; pastikan `BUILD_APK` bernilai `'false'`. Jangan melakukan build APK sampai evaluasi perangkat/deliverable memang dibutuhkan. Integrasikan renderer Canvas 2D dan komposisi statis memakai aset/layout disetujui, satu controller/timebase/ticker/renderer. Sebelum menentukan lintasan, urutan, kecepatan, akselerasi, jeda, durasi, atau batas gerak, konsultasikan rancangan gerakan dengan pengguna sesuai SPEC.
- Jangan membuat gerakan atau angka timing sendiri, jangan mengulang audit/pekerjaan M1 dan font yang sudah selesai, dan jangan membangun APK sampai evaluasi perangkat benar-benar menjadi gerbang berikutnya.
## Audit awal M2 — selesai 1 Januari 2027

### Baseline audit M2 sebelum implementasi source
- Audit baseline dilakukan pada `main` `e1d17b13e83deee8a54da009a41387259de11713` dan branch dokumentasi yang berlaku pada saat itu. Temuan di bawah adalah kondisi sebelum implementasi branch M2, bukan snapshot source terbaru.
- Pada baseline tersebut, `app/` baru memiliki fondasi Pengaturan. `main.dart` masih membuka `QueueSettingsScreen`; M2 saat itu belum punya layar printer, renderer, ticker, player, bridge Media3, audio manager, atau aset runtime.
- Core M1 sekarang memiliki `PrintJob`, profil template, status, dan `PrintJobSheetSegmenter`. Segmenter hanya memberi assignment pada daftar job yang disediakan pemanggil; ia bukan queue atau consumer.
- `PrintJobFactory` Gift mensyaratkan identitas pesan terverifikasi. M2 memakai objek/fixed fixture sintetis untuk demo lokal; jangan memanggil jalur LIVE produksi, menyimpan demo sebagai transaksi produksi, atau mengubah `commonMsgIdVerified=false`.
- Branch M2 sekarang menambahkan dependency `archive`, AndroidX Media3 ExoPlayer/UI, bridge native, fixture debug, loader aset, timeline/ticker, stage statis, video controller, dan audio manager. `main` masih berada pada baseline M1; perubahan ini hanya ada di branch M2.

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
- Kertas dan curl tetap bagian latar statis. Jangan menambahkan gerak feed/kertas. Footprint tinta berasal dari area nozzle/inner printhead, bukan dari luar housing. Lintasan Free/Small, Gift Small, Large+, dan Dedication dibuat dari nol; Large+ memiliki sapuan tambahan untuk teks di bawah frame; Dedication memiliki urutan teks tersendiri tetapi tetap memakai timebase dan renderer yang sama.

### Video, suara, dan pilihan teknis
- Tidak ada video pendamping atau efek suara printer final. Rekaman LIVE root Library hanya referensi visual mekanisme; audio bawaannya bukan aset efek.
- Persyaratan satu player/decoder tetap berlaku. Audit API menunjukkan `VideoPlayerController.dataSource` pada Flutter `video_player` bersifat final/tanpa setter; pergantian sumber melalui controller tersebut berarti membuat controller/platform player baru. Rekomendasi teknis M2 adalah satu instance native AndroidX Media3 ExoPlayer dengan satu tampilan/platform view dan pergantian item melalui `Player.setMediaItem()`, lalu prepare/play pada instance yang sama. Ini temuan/rekomendasi teknis, bukan bukti performa; verifikasi satu instance, sumber switch, mute, loop, dan lifecycle pada APK/HP sebelum diterima.
- Referensi API: https://pub.dev/documentation/video_player/latest/video_player/VideoPlayerController-class.html ; https://developer.android.com/reference/androidx/media3/common/Player#setMediaItem(androidx.media3.common.MediaItem) ; https://developer.android.com/reference/androidx/media3/exoplayer/ExoPlayer.
- Video dimute secara default. M2 memakai klip uji sementara debug-only yang tidak masuk APK rilis; tidak membuat importer/pengelolaan video M4.
- Audio printer tetap satu audio manager dan harus memakai event fase dari timebase animasi yang sama. SoundPool hanya kandidat efek pendek; efek panjang/kontinu memerlukan jalur yang sesuai di manager yang sama. Pilih sumber efek natural dan lisensi setelah timeline gerak terukur; jangan menggunakan audio insidental rekaman LIVE.
- M2 memakai satu PrintJob contoh sintetis tanpa queue. Pemeriksaan visual T1–T6 tetap mencakup beberapa template/slot nyata melalui fixture rendering yang tidak disimpan sebagai job LIVE atau transaksi produksi.

### Tes, workflow, dan status tindakan
- Tes M1 pada SHA sumber yang tidak berubah tetap dianggap lulus: 96 root, 8 PirateTok, 4 Flutter, formatter/analyzer; jangan diulang tanpa perubahan source terkait.
- Workflow `.github/workflows/dart-core-validation.yml` memicu push di `main` dan branch M2. Pada kedua branch, `BUILD_APK: 'false'` adalah nilai normal; push menjalankan formatter/analyzer/tes yang relevan tanpa build. Ubah menjadi `'true'` di branch target hanya saat APK diperlukan; push yang sama membangun dan mengunggah artifact `pfp-printer-debug-<run_number>` (retensi 7 hari). Kembalikan ke `'false'` setelahnya. Tidak ada `workflow_dispatch` untuk APK.
- `main` menjalankan tes root/vendor dan Flutter; M2 menjalankan Flutter analyzer/tes serta pemeriksaan fixture H.264 debug-only. Sinkronisasi hasil mengikuti branch pemicu.
- Validasi M2 terakhir tetap Actions #45: formatter, analyzer, tes Flutter, dan build debug sukses; tidak ada artifact di run tersebut dan tidak ada uji HP. Workflow push-time switch belum diuji lewat run baru.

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

**M2 masih aktif. Lanjutkan dari source pada branch M2; jangan mengulang audit awal, menyalin ulang aset, atau membuat ulang komponen yang sudah ada. Urutan berikut mengikuti enam butir roadmap M2 pada SPEC.**

1. **Tuntaskan fondasi mesin terpadu:** satukan satu engine Canvas 2D, satu controller/timebase, satu ticker, dan satu renderer untuk seluruh profil kartu. `PrinterStage` sekarang baru menggambar latar/komponen standby; `PrintTimeline` dan `SingleTickerPrintController` belum mengendalikan gerak dan hasil render yang sama.
2. **Bangun seluruh gerakan dari nol:** gerak standby, crossbar-slider, printhead, lampu, scan, jeda, return, reveal Free/Small, Gift Small, Large+, dan Dedication. Tentukan lintasan, kecepatan, akselerasi, durasi, batas travel dan scan dari pengukuran serta penilaian APK baru. Pertahankan anchor bore/ear dan geometri layout yang sudah disetujui; latar, kertas, curl, dan rel tetap statis. Jangan menggunakan hasil run eksperimen lama sebagai acuan.
3. **Tetapkan fase dan event timeline dari gerakan yang benar-benar berjalan.** Timeline itu menjadi satu-satunya sumber sinkronisasi untuk efek audio; data durasi dalam unit test yang ada bukan timing produksi.
4. **Selesaikan pengujian satu player video 16:9 dan katalog slot** default/Small/Large/Very Large/Super menggunakan fixture debug-only yang sudah ada. Buktikan satu ExoPlayer/decoder, pergantian sumber pada instance yang sama, loop, mute, surface, dan lifecycle. Jangan membuat player atau UI importer kedua; importer tetap M4.
5. **Pilih dan integrasikan efek suara printer natural dengan lisensi jelas** setelah fase/durasi nyata terukur. Gunakan satu audio manager; SoundPool hanya untuk efek pendek yang sesuai, bukan untuk suara panjang/kontinu.
6. **Uji satu PrintJob sintetis dari awal sampai selesai** tanpa LIVE atau queue produksi. Review beberapa variasi Free/Small (target 4–6 pola T1–T6), Large+, Very Large, Super, dan Dedication melalui APK debug. APK hasil penilaian harus diunggah sebagai artifact yang benar-benar dapat diunduh.

Sebelum satu Actions gabungan berikutnya, audit perubahan yang memang baru, tes yang sudah lulus, formatter/analyzer, dependency, Gradle, aset/lisensi, dan workflow. Jangan mengulang tes root/PirateTok M1 bila source terkait tidak berubah. Jangan membuat queue/consumer produksi (M3), UI importer/katalog persisten (M4), player/renderer/controller/ticker/audio manager kedua, PrintJob Gift LIVE produksi, atau auto-print. `commonMsgIdVerified=false` tetap wajib.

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


## Status implementasi M2 setelah chat terputus — 1 Januari 2027

- Branch `m2/engine-player-foundation-20270101` memiliki 15 commit di atas `main` dan tidak tertinggal; implementasi source M2 benar-benar sudah tersimpan. Jangan mulai ulang dari audit awal atau membuat ulang file yang sudah ada.
- Source yang sudah ada: `printer_stage.dart` (CustomPainter untuk latar dan mekanisme standby), `print_timeline.dart` (fase umum, progress berbasis elapsed time, satu Ticker), `printer_audio_manager.dart`, `printer_companion_video.dart`, `printer_video_surface.dart`, `runtime_asset_archive.dart` (arsip 32 file), `synthetic_print_job.dart`, serta Kotlin `PfpPrinterMediaBridge.kt` dengan satu ExoPlayer dan satu SoundPool.
- Asset runtime bundle ada di `app/assets/pfp_m2_runtime_assets_bundle.zip`; fixture H.264 debug-only ada di `app/android/app/src/debug/assets/pfp_m2_fixture.mp4`. Fixture bukan video produk dan tidak boleh masuk APK rilis.
- Tes baru mencakup validasi timeline generik, alignment geometri standby, pembacaan bundle/decode gambar, pergantian slot video melalui mock channel, routing audio melalui mock channel, dan pemeriksaan file font/lisensi. Semuanya lulus dalam Actions #45.
- Durasi yang dipakai sebagai contoh pada unit test timeline adalah data uji deterministik, bukan timing produksi. Tidak ada lintasan, kecepatan, akselerasi, durasi, jeda, atau batas gerak runtime yang disetujui; semuanya dibuat dari nol.
- Source Flutter belum menghubungkan stage, timeline/ticker, renderer kartu, media, dan satu PrintJob menjadi layar/alur cetak utuh. `app/lib/main.dart` masih membuka `QueueSettingsScreen`. Native player/sound bridge dan controller Flutter juga belum dibuktikan pada perangkat.
- **Butir 1 integrasi jalur engine sudah tersambung:** `PrinterEngineCanvas` menghubungkan satu `SingleTickerPrintController` yang sudah ada dan satu `PrinterStage` Canvas. `PrinterStageFrameResolver` masih menjadi masukan wajib yang belum memiliki implementasi profil gerak. Lanjutkan komposisi raster artwork, avatar, frame/ring dan teks sesuai layout yang disetujui; setelah itu rancang gerakan dari nol dan minta persetujuan eksplisit sebelum menetapkan parameter.
- Setelah gerak nyata tersedia, tetapkan fase/event timeline untuk audio (butir 3), verifikasi katalog uji dan satu player 16:9 (butir 4), pilih serta integrasikan suara natural berlisensi (butir 5), lalu uji satu PrintJob sintetis dari awal sampai selesai dan siapkan APK uji (butir 6).
- Actions #45 tidak mengunggah APK artifact dan belum ada pengujian HP. Run #47 (ID `53161288988`) pada 1 Januari 2027 berhasil menjalankan formatter, Flutter analyzer dan Flutter tests setelah koreksi analyzer; build APK serta upload artifact dilewati karena `BUILD_APK=false`, dan daftar artifact kosong. Tidak ada APK atau pengujian HP. Jangan menyatakan M2 selesai atau performa diterima sebelum uji visual/perangkat yang dipersyaratkan SPEC.


## Checkpoint M2 — jalur controller/timebase/Ticker ke satu Canvas stage — 1 Januari 2027

### Source yang tersimpan
- Branch M2 HEAD: `4e194975da19f0121ee57caecc2101a1d86c20e6`. Perubahan integrasi source ada pada `2d0a6d4`; koreksi analyzer pada `be0ef1d`; commit akhir `4e19497` hanya menyimpan format otomatis oleh workflow.
- `app/lib/engine/printer_engine_canvas.dart` menempatkan `SingleTickerPrintController` yang sudah ada di belakang satu `PrinterStage` yang sudah ada. Widget memakai satu `SingleTickerProviderStateMixin`; penggantian job/profile menghentikan dan menggunakan kembali controller/Ticker yang sama.
- `app/lib/engine/print_timeline.dart` mendapat metode `stop()` untuk menghentikan job sintetis aktif dan membersihkan referensinya tanpa membuat Ticker lain.
- `app/lib/engine/printer_stage.dart` menerima `PrinterStageFrame`: posisi komponen mekanisme, raster komposisi transparan full-artboard 1536×1536, clip reveal opsional, serta glow siap pakai opsional. Decode gambar/layout bukan bagian dari paint setiap frame.
- `PrinterStageFrameResolver` belum disediakan karena harus menerjemahkan rancangan gerak yang disetujui menjadi pose render. Tidak ada lintasan, urutan gerak, angka kecepatan, akselerasi, durasi, jeda, travel atau batas gerak runtime yang dibuat pada batch ini.
- Tes baru menguji pergantian satu SyntheticPrintJob Free ke satu SyntheticPrintJob Gift Large pada Canvas dan controller/Ticker yang sama. Fixture 100 ms hanya data tes dan bukan nilai runtime.

### Validasi dan batas
- Run #46 (ID `53161069050`) gagal pada Flutter analyzer: konstruktor `const PrinterStageFrame` melakukan pemeriksaan atas lebar/tinggi `ui.Image` yang bukan nilai konstan. Perbaikan mengubah konstruktor umum menjadi konstruktor biasa sehingga assert berjalan saat runtime; konstruktor standby tetap const.
- Run #47 (ID `53161288988`) pada SHA pemicu `be0ef1dd9534289fb57f5aac53f45d9a450ef887` berstatus **success**. Formatter, Flutter analyzer, dan Flutter tests lulus. Root/PirateTok dilewati karena source tersebut tidak berubah di branch M2.
- Sinkronisasi formatter otomatis membuat commit `4e194975da19f0121ee57caecc2101a1d86c20e6`, hanya memformat `printer_engine_canvas.dart`; tidak menjalankan workflow kedua.
- Build APK dan upload artifact dilewati. Run #47 memiliki 0 artifact. Tidak ada APK, uji visual atau uji perangkat Android yang dihasilkan.
- Komposisi artwork, frame/ring vector, avatar dinamis, teks, mapping slot final ke stage, motion resolver, profil gerak, integrasi audio berbasis fase nyata dan layar printer belum selesai.
- `main.dart` tetap membuka `QueueSettingsScreen`. M2 belum menjadi alur cetak end-to-end. `commonMsgIdVerified=false` dan batas M3/M4 tetap berlaku.

### Langkah berikutnya
- Siapkan satu komposisi kartu per job sebelum animasi: gunakan WebP ornament, JSON layout, koordinat/quad V3 atau V2 yang telah disetujui, avatar dinamis, frame/ring, serta teks dinamis. Jangan menggunakan font Noto yang tertulis pada metadata lama; keluarga Roboto dan Roboto Serif tersedia, tetapi bobot/axis final masih belum dikunci.
- Setelah jalur komposisi siap, konsultasikan rancangan gerak runtime dari nol. Jangan implementasikan `PrinterStageFrameResolver` dengan parameter gerak sebelum rancangan gerak disetujui secara eksplisit.
- Pertahankan satu renderer, satu controller/timebase, satu ticker, satu player, dan satu audio manager. Jangan membuat queue/consumer M3 atau importer video M4.
