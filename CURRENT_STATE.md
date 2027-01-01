# CURRENT_STATE — PFP Printer Android

> **Urutan status:** checkpoint aktif terbaru ada pada bagian paling akhir file: `Checkpoint M2 — alur operasional Task 1 Free/Small dikunci`. Checkpoint lebih lama adalah riwayat; bila ada perbedaan, gunakan keputusan pada checkpoint terbaru dan `M2_MOTION_DESIGN.md`.

> Snapshot 2 Januari 2027. Komposisi statis Run #53 diterima. Alur Task 1 Free/Gift Small kini jelas: lima sapuan foto/ornamen zig-zag turun (kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan; semua arah mencetak); setiap event langsung menyelesaikan satu kartu utuh (foto+ornamen, nama, bingkai); slot 4/5/6 diacak satu kali per lembar. Kertas tidak bergerak antar-kartu. Setelah seluruh slot terisi, printhead kembali standby lalu kertas feed tepat satu kali untuk membawa lembar penuh ke curl dan menghadirkan lembar kosong berikutnya. Tidak ada feed parsial. Rincian teknis lintasan/timing/render curl masih harus dirancang dan disetujui sebelum coding. Setiap run gerak Task 1 wajib menghasilkan APK debug installable; PNG juga wajib bila visual turut dinilai.

## Status utama

**M1 SELESAI. M2 AKTIF.** Satu `PrinterEngineCanvas`, controller/timebase/Ticker, Canvas `PrinterStage`, `SyntheticPrintJob`, asset archive, komposer artwork, bridge player, dan audio manager sudah tersedia. Komposer statis sudah dirender untuk semua kelompok/template yang dicakup. Jangan mengulang fondasi tersebut.

Run #53 (ID `53171363760`) pada SHA pemicu `1c76e81c3cde6fbad6103f2888f7cfb4f9922516` selesai SUCCESS. Formatter lulus, Flutter analyzer menyatakan tidak ada masalah, dan 23 tes Flutter lulus. Workflow menyinkronkan format source/test ke commit `2b2c87e4eb12b31543f365f11bbec9661e2f3532` dengan pesan `[skip ci]`; HEAD M2 setelah pembaruan README-only yang diverifikasi pada checkpoint terbaru adalah `40c493bc9db722150f525aff672908ae596ce8da`. Branch M2 belum digabung ke `main`.

Artifact Run #53 `pfp-m2-visual-previews-53` (ID `18413843545`, 18.637.772 byte) berisi 15 PNG full-scene berukuran 1536×1624: Free/Small T1–T6, Large+ 04–09, Dedication 10–12; satu contact sheet 1536×2707; dan README. [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).

**Status penerimaan:** pengguna secara eksplisit menerima dan menyetujui komposisi statis Run #53 pada 2 Januari 2027. Ini adalah persetujuan atas komposisi yang dirender, bukan persetujuan gerakan/audio/performa HP. Run #53 tidak membuat APK (`BUILD_APK=false`) dan tidak membuktikan gerakan, audio, performa, atau perilaku HP.

Run #51 dan #52 gagal pada analyzer sebelum tes dijalankan karena kesalahan pada file tes preview. Kesalahan tersebut diperbaiki bersama-sama sebelum Run #53; jangan mengulang cara kerja bertahap tersebut. Run #53 adalah validasi berhasil terbaru untuk source/test tree di atas.

**Langkah berikutnya:** lanjutkan di chat baru khusus Task 1 untuk menyelesaikan rancangan teknis (lintasan, perpindahan antar-slot, timing dari nol, pemisahan layer kertas/curl, teknik mask/deformasi, dan uji performa). Jangan mengulang klarifikasi zig-zag, pengacakan slot, satu kartu selesai per event, keputusan B, atau feed sekali per lembar. Jangan meninjau ulang komposisi Run #53 atau mengubah geometri yang sudah disetujui. Jangan coding sebelum rancangan teknis Task 1 disetujui. Setiap Actions run yang mengerjakan gerakan Task 1 wajib membuat APK debug installable; bila visual turut dinilai, APK dan PNG harus berasal dari run/SHA yang sama.

## Repository dan checkpoint terverifikasi

