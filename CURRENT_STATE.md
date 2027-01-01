# CURRENT_STATE — PFP Printer Android

> Snapshot kesinambungan diperbarui 1 Januari 2027 setelah revisi alur milestone media. Selalu periksa ulang HEAD GitHub sebelum bekerja.

## Status utama

**Milestone aktif: M1 — IN PROGRESS. M2 belum dimulai.**

Fondasi Flutter/Android dan integrasi core M1 sudah melewati validasi gabungan. Fokus M1 yang sengaja ditinggalkan untuk chat berikutnya adalah pemeriksaan aset video/audio dan penguncian keputusan media. Jangan mengulang pekerjaan Flutter/Android atau pekerjaan core yang sudah lulus.

M1 belum boleh dinyatakan selesai sebelum seluruh kebutuhan media yang dapat memengaruhi M2 ditutup atau secara eksplisit disetujui untuk ditunda. M2 belum dimulai: belum ada renderer Canvas 2D, animasi mekanisme runtime, pemutar video pendamping, atau mesin suara printer.

## Repository dan checkpoint terverifikasi

- Repository resmi: yogaadiari-sys/Printer-Live; visibilitas tetap public.
- Branch aplikasi: main.
- HEAD main saat snapshot ini disusun: b1c22f7bf69519aee25e46bbf02f2e6a70c47692 — hanya memperbarui README agar sesuai dengan status M1 terbaru.
- Commit source/aplikasi terakhir sebelum pembaruan README: 9a0324e7d5fd4f84fbb92a06e52444bad531fd3f — sinkronisasi otomatis formatting M1 dan scaffold Flutter/Android setelah validasi.
- Commit PR #2 yang diuji oleh Actions: bbc654a9554a3b81b471c097cf1078c225d26b9.
- PR #2 telah di-squash-merge ke main; isinya memisahkan UI Pengaturan dari implementasi SQLite melalui AppSettingsRepository.
- Branch dokumentasi: project-notes; periksa HEAD aktual lagi saat chat baru dimulai.
- Workflow validasi gabungan: .github/workflows/dart-core-validation.yml. Workflow berjalan pada push main dengan path filter untuk kode/config aplikasi; perubahan dokumentasi saja tidak menjadi pemicu.
- GitHub Actions run #41 (ID 53125584286): SUCCESS.
  - Formatter dan verifikasi format: lulus.
  - Analyzer Dart utama: lulus.
  - Tes package utama: 96 lulus.
  - Analyzer dan tes package PirateTok: lulus, 8 tes lulus.
  - Flutter analyzer: lulus.
  - Tes Flutter: 4 lulus.
  - Build flutter build apk --debug: sukses; log menyatakan Built build/app/outputs/flutter-apk/app-debug.apk.
  - Tahap sinkronisasi scaffold/formatting: sukses; commit otomatis 9a0324e masuk ke main.
- Run #40 sebelumnya berakhir cancelled karena tes widget macet saat mencoba menunggu SQLite di dalam widget test. Akar masalah telah diperbaiki pada PR #2; jangan mengulang solusi lama yang menggunakan tester.runAsync untuk menunggu plugin database pada widget test.
- Run #41 tidak mengunggah artifact APK. File APK hasil build tidak tersedia sebagai unduhan dari run tersebut. Build adalah bukti kompilasi, bukan bukti aplikasi berjalan di HP.
- Tidak ada hasil uji perangkat Android, pengukuran RAM/CPU/frame drop, atau pengujian force-stop pada HP sasaran.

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
- Free/Small T1–T6 revisi v3, Large+/Dedication v2 telah disetujui. Jangan ubah geometri, ukuran, gap, bingkai, atau urutan layer tanpa instruksi.
- Template Free tetap 01_free_classic; pasangan gift berbayar tetap tercantum di SPEC §13.3 dan dipilih 50:50 per kartu individual saat job dibuat.
- Audit GiftTierOverrides lama sudah dilakukan sampai batas bukti. Simbol ditemukan, tetapi nilai/daftar override dan pemetaan konfigurasi lama tidak dapat dipulihkan. Jangan mengarang override.
- Area visual printer adalah 50% tinggi area konten APK; lebarnya hampir penuh. Bukan 50% lebar panel.

## Media — keputusan dan pembagian implementasi M1–M4

**Hasil inventaris aktual:**
- Tidak ada video pendamping aplikasi.
- Tidak ada file audio/efek suara printer yang disediakan atau disetujui.
- Satu file Library root Screenrecorder-2026-12-10-05-44-04-957.mp4 adalah screen recording TikTok LIVE portrait sekitar 266 detik, 720×1600, dengan UI/chat overlay. Track AAC mono adalah audio insidental rekaman, bukan efek printer.
- Folder /PFP Printer - Aset APK Baru berisi latar statis, empat PNG komponen mekanik, layout Free/Small/Large+/Dedication, JSON, GIF, dan ZIP. Tidak ada koleksi video/audio pendamping.

