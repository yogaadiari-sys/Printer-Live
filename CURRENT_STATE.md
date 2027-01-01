# CURRENT_STATE — PFP Printer Android

> Snapshot kesinambungan per 1 Januari 2027 setelah GitHub Actions run #41. Periksa ulang branch dan HEAD di GitHub sebelum bekerja. Dokumen ini adalah status aktif; riwayat keputusan penting tetap berada di DECISION_LOG.md.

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

## Media — fokus konsultasi M1 berikutnya

**Ketersediaan aset saat ini:**
- Belum ada file video pendamping aplikasi.
- Belum ada file audio/efek suara printer yang disediakan atau disetujui untuk aplikasi.
- Rekaman `Screenrecorder-2026-12-10-05-44-04-957.mp4` adalah rekaman layar TikTok LIVE vertikal sekitar 266 detik, 720×1600, dengan UI/chat overlay. Fungsinya hanya referensi visual mekanisme; bukan video pendamping.
- Rekaman tersebut memang memiliki audio AAC mono, tetapi itu audio insidental dari screen recording, bukan aset audio/efek printer yang telah dipilih atau disetujui. Jangan menyatakan bahwa proyek sudah mempunyai audio printer.

**Keputusan yang sudah disetujui:**
- Pemetaan utama video pendamping berdasarkan tier gift: Small, Large, Very Large, dan Super.
- Area video 16:9 di bawah area printer; video default berulang saat idle; ketika gift benar-benar diproses video mengikuti tier gift yang sedang dikerjakan; setelah proses berakhir kembali ke default. Detail waktu transisi dan perilaku job menunggu belum dikunci.
- Suara printer yang diinginkan harus natural dan sinkron dengan fase mekanisme: printhead, proses cetak/tinta, dan slider/rel. Suara kertas hanya bila ada sumber suara yang tepat dan cocok.

**Tujuan chat berikutnya adalah KONSULTASI, bukan audit file yang diasumsikan sudah ada:**
- Pengguna ingin membahas kebutuhan, opsi sumber/pembuatan video, karakter video default dan per-tier, serta solusi audio/efek suara printer.
- Mulai dari diskusi kebutuhan dan rekomendasi teknis dengan pro-kontra, biaya/usaha, dan konsekuensi performa. Jangan menganggap pengguna telah memiliki file media.
- Jangan mulai mencari/mengunduh/membuat video atau audio, mengimpor aset, atau mengimplementasikan player/audio engine sebelum pengguna menyetujui arah yang akan ditempuh.
- Belum diputuskan: isi/jenis video tiap tier dan default, apakah memakai satu klip atau beberapa klip, cara mendapatkan/membuat sumber video, waktu pergantian, penanganan beberapa gift menunggu, audio asli video ON/OFF, sumber/karakter efek printer, tumpang tindih suara, dan kontrol mute/volume.
- Jangan mengerjakan media pada sesi sebelum pengguna memulai konsultasi. Ini adalah titik handoff berikutnya.

## Status gerbang identitas dan produksi

- commonMsgIdVerified=false tetap wajib. Replay/retransmisi ID pesan, perilaku tiap update combo, reuse groupId setelah final, dan reconnect nyata belum terbukti.
- Keputusan pengguna: tunda observasi LIVE mandiri tambahan sampai tersedia APK untuk uji integrasi/perangkat. Ini bukan izin membuka gate lebih awal.
- Tidak ada Gift PrintJob produksi dari event LIVE, tidak ada auto-print, dan tidak ada consumer/dispatcher produksi.
- Pengujian/observasi sebelumnya tidak boleh diulang tanpa alasan baru. Bukti lama dan batasnya tercatat di DECISION_LOG.md.

## Roadmap

| Milestone | Fokus | Status |
|---|---|---|
| M1 | Kunci kebutuhan, aset, aturan event/job/media, dan fondasi Flutter/Android | IN PROGRESS — fokus berikutnya audit video/audio |
| M2 | Satu mesin Canvas 2D, gerak mekanisme, video/audio dasar, APK uji visual | Belum dimulai |
| M3 | Satu scheduler/consumer antrean, prioritas gift, status job, penanganan gagal/penuh | Belum dimulai |
| M4 | Integrasi LIVE, antrean, video, dan Pengaturan | Menunggu M1–M3 |
| M5 | Uji aplikasi terintegrasi pada perangkat sasaran | Menunggu M4 |
| M6 | APK final | Menunggu M5 |

## Langkah berikutnya yang direkomendasikan

**Pada chat berikutnya, tuntaskan pemeriksaan aset video/audio dan keputusan media M1.** Mulai dari aset yang benar-benar tersedia di Library/repository, periksa isi, format, durasi, resolusi, kualitas, audio track, dan kelayakan hak penggunaan. Pisahkan fakta file dari kebutuhan produk.

Keputusan yang masih perlu diselesaikan setelah pemeriksaan:
1. File mana yang menjadi default video dan file untuk masing-masing tier Small/Large/Very Large/Super; apakah diperlukan video baru atau cukup mengimpor file yang pengguna miliki.
2. Video berubah ketika event diterima atau ketika job mulai diproses; bagaimana menjaga video sesuai dengan job yang benar jika beberapa gift menunggu.
3. Audio asli video pendamping diputar atau dibisukan.
4. Efek suara printer apa yang tersedia/berhak digunakan, fase mana yang memakai masing-masing suara, dan kombinasi suara bersamaan.
5. Apakah perlu kontrol mute/volume.

Jangan membuat file media generik atau memilih efek suara pengganti tanpa persetujuan pengguna. Jangan mulai renderer/player/audio engine M2 sebelum kebutuhan media cukup jelas. Tidak perlu menjalankan GitHub Actions untuk perubahan catatan saja.

## Aturan GitHub Actions untuk pekerjaan berikutnya

- Efisiensi Actions adalah syarat mutlak; tidak ada run per perubahan kecil.
- Sebelum satu run, inventarisasikan tes yang sudah lulus, yang berubah, dan yang memang perlu diulang.
- Selesaikan audit source, import/path, dependency, konfigurasi, formatter, analyzer, tes relevan, serta workflow preflight sebelum menjalankan satu workflow gabungan pada satu SHA.
- Perubahan dokumentasi di project-notes dan README saja tidak boleh memicu workflow aplikasi.
- Build APK hanya bila dibutuhkan untuk uji perangkat atau deliverable tahapnya; run #41 hanya memverifikasi kompilasi debug, tidak menyediakan APK unduhan.