- Repository resmi: `yogaadiari-sys/Printer-Live`.
- HEAD `main` setelah sinkronisasi README 2 Januari 2027: `da7b8dd32aacdece16fc22150015a20bf04905f7`; source aplikasi M1 tetap pada baseline `953b2aeb3d39ddf4deb386b5b65958fe7594072d`.
- HEAD branch M2 setelah sinkronisasi README 2 Januari 2027: `40c493bc9db722150f525aff672908ae596ce8da`. Source/test tree yang diformat dan diuji Run #53 tetap `2b2c87e4eb12b31543f365f11bbec9661e2f3532`.
- Branch `project-notes` adalah sumber catatan resmi. Selalu ambil HEAD live pada awal setiap chat; jangan memakai SHA dari chat sebelumnya sebagai asumsi.
- M2 tetap di branch terpisah dan belum digabung ke `main`. Tidak ada source M1 yang diubah dalam pekerjaan ini.
- Workflow terbaru adalah `.github/workflows/dart-core-validation.yml`; untuk M2, langkah ekspor dan upload preview PNG sudah tersedia. `BUILD_APK=false` adalah keadaan normal.
- Run #51 (ID `53171047002`) dan #52 (ID `53171246494`) failure analyzer akibat tes preview yang belum selesai diperiksa; Run #53 (ID `53171363760`) adalah validasi gabungan sukses terbaru, 23 tes lulus.
- Artifact Run #53 ID `18413843545` masih tersimpan dengan masa retensi 7 hari sejak upload. Periksa status dan ketersediaannya sebelum mengandalkan tautannya di chat mendatang.
- Tidak ada APK dari Run #53. Belum ada hasil uji HP, pengukuran RAM/CPU/frame drop, uji lifecycle player di HP, atau penerimaan gerakan/audio.

## Riwayat checkpoint setelah Actions #45 — snapshot historis, sudah disupersesi oleh checkpoint terbaru di bagian akhir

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
- Pada snapshot historis ini, validasi M2 terakhir adalah Actions #45. Status tersebut kemudian diperbarui oleh Run #47; lihat checkpoint terbaru di bagian akhir.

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

**Gerbang sekarang adalah penilaian komposisi statis oleh pengguna, bukan langsung coding gerakan.**

1. Buka artifact Run #53 yang sudah tersedia dan tampilkan contact sheet serta preview individual yang dibutuhkan. Jangan menjalankan ulang workflow hanya untuk menampilkan artifact yang sudah ada.
2. Minta pengguna menilai komposisi statis. Jangan menganggap render berhasil atau 23 tes lulus sebagai persetujuan visual.
3. Jika komposisi diterima, lanjutkan konsultasi rancangan gerakan lengkap dari nol untuk standby, rakitan crossbar-slider, printhead, cahaya, scan/reveal, jeda, return, dan perbedaan Free/Small, Large+, serta Dedication. Rancangan dibahas dan disetujui eksplisit sebelum menetapkan angka atau menulis resolver/profil.
4. Jika ada koreksi visual, selesaikan koreksi yang diminta sebagai satu batch terkoheren, audit seluruh perubahan, dan siapkan deliverable preview pada workflow/run yang sama.

**Keputusan teks dinamis:** pengguna memilih maksimum dua baris (Opsi A). Komposer mengecilkan teks hanya sampai batas minimum di layout, mengukur tinggi huruf nyata, dan mengatur jarak antarbaris/antarblok secara proporsional. Bila teks tetap tidak muat, komposisi gagal dengan jelas; jangan memotong teks dengan elipsis atau membiarkannya bertumpuk.

**Gerakan:** tidak ada lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, atau reveal runtime yang telah disetujui. Semuanya harus dirancang dari nol dan mendapat persetujuan eksplisit sebelum coding. Jangan memakai APK/run/akun lama atau GIF/JSON motion study untuk mengambil parameter runtime.

**Batas milestone:** jangan masuk M3 (queue/consumer produksi) atau M4 (UI importer video) lebih awal. `commonMsgIdVerified=false` tetap wajib; tidak ada Gift LIVE produksi atau auto-print. Video pendamping dan efek suara final belum tersedia; bukan blocker untuk pembahasan gerak. Pertahankan satu player/decoder dan satu audio manager.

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
- Preview PNG wajib untuk run yang membutuhkan penilaian visual. APK debug wajib pada run yang membutuhkan penilaian gerakan/audio di perangkat; bila keduanya dinilai, satu run menghasilkan preview dan APK. Build APK tidak perlu untuk penilaian komposisi statis saja.


## Riwayat status implementasi M2 sebelum jalur Canvas tersambung — sudah disupersesi oleh checkpoint terbaru di bagian akhir