**Keputusan pengguna yang disetujui:**
- Video bukan konten permanen yang ditentukan developer. Pengguna akan memasukkan dan mengelola video sendiri melalui Pengaturan M4; file disimpan lokal di HP.
- Ada video default dan empat slot tier: Small, Large, Very Large, Super.
- Video default berulang ketika idle. Video tier berubah ketika Gift PrintJob benar-benar mulai aktif/dicetak, bukan ketika diterima atau masuk antrean. Job menunggu tidak boleh mengubah video. Bila gift berikutnya langsung mulai, player beralih langsung ke tier berikutnya; default kembali ketika tidak ada Gift PrintJob aktif. Free job memakai video default.
- Audio bawaan video dibisukan secara default supaya tidak bertabrakan dengan suara printer.
- M2 membuat satu pemutar video 16:9 dan kontrak katalog; uji menggunakan katalog/klip sementara yang bukan konten produk dan tidak masuk APK rilis. M4 membuat UI impor/pengelolaan dan katalog persisten sesuai kontrak yang sama.
- Suara printer harus natural, berkualitas, dan sinkron dengan gerakan. Semua fase mengikuti satu timeline. Suara kertas bukan keharusan karena kertas/curl statis.
- SoundPool Android adalah kandidat untuk efek pendek yang cocok (batas sekitar 1 MB per sampel hasil decode); tidak dipaksakan untuk efek panjang/kontinu. Backend final dipilih pada M2 setelah durasi, ukuran, dan kebutuhan loop diketahui, tetap di bawah satu audio manager.
- Rekomendasi awal video impor (menunggu konfirmasi): MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, sekitar 2 Mbps; AAC-LC opsional dan dibisukan. Android mendokumentasikan dukungan H.264 Baseline/MP4 serta rekomendasi 720p30; codec lain hanya diterima setelah uji perangkat. File non-16:9 direkomendasikan memakai contain/letterbox, bukan dipotong/diregangkan. File tidak kompatibel ditolak dengan pesan jelas; tanpa transcode otomatis.

**Urutan kerja untuk mencegah blocker:**
- M1 menutup kontrak kebutuhan media dan batas kompatibilitas; tidak perlu menyediakan file final.
- M2 membangun gerakan/timeline, satu video player, satu audio manager, dan uji satu PrintJob contoh. M2 tidak menunggu M3 queue atau M4 import UI.
- M3 membangun queue/consumer tunggal di atas mesin M2 dan menerbitkan lifecycle status stabil (queued, started/active, completed, failed) untuk M4; status cancelled hanya bila kebijakan pembatalan disetujui.
- M4 mengimpor file video dari HP, menyimpan lokal, mengelola slot default/tier, lalu menghubungkan lifecycle M3 ke player M2. Tidak membuat player kedua.
- M5 menguji file pengguna dan performa media bersama gerakan di HP.
- Klip uji M2 tidak boleh dipakai sebagai konten permanen di APK rilis. Jangan transcode file pengguna otomatis; kompatibilitas diperiksa dan file yang tidak didukung ditolak dengan pesan jelas kecuali pengguna menyetujui solusi lain.

**Langkah M1 berikutnya:**
- Minta konfirmasi pengguna untuk profil video rekomendasi: MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, sekitar 2 Mbps; AAC-LC opsional dan dibisukan.
- Minta konfirmasi perilaku file di luar rasio 16:9: rekomendasi contain/letterbox agar seluruh gambar terlihat tanpa distorsi/crop. File yang codec-nya tidak didukung ditolak dengan pesan jelas; tidak ada transcode otomatis.
- Setelah keputusan tersebut dikunci, M1 dapat ditutup tanpa menunggu video/audio final. Sumber efek suara final dipilih pada M2 setelah timeline gerak terukur; hal itu tidak menghalangi dimulainya M2. Jangan mulai M2 sebelum pengguna mengonfirmasi standar impor dan M1 dinyatakan selesai.

## Status gerbang identitas dan produksi

- commonMsgIdVerified=false tetap wajib. Replay/retransmisi ID pesan, perilaku tiap update combo, reuse groupId setelah final, dan reconnect nyata belum terbukti.
- Keputusan pengguna: tunda observasi LIVE mandiri tambahan sampai tersedia APK untuk uji integrasi/perangkat. Ini bukan izin membuka gate lebih awal.
- Tidak ada Gift PrintJob produksi dari event LIVE, tidak ada auto-print, dan tidak ada consumer/dispatcher produksi.
- Pengujian/observasi sebelumnya tidak boleh diulang tanpa alasan baru. Bukti lama dan batasnya tercatat di DECISION_LOG.md.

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