- Branch `m2/engine-player-foundation-20270101` memiliki 15 commit di atas `main` dan tidak tertinggal; implementasi source M2 benar-benar sudah tersimpan. Jangan mulai ulang dari audit awal atau membuat ulang file yang sudah ada.
- Source yang sudah ada: `printer_stage.dart` (CustomPainter untuk latar dan mekanisme standby), `print_timeline.dart` (fase umum, progress berbasis elapsed time, satu Ticker), `printer_audio_manager.dart`, `printer_companion_video.dart`, `printer_video_surface.dart`, `runtime_asset_archive.dart` (arsip 32 file), `synthetic_print_job.dart`, serta Kotlin `PfpPrinterMediaBridge.kt` dengan satu ExoPlayer dan satu SoundPool.
- Asset runtime bundle ada di `app/assets/pfp_m2_runtime_assets_bundle.zip`; fixture H.264 debug-only ada di `app/android/app/src/debug/assets/pfp_m2_fixture.mp4`. Fixture bukan video produk dan tidak boleh masuk APK rilis.
- Tes baru mencakup validasi timeline generik, alignment geometri standby, pembacaan bundle/decode gambar, pergantian slot video melalui mock channel, routing audio melalui mock channel, dan pemeriksaan file font/lisensi. Semuanya lulus dalam Actions #45.
- Durasi yang dipakai sebagai contoh pada unit test timeline adalah data uji deterministik, bukan timing produksi. Tidak ada lintasan, kecepatan, akselerasi, durasi, jeda, atau batas gerak runtime yang disetujui; semuanya dibuat dari nol.
- Pada tahap ini jalur stage/timeline belum terhubung. Perkembangan setelah snapshot ini telah menyambungkan satu controller/Ticker ke satu Canvas stage; aplikasi tetap belum memiliki layar/alur cetak end-to-end. `app/lib/main.dart` masih membuka `QueueSettingsScreen`, dan native player/sound bridge belum dibuktikan pada perangkat.
- **Butir 1 integrasi jalur engine sudah tersambung:** `PrinterEngineCanvas` menghubungkan satu `SingleTickerPrintController` yang sudah ada dan satu `PrinterStage` Canvas. `PrinterStageFrameResolver` masih menjadi masukan wajib yang belum memiliki implementasi profil gerak. Lanjutkan komposisi raster artwork, avatar, frame/ring dan teks sesuai layout yang disetujui; setelah itu rancang gerakan dari nol dan minta persetujuan eksplisit sebelum menetapkan parameter.
- Setelah gerak nyata tersedia, tetapkan fase/event timeline untuk audio (butir 3), verifikasi katalog uji dan satu player 16:9 (butir 4), pilih serta integrasikan suara natural berlisensi (butir 5), lalu uji satu PrintJob sintetis dari awal sampai selesai dan siapkan APK uji (butir 6).
- Actions #45 tidak mengunggah APK artifact dan belum ada pengujian HP. Run #47 (ID `53161288988`) pada 1 Januari 2027 berhasil menjalankan formatter, Flutter analyzer dan Flutter tests setelah koreksi analyzer; build APK serta upload artifact dilewati karena `BUILD_APK=false`, dan daftar artifact kosong. Tidak ada APK atau pengujian HP. Jangan menyatakan M2 selesai atau performa diterima sebelum uji visual/perangkat yang dipersyaratkan SPEC.


## Checkpoint M2 — jalur controller/timebase/Ticker ke satu Canvas stage — 1 Januari 2027

### Source yang tersimpan
- Branch M2 HEAD saat checkpoint: `6c3c2f872421dda21eb498ad464b53ae2f5d0321`. Jalur engine ada pada commit `2d0a6d4`; koreksi analyzer pada `be0ef1d`; formatter otomatis pada `4e19497`; sinkronisasi README berikutnya tidak mengubah source engine.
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

## Riwayat checkpoint M2 — komposisi artwork kartu dan aturan teks dua baris — 1 Januari 2027 (disupersesi oleh Run #53)

### Source yang tersimpan
- Repository: yogaadiari-sys/Printer-Live; branch kerja: m2/engine-player-foundation-20270101.
- HEAD branch M2 pada saat source komposer terakhir didorong: ccf5c3f6137c189b0d9a7c51916e37564ef6b243. Periksa HEAD aktual karena formatter workflow dapat menyinkronkan source dan membuat commit tambahan.
- File baru: app/lib/engine/printer_artwork_composer.dart dan app/test/engine/printer_artwork_composer_test.dart.
- API komposer: prepareFreeSmallSheet untuk lembar T1–T6; prepareStandaloneGift untuk Large+; prepareDedication untuk halaman Dedication. Avatar diberikan sebagai byte gambar dinamis, terpisah dari data PrintJob M1.
- Komposisi memakai WebP ornament dan JSON master dari arsip runtime; posisi lembar memakai quad V3/V2 yang sudah disetujui; hasil akhir berupa raster transparan 1536×1536 untuk PrinterStageFrame.preparedArtworkLayer.
- Komposisi tiap slot lembar dilakukan berurutan dan gambar sementara dilepas setelah digabung, untuk membatasi puncak RAM. Decode gambar, pembacaan JSON, layout teks, dan proyeksi dilakukan sebelum animasi.
- Frame, ring avatar, dan garis pemisah Dedication menggunakan geometri/warna master asli; tidak dibuat frame tebal baru. Layout 04 Large Spotlight tetap memakai artboard 1640×1500, Gratitude minimum 96 px, dan Follow baseline 1436.
- Engine/stage/controller/Ticker yang ada tidak diubah. Tidak ada gerakan atau parameter runtime yang ditambahkan. Raster dipersiapkan untuk renderer tunggal yang sudah ada.

### Keputusan teks pengguna
- Pengguna menyetujui Opsi A: teks dinamis dapat menggunakan paling banyak dua baris.
- Jarak dihitung dari metrik tinggi huruf aktual; jarak antarblok menggunakan jarak proporsional dengan batas minimum, dan baseline dijaga berurutan agar blok tidak saling menimpa.
- Ukuran huruf boleh turun hanya sampai nilai minimum yang sudah tercatat pada layout. Jika tetap tidak muat, komposer harus gagal dan tidak menghasilkan komposisi yang bertumpuk. Tidak memakai elipsis untuk menghilangkan bagian teks.
- Pesan Dedication dua baris memakai dua baseline sumber; bila satu baris, baseline ditempatkan di tengah kedua anchor sumber.
- Bobot/axis font final tetap belum dikunci.

### Validasi dan batas
- Actions Run #48 (ID 53166954414) gagal pada analyzer karena temuan deprecation/null-safety di draft pertama; tidak ada tes dijalankan.
- Actions Run #49 (ID 53167155706) gagal pada analyzer karena variabel gambar nullable di dalam closure komposisi; tidak ada tes dijalankan.
- Actions Run #50 (ID 53167372074) pada SHA ccf5c3f6137c189b0d9a7c51916e37564ef6b243: formatter SUCCESS, Flutter analyzer SUCCESS, Flutter tests FAILURE (19 passed / 3 failed). Dua kasus gagal karena fixture display name tidak muat pada dua baris di minimum layout: 66 px pada Free/Small dan 68 px pada Large+. Satu tes `one SyntheticPrintJob hands its prepared raster to the existing Canvas stage` timeout setelah 10 menit. Ini belum membuktikan bug gerakan; diagnosis integrasi/test lifecycle masih diperlukan. Build/upload APK dilewati.
- BUILD_APK=false; build APK dan upload artifact dilewati. Tidak ada APK, screenshot hasil aplikasi, atau uji visual/perangkat pada HP.
- Jangan menurunkan batas minimum font untuk mengakali dua fixture yang gagal. Ganti fixture dengan isi yang wajar untuk pengujian lulus, dan pertahankan tes terpisah yang memastikan teks mustahil ditolak tanpa overlap. Investigasi timeout integration test secara terarah sebelum mengubah pola pump/timeline.

### Rencana berikutnya pada checkpoint 1 Januari 2027 (historis; diselesaikan/digantikan oleh Run #53)
- Perbaikan dua fixture teks dan diagnosis timeout telah diselesaikan dalam batch tes/preview yang menghasilkan Run #53 sukses.
- Run #53 telah menghasilkan dan mengunggah PNG preview adegan printer/kertas untuk T1–T6, Large+ 04–09, dan Dedication 10–12. Preview menunggu penilaian pengguna; APK tidak diperlukan untuk penilaian komposisi statis saja dan wajib pada run yang menilai gerakan/audio di perangkat.
- Setelah komposisi statis siap, konsultasikan rancangan gerakan lengkap dari nol dan tunggu persetujuan eksplisit sebelum implementasi.
- Pertahankan satu PrinterEngineCanvas, satu controller/timebase, satu ticker, satu renderer, satu player, satu audio manager. Jangan masuk M3/M4, jangan aktifkan Gift LIVE produksi atau auto-print; commonMsgIdVerified=false tetap wajib.


## Aturan wajib deliverable penilaian — keputusan pengguna 1 Januari 2027
- Berlaku untuk semua chat, sesi, branch, dan milestone proyek PFP Printer Android.
- Setiap run yang membutuhkan penilaian visual wajib menghasilkan preview PNG aktual yang dapat dibuka/diunduh. Untuk penempatan artwork, preview menunjukkan adegan printer dan kertas lengkap dengan artwork pada posisi sebenarnya; bukan hanya raster transparan atau hasil tes koordinat. Sertakan semua variasi relevan dari batch dan tandai data fixture.
- Setiap run yang membutuhkan penilaian gerakan atau audio pada perangkat wajib menghasilkan APK debug installable dari run yang sama. APK harus memiliki jalur uji untuk gerakan/audio yang dimaksud tanpa bergantung pada Gift LIVE produksi. Video/GIF capture gerak boleh menjadi bukti tambahan, bukan pengganti APK.
- Jika visual serta gerakan/audio sama-sama dinilai, run yang sama wajib mengeluarkan preview dan APK. Semua artifact harus berasal dari SHA source yang sama, diunggah, diperiksa, lalu diberikan sebagai tautan unduhan langsung.
- Formatter/analyzer/tes otomatis lulus tidak menggantikan preview atau APK yang diwajibkan dan tidak berarti hasil visual/audio/gerakan telah diterima.
- Jenis deliverable ditentukan pada preflight; workflow harus disiapkan sebelum run. Bila belum mampu, perbaiki workflow dahulu. Satu batch koheren tetap harus hemat Actions; aturan ini bukan izin run/build berulang untuk tiap edit kecil.
- **Status historis pada checkpoint Run #50:** belum ada PNG preview/APK pada run tersebut. Status itu telah diperbarui oleh Run #53 yang menghasilkan preview statis; preview kini tersedia tetapi masih menunggu penilaian pengguna.


## Checkpoint M2 — komposisi Run #53 diterima; konsultasi rancangan gerak — 2 Januari 2027

### Source dan arsitektur yang dipertahankan
- Repository `yogaadiari-sys/Printer-Live`; branch M2 `m2/engine-player-foundation-20270101`; branch catatan `project-notes`.
- HEAD M2 setelah sinkronisasi dokumentasi README/tautan catatan gerak: `a4e4efa1557fdc0fe817d6d2da44477a1104fb5d`. Source/test tree yang diformat dan diuji tetap `2b2c87e4eb12b31543f365f11bbec9661e2f3532`. M1 tetap di branch `main`, tidak berubah oleh source M2.
- Pertahankan satu `PrinterEngineCanvas`, satu `SingleTickerPrintController`/timebase/Ticker, satu `PrinterStage` Canvas, satu `SyntheticPrintJob`, satu bridge Media3 ExoPlayer, dan satu audio manager. `PrinterStageFrameResolver` belum memiliki implementasi gerak produksi.
- Komposer `PrinterArtworkComposer` menyiapkan raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Pengolahan artwork, avatar, frame/ring, proyeksi, serta teks dilakukan sebelum animasi, bukan saat paint setiap frame.

### Riwayat perbaikan validasi
- Run #51 ID `53171047002`, SHA `98ea104de455373ca30f640d7ead643b37e7d00e`: FAILURE pada analyzer. Penyebab mencakup helper font yang belum tersedia dan penggunaan API/file type yang salah pada tes preview.
- Run #52 ID `53171246494`, SHA `5a80b3b5ac99e0d220541abeab5bce54fdaf50a0`: FAILURE analyzer; masih ada rujukan helper font dan `File.listSync` yang belum dibetulkan.
- Run #53 ID `53171363760`, SHA pemicu `1c76e81c3cde6fbad6103f2888f7cfb4f9922516`: SUCCESS. Formatter PASS, Flutter analyzer PASS (`No issues found`), 23 tes Flutter PASS.
- Setelah formatter dijalankan sebelum analyzer/test, workflow menyinkronkan hasil format source/test ke commit `2b2c87e4eb12b31543f365f11bbec9661e2f3532` dengan `[skip ci]`. Commit tersebut adalah pohon source/test yang diuji; sinkronisasi tidak memicu run tambahan.
- Pelajaran proses: Run #51 dan #52 seharusnya dapat dicegah dengan pemeriksaan penuh file tes dan helper sebelum push. Jangan mengulang pola push/run satu demi satu. Semua source, tes, path, import, dependency, dan workflow harus diaudit sebagai satu batch sebelum satu run.

### Preview yang diterima dan batas bukti
- Artifact: `pfp-m2-visual-previews-53`, ID `18413843545`, ukuran 18.637.772 byte; retensi 7 hari dari waktu upload.
- Isi: 15 PNG full-scene 1536×1624 (Free/Small T1–T6, Large+ 04–09, Dedication 10–12), satu contact sheet 1536×2707, satu README.
- Preview memakai `PrinterArtworkComposer` dan `PrinterStage` aktual, latar/kertas resmi serta komponen mekanisme statis. Data avatar/nama merupakan fixture contoh dan diberi label bukan data LIVE.
- Artifact dapat diambil dari [Run #53](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).
- `BUILD_APK=false`: build APK dilewati, tidak ada APK atau artifact APK. Run ini tidak menguji gerakan/audio/performa di HP.
- **Komposisi statis DITERIMA pengguna pada 2 Januari 2027.** Tidak perlu mengulang penilaian visual. Hasil Run #53 tetap hanya membuktikan komposisi statis; tidak ada APK atau bukti gerakan/audio/performa perangkat.

### Batas gerakan dan langkah berikutnya
- Geometri layout dan mekanik yang telah disetujui tetap dipertahankan. Persetujuan geometri tidak menyetujui profil gerak.
- Semua gerakan runtime—lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas, reveal—harus dibuat dari nol, dibahas, dan disetujui eksplisit sebelum implementasi. Jangan menggunakan run/APK eksperimen dari akun/repository lama atau GIF/JSON motion study untuk mengambil angka runtime.
- `MECHANISM_MAPPING_v2.json` menyimpan bagian `motion_study_only`; nilainya hanya untuk studi hubungan mekanik dan tidak boleh menjadi parameter runtime.
- Langkah berikutnya adalah konsultasi rancangan gerakan lengkap dari nol. Jangan menyajikan ulang preview Run #53 atau meminta persetujuan visual lagi. Jangan mengimplementasikan gerakan atau mengunci parameter sebelum pengguna menyetujui rancangan.
- Jika kelak pengguna meminta koreksi visual baru, kerjakan hanya bagian yang diminta dan sediakan preview aktual pada run validasi yang sama. Untuk penilaian gerakan/audio pada perangkat, satu run yang sama wajib menghasilkan APK debug installable; sertakan PNG preview pula bila visual ikut dinilai.
- M3 queue/consumer produksi dan M4 UI importer video tetap di luar cakupan saat ini. `commonMsgIdVerified=false` wajib dipertahankan.



## Checkpoint M2 — tiga task gerak dicatat; klarifikasi sapuan foto — 2 Januari 2027

### Status
- Komposisi statis Run #53 tetap diterima pengguna; jangan meninjau ulang.
- Pengguna menyetujui posisi standby yang sudah dipetakan pada `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`. Geometri/anchor/sambungan tidak dibuka ulang.
- Pengguna meminta tiga task gerak: Task 1 Free/Gift Small (foto profil lima sapuan dari atas ke bawah, tulisan nama kiri-ke-kanan sedikit tersendat, bingkai ditelusuri terakhir dengan satu lintasan bersambung tanpa jeda di sudut); Task 2 Gift Large+ (urutan sama, gerakan menulis juga untuk tulisan tambahan di bawah bingkai yang lebih lebar); Task 3 Dedication (profil tulisan tersendiri, mengikuti secara kualitatif halaman text-only pada video referensi).
- Pengguna menginginkan gerakan cepat seperti video referensi. Semua hasil cetak harus reveal sinkron dengan printhead; foto profil dan ornamen muncul bersama sapuan atas-ke-bawah, tulisan mengikuti gerak menulis, bingkai muncul terakhir.
- Video Library `/Screenrecorder-2026-12-10-05-44-04-957.mp4` sudah diperiksa. Bagian Dedication yang dimaksud adalah halaman satu lembar yang didominasi tulisan, dengan reveal baris demi baris dari atas menuju bawah. Ini rujukan kualitatif, bukan sumber angka/timing runtime.
- Catatan khusus lengkap: `M2_MOTION_DESIGN.md`. Status dokumen: arahan pengguna telah dicatat; rancangan gerak lengkap belum disetujui dan belum boleh diimplementasikan.

### Klarifikasi terdekat
- Perlu memastikan apakah lima sapuan foto profil berarti lima lintasan **horizontal kiri-ke-kanan**, yang masing-masing berpindah semakin ke bawah (rekomendasi awal berdasarkan gerak printhead sepanjang crossbar), atau maksud lain. Jangan memilih salah satu tanpa konfirmasi.

### Batas
- Belum menetapkan angka kecepatan, akselerasi, durasi, jeda, travel, batas gerak, atau timing. Kata "cepat seperti video" adalah sasaran kualitatif; jangan menyalin angka atau gerakan video.
- Satu engine, renderer, controller/timebase/Ticker, player/decoder, dan audio manager tetap berlaku. Reveal, lampu, dan suara harus sinkron dengan satu timebase.
- Return ke standby, detail pergerakan setiap baris Dedication, pola micro-stutter tulisan, dan tikungan/putaran bingkai masih perlu diselesaikan dalam rancangan lengkap.
- Jangan mengulang M1/fondasi M2. Jangan masuk M3/M4. `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.

### Berikutnya
1. Konfirmasi arah lima sapuan foto profil.
2. Bahas dan minta persetujuan eksplisit atas rancangan lengkap ketiga task sebelum coding atau penguncian angka.
3. Saat gerakan/audio diuji pada HP, satu run gabungan yang sama wajib menghasilkan APK debug installable; PNG juga wajib bila visual ikut dinilai.


## Checkpoint M2 — lima sapuan dikonfirmasi; return printhead dan feed kertas/kartu menuju curl — 2 Januari 2027

### HEAD branch terakhir diverifikasi (2 Januari 2027)
- `main`: `3497a21fa6d39e80cda2ead6062bce3a5eb7bafb` (README/docs-only; baseline source M1 tetap).
- `m2/engine-player-foundation-20270101`: `bf3b3bedf0bd0a751b298c918ad66ec758abb526` (README/docs-only; source/test M2 tervalidasi tetap di tree Run #53).
- `project-notes`: `e134fbd89967923386d11639ce0e8c45b9e4ca7c` (pembaruan spesifikasi, rancangan gerak, status, keputusan, dan handoff).
- Actions terbaru tetap Run #53; pembaruan dokumentasi ini tidak mengubah source aplikasi dan tidak memicu Actions.

### Arahan pengguna yang diterima
- Lima sapuan foto Task 1 adalah lima lintasan horizontal kiri-ke-kanan; setiap lintasan berikutnya bergerak ke jalur yang lebih bawah hingga foto profil dan ornamen selesai di-reveal.
- Setelah mencetak, printhead/rakitan harus kembali ke posisi standby yang telah disetujui mengikuti karakter gerak pada video referensi.
- Kertas harus bergerak/feed mengikuti video referensi. Kartu yang sudah tercetak tetap menyatu dengan lembar dan bergerak bersamanya hingga mencapai serta mengikuti zona curl. Tidak boleh tampak lepas, diam saat kertas berjalan, atau hilang mendadak di batas datar/curl.
- Performa APK yang ringan adalah syarat mutlak untuk tiga task, return, dan feed/curl. Kualitas, detail, perspektif, dan kejernihan artwork tidak boleh dikorbankan untuk menghemat sumber daya.
- Arahan terbaru ini mengganti aturan SPEC lama yang melarang feed kertas. Lingkungan printer, meja, dan rel pemandu tetap diam; kertas beserta kartu bergerak pada fase feed.

### Fakta kode M2 yang diperiksa
- `PrinterStageImages` memuat `PFP_Printer_Static_Background_With_Paper.png` sebagai satu bitmap latar yang menyatukan printer, kertas, dan curl; `PrinterStage` menggambarnya utuh.
- `PrinterStageFrame` saat ini memuat rect empat komponen mekanik, raster artwork siap gambar, reveal clip, dan lampu. Belum ada transform feed kertas, transform artwork yang mengikuti kertas, atau geometri/occlusion curl.
- `PrinterStageFrameResolver` belum memiliki implementasi gerak produksi. Karena itu return printhead dan feed kertas/kartu sampai curl belum tersedia di source/APK sekarang. Fitur ini secara teknis dapat dibuat dalam Canvas renderer yang sama, tanpa engine/ticker tambahan.
- Video referensi telah ditinjau ulang pada bagian feed/curl dan return. Secara visual lembar/kartu berlanjut ke bagian depan melengkung dan rakitan printhead kembali ke area parkir atas. Rekaman hanya menjadi acuan visual kualitatif; bukan sumber nilai timing/kecepatan runtime.

### Arah teknis untuk dievaluasi — belum disetujui/final
- Pertahankan gambar latar resmi sebagai sumber visual; pisahkan secara non-destruktif layer lingkungan statis, bidang kertas, dan penutup/occlusion curl supaya komposit posisi awal tetap cocok dengan preview yang sudah diterima.
- Siapkan artwork dan mask/geometri dasar sebelum animasi. Ketika feed berjalan, gunakan transform yang sama untuk kertas serta artwork kartu yang sudah tercetak, lalu clip sesuai siluet kertas dan occlusion curl. Tambahkan deformasi/mesh/strip hanya pada area tekukan bila diperlukan untuk menjaga perspektif.
- Pada setiap frame hitung posisi/progres dari satu timeline dan gambar aset/cache yang sudah siap. Jangan decode, parse, menyusun ulang teks/artwork, membuat bitmap besar, atau melakukan manipulasi piksel CPU per frame.
- Menggeser raster kartu datar saja lebih murah, tetapi berisiko tampak mengambang/menembus curl. Metode itu hanya boleh dipakai jika hasil visual terbukti menyatu dengan permukaan.

### Status dan langkah berikutnya
- Dokumentasi berubah; source aplikasi tidak berubah. Tidak ada APK, pengukuran RAM/CPU/frame drop, atau uji perangkat untuk gerak feed/return pada checkpoint ini. Tidak menjalankan GitHub Actions untuk pembaruan dokumentasi.
- Tetap satu `PrinterEngineCanvas`, satu `SingleTickerPrintController`/timebase/Ticker, satu `PrinterStage` Canvas, satu player/decoder, dan satu audio manager. M3/M4 tetap di luar cakupan; `commonMsgIdVerified=false` tetap wajib.
- Lanjutkan diskusi sampai rancangan lengkap ketiga task mencakup lintasan mekanik, return, feed kertas, gerak kartu/curl, reveal, lampu, suara, serta kriteria uji performa. Jangan coding atau menetapkan angka runtime sebelum persetujuan eksplisit pengguna.


## Checkpoint M2 — batas curl diterima; Task 1 ditetapkan sebagai fokus chat berikutnya — 2 Januari 2027

### Arahan pengguna yang diterima
- Peta geometri terbaru dari pengguna berukuran 1536×1536. Zona transisi lengkung kira-kira Y=1220–1300; kotak oranye bertanda `MUKA CURL / LENGKUNG DEPAN` berada kira-kira Y=1300–1436.
- Kartu yang tergulung harus berhenti dan diam di dalam kotak oranye muka curl. Batas tertingginya adalah garis oranye atas kotak muka curl (sekitar Y=1300); kartu tidak boleh melewati garis ini ke arah atas.
- Kartu wajib mengikuti kontur, perspektif, dan permukaan curl secara realistis. Tidak boleh terlihat seperti tempelan/stiker datar, melayang, menembus, terpotong aneh, atau terdistorsi tidak wajar.
- Gerakan return printhead ke posisi standby termasuk wajib di Task 1.
- Setiap GitHub Actions run yang mengerjakan implementasi, perbaikan, atau validasi gerakan Task 1 wajib menghasilkan APK debug installable untuk diuji pengguna pada HP. APK harus mencakup seluruh gerakan Task 1, return, feed kertas/kartu, dan posisi akhir diam di curl. Tidak boleh ada Task 1 motion run test-only tanpa APK.
- Performa APK ringan tetap syarat mutlak tanpa mengorbankan kualitas visual dan perspektif.

### Fakta dan batas implementasi
- `PrinterStage` saat ini menggunakan satu bitmap latar gabungan printer/kertas/curl; `PrinterStageFrame` belum memiliki transform feed, artwork mengikuti kertas, atau occlusion/deformasi curl.
- `PrinterStageFrameResolver` belum memiliki gerakan produksi. Tidak ada APK atau pengukuran performa untuk gerakan ini.
- Geometri mekanisme standby yang disetujui tidak berubah. Lingkungan printer/meja/rel diam; kertas dan artwork bergerak saat feed.
- Urutan/overlap antara return printhead dan feed kertas belum dikunci; rancang dari video dan ajukan sebagai bagian rancangan Task 1, jangan menebak.

### Fokus handoff
- Task 1 saja: lima scan foto kiri-ke-kanan turun bertahap, tulisan nama sedikit tersendat, bingkai ditelusuri terakhir, return printhead ke standby, feed kertas/kartu hingga kartu diam di kotak muka curl.
- Rancangan lengkap Task 1 dan metode teknis/performa harus disetujui sebelum coding. Task 2 dan Task 3 tidak perlu dibuka dalam chat khusus Task 1 kecuali diminta.
- Dokumentasi diubah; source aplikasi tidak berubah. Tidak menjalankan Actions untuk dokumentasi-only.


## Checkpoint M2 — alur operasional Task 1 Free/Small dikunci — 2 Januari 2027

### Keputusan pengguna
- Lima sapuan foto profil dan ornamen membentuk zig-zag turun: (1) kiri→kanan, (2) kanan→kiri, (3) kiri→kanan, (4) kanan→kiri, (5) kiri→kanan. Semua lima lintasan aktif mencetak; tidak ada gerakan balik kosong.
- Satu kartu harus selesai seluruh tahap sebelum printhead pindah: foto profil+ornamen → nama/username → bingkai.
- Setiap event cetakan masuk langsung diproses hingga satu kartu selesai. Sistem tidak menunggu semua event 4/5/6 terkumpul dahulu.
- Urutan slot 4/5/6 diacak sekali untuk satu lembar; tiap slot dipakai sekali. Contoh urutan 4 slot: 3→2→1→4. Posisi template tidak berubah dan pengacakan slot tidak menggantikan aturan pemilihan template.
- Setelah satu kartu selesai, sistem menunggu event berikutnya; printhead berpindah ke slot berikutnya ketika event berikutnya datang. Kertas tidak bergerak antar-kartu.
- Setelah semua slot pada lembar penuh selesai dicetak, printhead kembali ke standby, lalu kertas feed tepat satu kali. Gerak feed membawa lembar penuh dan kartu-kartu ke area curl sekaligus menghadirkan lembar kosong baru. Return dan feed berurutan, tanpa overlap.
- Sebelum semua slot terisi, tidak ada feed parsial atau otomatis. Satu kartu saja tetap dicetak langsung; lembar yang belum lengkap menunggu event berikutnya.

### Batas dan status
- Fokus chat berikutnya hanya Task 1 Free/Gift Small. Task 2 Large+ dan Task 3 Dedication tidak dibuka dalam tahap ini.
- Rancangan alur pengguna sudah cukup jelas; belum ada persetujuan rancangan teknik gerak lengkap. Belum ditetapkan koordinat/lintasan detail, jarak antar-sapuan, perpindahan antar-slot acak, pola mikro tulisan, kurva bingkai, lintasan return, teknik render kertas/curl, serta timing/parameter runtime.
- Angka dan lintasan dibuat dari nol; video hanya referensi karakter visual/kecepatan, bukan sumber parameter. Jangan coding sebelum rancangan teknis Task 1 disetujui.
- Source aplikasi tidak berubah. Tidak menjalankan Actions atau membuat APK untuk pembaruan dokumentasi.