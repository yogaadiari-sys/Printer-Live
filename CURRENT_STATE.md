# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 1 Januari 2027. Jika status berubah, perbarui bagian ini; jangan menambahkan snapshot audit baru di bawah dokumen. Riwayat keputusan penting berada di DECISION_LOG.md.

## Status singkat dan titik sambung wajib untuk chat berikutnya

Bagian ini adalah ringkasan cepat agar chat baru langsung melanjutkan dari keputusan terbaru.

**Terakhir diselaraskan:** 1 Januari 2027.

**Posisi pekerjaan:**
- Milestone aktif: **M1 — kunci kebutuhan dan siapkan fondasi aplikasi**.
- Status: **IN PROGRESS, belum selesai**. Latar statis dan empat aset dinamis resmi sudah dipilih. Paket Dropbox v2 sudah diperiksa: 12 layout JSON, 12 WebP artwork runtime, dan lembar susunan Free/Small tersedia. APK aplikasi lama sudah diaudit sebagian; struktur tier, event ternormalisasi, antrean, dan perilaku Free/Like ditemukan. Pengguna menetapkan nilai bawaan threshold: Gift Kecil 1–49, Gift Besar 50–299, Gift Sangat Besar 300–499, dan Gift Super Besar 500+ koin; nilai tersebut harus dapat diedit sendiri melalui Pengaturan dan disimpan di perangkat. Pasangan dua ID template utama untuk setiap tier sudah dipetakan dari metadata 12 layout dan dicocokkan dengan artwork APK lama. Metadata layout v2 mengubah font ke Noto, tetapi pengguna menjelaskan Noto sebelumnya diganti karena terlalu tipis ketika dicetak. APK lama memakai Roboto Serif Variable (normal + italic) dan Roboto Variable; ini menjadi rekomendasi font baseline dengan bobot lebih tebal, belum dikunci. Pengguna mengonfirmasi APK uji koneksi LIVE dari pengembangan sebelumnya di repo/akun lain pernah berhasil; jangan menggambarkan koneksi dasar sebagai belum pernah berhasil atau mengulang uji dari nol. Hasil lama itu membuktikan koneksi dasar pernah bekerja pada build tersebut, tetapi belum membuktikan kestabilan ID pesan, deduplikasi, combo, dan reconnect pada source saat ini. Source upstream PirateTok v0.2.1 sudah diaudit sampai decoder protobuf. Versi upstream asli memang membuang identitas pesan sebelum callback; salinan lokal di `packages/piratetok_live/` sekarang sudah dipatch untuk meneruskan `commonMsgId`, `commonLogId`, gift-level `giftLogId`, `orderId`, serta dua ID pembungkus WSS sebagai properti terpisah. Kestabilan `commonMsgId` tetap harus diverifikasi pada LIVE nyata sebelum dipakai untuk deduplikasi otomatis. `groupId` tidak boleh dipakai sebagai ID pesan karena rekaman uji publik memperlihatkan nilai 0 pada beberapa gift non-combo yang berbeda. Harga coin juga belum final: PirateTok tidak memiliki fungsi katalog, tetapi ada jalur endpoint TikTok `webcast/gift/list/` yang dapat dicoba tanpa tanda tangan terlebih dahulu; bila gagal/kosong perlu mapping lokal tervalidasi. Kecocokan `giftId` dan `diamondCount` dengan harga Coins panel/katalog tetap harus dibuktikan pada LIVE yang digunakan. Core Dart M1 kini mencakup model gift internal, mapper payload, kontrak `LiveConnector`, pengolah deduplikasi/combo, snapshot state, salinan lokal PirateTok v0.2.1 dengan patch metadata protobuf/WSS, dan `TikTokLiveConnector`. Status `connected` dipicu setelah handshake WebSocket. Kontrak `LiveConnector` juga sudah memiliki stream `liveEnded` yang mengirim room ID pada akhir sesi LIVE dan dibedakan dari putus jaringan; adapter meminta client menghentikan reconnect loop pada sinyal tersebut. Perilaku ini lulus tes fake client, belum dibuktikan pada LIVE nyata. Namun kestabilan `common.msgId` pada LIVE nyata, penyimpanan lokal atomik dengan PrintJob, harga Coins terverifikasi, kontrak PrintJob/profil kartu, keputusan video/audio, serta scaffold Flutter/Android masih belum selesai. Aturan prioritas antrean kini sudah dipastikan pengguna: job gift berbayar diurutkan berdasarkan harga satu gift dari tertinggi ke terendah; job Free menunggu sampai tidak ada job gift berbayar yang tersisa menunggu. Pengguna juga telah menetapkan pilihan acak sederhana 50:50 dari dua template per tier dan arsitektur konektor LIVE yang dapat diganti melalui adapter internal; keduanya tidak memerlukan sistem berat.
- Branch `main` berisi core Dart M1, adapter LIVE, transport PirateTok lokal yang dipatch, kontrak `liveEnded`, 18 tes lulus pada CI, dan satu workflow pemeriksaan Dart. UI Flutter, scaffold Android, serta penyimpanan atomik belum ada.
- Audit source upstream tepat tag `piratetok_live v0.2.1` membuktikan decoder bawaan membuang `common.msgId`, `common.logId`, gift-level `logId`, dan `orderId`; WSS juga tidak meneruskan `WebcastResponse.messages[].msgId` ke router, sedangkan `WebcastPushFrame.logId` hanya dipakai untuk ACK. **Masalah pada source upstream tersebut sudah ditangani di salinan lokal `packages/piratetok_live/`**: semua enam ID kini diteruskan terpisah sampai adapter internal. Yang belum dibuktikan adalah apakah `common.msgId` benar-benar terisi dan stabil pada LIVE nyata. Rincian ada di SPEC.md bagian 13.1.3 dan DECISION_LOG.md bagian AN.
- Percobaan katalog webcast/gift/list/ tanpa tanda tangan belum dijalankan karena belum ada room_id LIVE sumber uji. Source publik yang diperiksa tidak konsisten soal kebutuhan signing; jangan menganggap endpoint unsigned pasti berhasil.
- APK lama untuk audit: `app-release.apk`, SHA-256 `17f8bdea5fac9dfddd92849ca5849f32b3596c6efff5129acc540befe7a603d6`, sekitar 20 MB. APK adalah build Flutter release ARM64 dengan kode Dart AOT; ini bukan source Dart yang bisa dibaca langsung.

- Aset visual resmi sudah diperiksa ulang langsung dari Library: latar statis PNG RGB 1536×1536; crossbar PNG RGBA 1490×54; slider kiri 252×265; slider kanan 253×265; print head 476×309. Empat aset gerak memiliki transparansi alpha. Pengguna menyetujui studi visual mekanisme v2: crossbar masuk ke lubang besar kedua slider, sejajar dan duduk pada kuping hitam printhead, serta memanjang mengikuti jarak slider saat rakitan turun. Gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`; `MECHANISM_MAPPING_v1.json` usang. Integrasi dan kalibrasi performa APK belum dilakukan.
- Tidak ada hasil integrasi visual dari desain aset baru yang sudah diuji di APK.
- Pemetaan kertas statis 1536×1536: batas atas BIDANG UTAMA y≈250, batas bawah maksimum y1100, margin aman kiri/kanan 5%. Pengguna menyetujui hasil visual Gift Besar+ 04–09 dan Dedication 10–12 pada v2; jangan ubah tanpa instruksi. Free/Small T1–T6 versi v2 dinilai bagus dari segi susunan, tetapi pengguna meminta semua pola 4/5/6 kartu diperbesar. Revisi v3 membesarkan seluruh komposisi T1–T6 secara seragam per pola (+11.7% sampai +17.0%), mempertahankan ukuran relatif, jarak, dan tiga kelas kartu serta memastikan semua bingkai di dalam zona aman (clearance minimum 13.4 px dari batas area aman). Pengguna menyetujui v3 pada 31 Desember 2026. Seluruh hasil (PNG, GIF, JSON, bundle, dan enam PNG individual) sudah disimpan dan diverifikasi di Library folder `/PFP Printer - Aset APK Baru/`. GIF hanya pergantian preview layout statis, bukan animasi mekanisme. Kartu parsial pada curl tetap kelanjutan raster kartu sebelumnya, bukan job tambahan. Detail dan berkas acuan tercantum di SPEC.md bagian 7.

**Keputusan yang sudah disetujui; jangan ditanyakan ulang:**
- Repository tetap public.
- Semua chat memakai Bahasa Indonesia sederhana; istilah teknis harus dijelaskan dengan bahasa sehari-hari.
- Roadmap resmi adalah M1 → M2 → M3 → M4 → M5 → M6.
- Kode baru dibangun dari nol, tetapi tampilan dan proporsi aplikasi lama dipertahankan.
- Penilaian layout statis dapat dilakukan melalui preview PNG dan GIF. Setiap run/preview visual wajib memiliki GIF yang dapat ditinjau; GIF layout statis bukan animasi mekanisme. Penilaian gerak printer dan perilaku runtime tetap memerlukan GIF gerak nyata serta APK bila perlu diuji pada HP.
- Ukuran area visual printer sudah dikonfirmasi pengguna: 50% dari tinggi area konten APK (di bawah status bar Android), dengan lebar hampir memenuhi layar seperti screenshot. Angka 50% bukan ukuran lebar.
- Gambar latar resmi adalah file yang terakhir dikirim pengguna (15045.png), sekarang tersimpan sebagai `PFP_Printer_Static_Background_With_Paper.png` di Library folder `/PFP Printer - Aset APK Baru`.
- Kertas dan lengkungannya sudah menyatu di gambar latar statis. Kertas tidak dibuat sebagai aset bergerak dan tidak dianimasikan.
- Rel kiri dan kanan adalah bagian latar statis. Empat aset dinamis yang disetujui adalah PNG terpisah: crossbar, slider kiri, slider kanan, dan print head.
- Rol horizontal paling atas adalah bagian latar yang tetap diam. Crossbar adalah batang lintang kedua pada `01_crossbar.png`, bukan rol atas. Crossbar harus masuk ke lubang besar yang saling menghadap ke dalam pada slider kiri/kanan dan melewati dua kuping hitam pada printhead. Rakitan crossbar+dua slider bergerak naik-turun mengikuti rel statis; karena jarak rel pada gambar bertambah ke bawah, panjang crossbar harus mengikuti jarak kedua lubang slider pada setiap frame. Printhead bergerak kiri-kanan di sepanjang crossbar. Gunakan peta revisi v2, bukan v1.
- Empat PNG dinamis v4 menggunakan transparansi alpha asli. Jangan membuat ulang atau mengganti aset tanpa permintaan pengguna.
- Video referensi mekanisme adalah rekaman TikTok LIVE `Screenrecorder-2026-12-10-05-44-04-957.mp4` di Library root. Metadata terukur: 720×1600, HEVC sekitar 23,96 fps, durasi 266,51 detik, audio AAC mono 44,1 kHz. Baru metadata dan beberapa cuplikan representatif yang diperiksa; isi penuh audio belum dianalisis dan belum boleh dianggap sebagai efek suara printer.
- APK lama menampilkan label/slot video pendamping dan menyimpan petunjuk status mute pada kode, tetapi paket APK tidak berisi file video atau efek suara (tidak ada MP4/MP3/WAV/M4A). Ada rujukan ke `SystemSound.play`, tetapi itu bukan bukti adanya efek mekanisme printer. Koleksi video pendamping dan suara mekanisme belum tersedia sebagai aset runtime.
- Video pendamping berada di bawah area printer dengan rasio 16:9; video default berulang, berganti saat gift diproses, dan kembali ke default setelah cetak selesai.
- Video dapat dimasukkan dan diatur melalui Pengaturan.
- Suara printhead, proses cetak, dan slider/rel harus natural serta sinkron dengan tahap gerakan. Suara kertas hanya digunakan bila cocok dengan fase cetak yang disepakati; detail file suara masih harus diperiksa.
- Semua metode harus ringan; satu antrean/consumer, satu mesin gambar, satu pengatur waktu animasi, satu pemutar video aktif, dan satu pengelola suara sederhana.
- Setiap tingkatan gift berbayar memiliki dua template; pilih satu secara acak sederhana dan seimbang (50:50) sekali saat pekerjaan dibentuk. Pengulangan pilihan boleh terjadi; tidak perlu sistem anti-pengulangan.
- Konektor LIVE wajib dapat diganti melalui kontrak internal `LiveConnector`; PirateTok hanya adapter aktif pertama dan tipe paketnya tidak boleh masuk ke mesin cetak atau antrean.

**Lokasi aset visual pilihan di Library:**
- `/PFP Printer - Aset APK Baru/PFP_Printer_Static_Background_With_Paper.png` — latar statis resmi 1536 × 1536 piksel.
- `/PFP Printer - Aset APK Baru/01_crossbar.png` — crossbar PNG RGBA 1490 × 54.
- `/PFP Printer - Aset APK Baru/02_slider_left.png` — slider kiri PNG RGBA 252 × 265.
- `/PFP Printer - Aset APK Baru/03_slider_right.png` — slider kanan PNG RGBA 253 × 265.
- `/PFP Printer - Aset APK Baru/04_print_head.png` — print head PNG RGBA 476 × 309, nozzle menghadap ke bawah.
- `/PFP Printer - Aset APK Baru/PFP_Printer_Dynamic_Transparent_v4.zip` — paket empat aset dinamis.
- `/PFP Printer - Aset APK Baru/PFP_Layout_Mapping_Revision_v3_Bundle.zip` — hasil pemetaan yang disetujui: Free/Small v3, Large+ v2, Dedication v2, preview GIF, JSON, dan enam PNG pola individual.
- Folder yang sama berisi preview terpisah `PFP_FreeSmall_T1-T6_Layout_Revision_v3.png/.gif`, `PFP_LargePlus_04-09_Layout_Revision_v2.png`, `PFP_Dedication_10-12_Layout_Revision_v2.png`, `PFP_LargePlus_Dedication_Layout_Revision_v2.gif`, `PFP_NewPaper_Layout_Mapping_Revision_v3.json`, PNG `T1_new_paper_v3.png` sampai `T6_new_paper_v3.png`, dan `README_Pemetaan_Layout_Disetujui.txt`.
- `/Screenrecorder-2026-12-10-05-44-04-957.mp4` — video referensi TikTok LIVE.

**Hal yang masih harus dipastikan; jangan ditebak:**
- GIF mekanisme v2 sudah **disetujui pengguna** pada 31 Desember 2026. Pemasangan crossbar pada kuping hitam printhead dan masuk ke dua lubang slider sudah sesuai; batang memanjang saat rakitan turun agar kedua ujung tetap tersambung. Durasi GIF studi sekitar 2,13 detik (65 frame). Persetujuan ini mengunci hubungan mekanik dan pratinjau gerak v2, bukan angka akhir kecepatan/percepatan atau batas gerak runtime. Kalibrasi performa dilakukan saat APK diuji.
- Proporsi area printer telah terkunci: 50% tinggi area konten aplikasi, lebar hampir penuh mengikuti screenshot. Nilai ini adalah dasar layout responsif; jangan mengubahnya tanpa persetujuan.
- Kebutuhan Dropbox kini dibatasi pada template tata letak dan artwork kartu. Isi paket v2 telah diperiksa; jangan mencari video atau efek suara di Dropbox.
- Sumber event sudah dipilih dan sumber paket telah diperiksa: TikTok LIVE melalui `piratetok_live` 0.2.1. Event gift mengeluarkan `giftId`, `gift.name`, `gift.type`, `gift.diamondCount`, `repeatCount`, `repeatEnd`, dan `groupId`. Source package menghitung `diamondTotal` dengan mengalikan `diamondCount` per unit dan jumlah gift; helper `GiftStreakTracker` menghitung delta combo, bukan deduplikasi permanen. Dokumentasi teknis katalog web player mengidentifikasi `diamond_count` sebagai angka harga gift di gift panel; cocokkan nilai untuk `giftId` yang sama pada uji live sebelum memetakan ke coinPrice internal. Jangan menggunakannya sebagai Diamonds payout creator.
- Jangan bundel Noto hanya karena JSON v2 menyebutkannya. Rekomendasi untuk koreksi pengguna: Roboto Serif Variable untuk nama/Gratitude (uji bobot 650–750 dan grade positif ringan bila masih tipis), Roboto Variable untuk Follow/label kecil (uji bobot 600–700). Keluarga font ini sudah ada di APK lama; ambil dari sumber resmi dan sertakan lisensi saat integrasi. Rekomendasi belum final sampai hasil cetak dinilai. Pertahankan `04_large_spotlight`: 1640×1500, footer390, baseline Follow1436, Gratitude min96; selaraskan `fit` min88 ke 96.
- Integrasi aset dan tes pemilihan acak dari pasangan template yang sudah dipetakan; isi/aturan GiftTierOverrides lama hanya bila terbukti masih diperlukan; uji kecocokan `gift.diamondCount` per unit dengan harga coin panel untuk `giftId` yang sama; selesaikan kuantitas/combo dan deduplikasi. Bila angka cocok, map ke `individualCoinPrice` internal; bila tidak, gunakan tabel katalog lokal berdasarkan giftId tanpa faktor konversi.
- Pemetaan transport sekarang sudah dilakukan di source lokal: decoder PirateTok meneruskan `commonMsgId`, `commonLogId`, gift `giftLogId`, dan `orderId`; WSS/router meneruskan `responseMessageMsgId` dan `pushFrameLogId`. Nama dan cakupan keenam ID dipisah. Kunci kandidat tetap `roomId + common.msgId`, tetapi kelengkapan dan kestabilannya harus dibuktikan pada LIVE Indonesia. `orderId` hanya menghubungkan rangkaian pesan satu pengiriman/combo, bukan menolak seluruh langkah combo. Persistensi daftar ID pesan dan `lastRepeatCount` tetap diperlukan agar reconnect tidak menggandakan cetakan.
- Aturan lama yang sudah ditemukan: antrean memiliki urutan dispatch `priority ASC, sequence ASC`; Free/Like dan gift Small dapat digabung pada lembar kapasitas 4/5/6; gift Large+ diproses sebagai pekerjaan tersendiri; Join/Follow/Share dibatasi satu klaim per pengguna per sesi LIVE dan jenis event; Like diproses melalui pencapaian jumlah Like tertinggi per sesi. Aturan prioritas, FIFO untuk harga sama, dan penyelesaian job aktif tanpa interupsi sudah dikonfirmasi pengguna; jangan tanyakan ulang.
- Cara memilih video untuk gift, waktu perpindahan, perilaku beberapa gift menunggu, dan apakah suara asli video diputar.
- Sumber file efek suara serta kebutuhan tombol senyap/volume.

**Langkah berikutnya:** lanjutkan M1, jangan mengulang keputusan aset/layout, threshold, template, prioritas antrean, atau peta mekanik v2. Perbaikan disconnect saat room lookup dan pemisahan `liveEnded` dari disconnect jaringan sudah masuk ke `main` dan lulus validasi Dart. Prioritas berikutnya: (1) uji payload TikTok LIVE nyata untuk membuktikan `common.msgId` terisi, berbeda pada tiap update combo yang sah, dan sama saat retransmisi; (2) bukti perilaku `groupId` setelah combo berakhir/digunakan ulang serta state saat reconnect; (3) tetapkan kontrak `PrintJob`, profil kartu, serta bagaimana delta combo menjadi kuantitas; (4) desain penyimpanan transaksional yang menulis ID pesan, state combo, dan PrintJob dalam satu commit database, dengan state memori baru dipublikasikan setelah commit berhasil; (5) verifikasi harga Coins per `giftId` melalui katalog unsigned memakai room LIVE nyata, lalu mapping lokal yang divalidasi bila katalog gagal; (6) tutup keputusan video/audio dan hak publikasi aset; (7) siapkan fondasi Flutter/Android dan build dasar setelah dependency siap. Bila belum ada room LIVE sumber uji, jangan mengarang payload atau mengklaim bukti LIVE; lanjutkan pekerjaan source yang aman dan minta satu detail uji hanya ketika benar-benar diperlukan. `commonMsgIdVerified` tetap false dan auto-print tetap nonaktif. Run #7 (`53006721345`) sudah meluluskan formatter, kedua analyzer, dan 18 tes pada source SHA `7936c6da081a993e591157996f512c46c2906725`; jangan mengulang validasi yang sama tanpa perubahan source relevan. M1 tetap aktif, M2 belum dimulai.

**Pemeriksaan branch terakhir:** HEAD `main` `713080bd53913e769002915b44eee89df448fa55`. Source dengan kontrak `liveEnded` diuji pada `7936c6da081a993e591157996f512c46c2906725` melalui Actions run #7 (`53006721345`) dan lulus untuk formatter, analyzer, serta 18 tes. Commit `713080bd...` hanya menyelaraskan README setelah source yang diuji; tidak ada perubahan source sesudah SHA pengujian. `main` belum memiliki UI Flutter, scaffold Android (`android/`), penyimpanan atomik, atau APK baru. HEAD `project-notes` wajib diperiksa langsung setiap chat baru.

## Repository dan branch

- main: khusus source aplikasi, aset runtime yang disetujui, tes, dan konfigurasi build.
- project-notes: berisi enam dokumen aktif (`START_HERE`, `CURRENT_STATE`, `SPEC`, `DECISION_LOG`, `MECHANISM_MAPPING`, `MECHANISM_MAPPING_v2.json`) serta `MECHANISM_MAPPING_v1.json` yang hanya arsip/superseded.
- Branch `main` berisi core Dart M1, adapter LIVE, transport PirateTok lokal yang dipatch, kontrak `liveEnded`, 18 tes lulus pada CI, dan satu workflow pemeriksaan Dart. UI Flutter, scaffold Android, serta penyimpanan atomik belum ada.
- Branch `project-notes` berisi enam dokumen aktif dan satu file `MECHANISM_MAPPING_v1.json` yang usang; file v1 tidak boleh dipakai.
- Branch dan isi repository harus selalu diperiksa ulang pada awal chat; SHA di sini adalah snapshot audit, bukan pengganti pemeriksaan HEAD live.

### Visibilitas dan keamanan

- Pengguna sudah memilih repository tetap **public** pada 31 Desember 2026. Jangan menanyakan ulang atau mengubah pilihan ini tanpa instruksi baru.
- Sebelum memasukkan aset Dropbox, pastikan aset itu boleh dipublikasikan. Jangan unggah kredensial atau file rahasia.
- Jangan commit file keystore, kredensial, password, token, API key, atau signing secret.

## Pembagian sumber

| Sumber | Isi/fungsi |
|---|---|
| GitHub main | Source code baru, aset runtime terpilih, tes, konfigurasi aplikasi dan build |
| GitHub project-notes | START_HERE.md, SPEC.md, CURRENT_STATE.md, DECISION_LOG.md |
| Dropbox | Template tata letak dan artwork master/layer kartu saja; bukan sumber video atau efek suara |

Aplikasi tidak boleh bergantung pada Dropbox saat runtime. Aset yang telah diverifikasi dan diizinkan untuk dimasukkan ke repository dibundel sebagai aset aplikasi. Dropbox bukan tempat catatan kesinambungan.

## Status aset Dropbox

Dropbox hanya diperlukan sebagai sumber template tata letak dan artwork kartu, sesuai arahan pengguna. Video pendamping maupun efek suara tidak perlu dicari atau diunduh dari Dropbox.

Paket `PFP_Printer_Visual_Motion_Assets_v2.zip` telah diunggah pengguna ke percakapan dan diperiksa langsung. Isinya yang relevan:
- `assets/layout/PFP_Printer_Approved_Free_Small_Layout_Templates_v1.png` — lembar enam susunan kartu Free/Small, ukuran 900 × 5994 piksel. Ini adalah acuan tata letak beberapa kartu di atas kertas, bukan latar printer runtime.
- `PFP_Printer_Artwork_Master_v1.2.zip` — master visual yang ditandai disetujui, memuat 12 master SVG, 12 PNG transparan, 12 WebP runtime, 12 layout JSON, manifest, dan preview.
- `runtime_extracted/cards/layout/` — 12 file layout JSON.
- `runtime_extracted/cards/art_layers/` — 12 file WebP transparan: 9 profil kartu dan 3 dedication.
- Dimensi artboard/layout: Free/Small 1200 × 1200; Large/Very Large/Super dan tiga dedication memakai area layout 1640 × 1390. Lapisan WebP transparan dedication terpisah berukuran 480 × 350 (Large dan Very Large) serta 640 × 370 (Super). Jangan menyamakan ukuran lapisan dekorasi dengan artboard layout.
- Semua 32 entri checksum pada paket runtime lulus. Dua belas layout JSON dan 12 WebP runtime cocok byte-per-byte dengan salinan di master artwork v1.2.
- Enam layout multi-kartu pada lembar Free/Small menampilkan kapasitas 4, 4, 5, 5, 6, dan 6 kartu utama.

**Jangan gunakan bagian lama di dalam ZIP v2:** latar 720 × 800 dan empat komponen gerak lama telah digantikan oleh latar resmi 15045.png dan empat PNG dinamis v4 yang tersimpan di Library; arsip artwork referensi lama juga bukan sumber runtime utama. Arsip v1 yang ditandai superseded tetap dilarang dipakai.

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
- Perlakuan kuantitas gift/combo sebagai job atau isi lembar cetak masih perlu diselesaikan.
- Kontrak konektor yang dapat diganti sudah ditetapkan: PirateTok 0.2.1 menjadi adapter pertama, sedangkan queue/mesin cetak hanya menerima event internal. Source tepat v0.2.1 telah diperiksa; decoder membuang identitas pesan dari protobuf sebelum callback. `GiftStreakTracker` hanya menyimpan `groupId`/`repeatCount` di memori, bukan deduplikasi permanen. Manifest testdata publik juga memperlihatkan `groupId = 0` pada beberapa gift non-combo yang berbeda; karena itu groupId tidak boleh menjadi kunci anti-duplikat universal.
- Kapasitas antrean dan kebijakan saat antrean penuh.

Konsekuensi prioritas Free: bila gift berbayar terus masuk dan antreannya tidak pernah kosong, job Free dapat tertunda. Sebelum M3, selesaikan keputusan material yang masih terbuka dan jangan menyisipkan default tersembunyi ke perilaku produksi.

## Roadmap resmi dan status saat ini

Pengguna telah menyetujui roadmap berikut pada 31 Desember 2026: **M1 → M2 → M3 → M4 → M5 → M6**. Pembagian ini adalah keputusan resmi, bukan lagi usulan. Semua chat wajib mengikuti urutan dan batas kerja dalam SPEC.md.

| Milestone | Tugas utama dan batasnya | Status |
|---|---|---|
| M1 — Kunci kebutuhan dan fondasi aplikasi | Periksa aset gambar; kunci aturan gift, video, suara, sumber event dan bentuk data; siapkan fondasi Flutter. | IN PROGRESS; aset/layout dan peta mekanik v2 disetujui. Core Dart, adapter LIVE, PirateTok lokal, perbaikan lifecycle, kontrak `liveEnded`, workflow validasi, formatter, kedua analyzer, dan 18 tes sudah lulus pada Actions run #7 di source SHA `7936c6da081a993e591157996f512c46c2906725`. Verifikasi payload LIVE, harga Coins, penyimpanan atomik, batas PrintJob/combo, keputusan media, hak publikasi aset, dan scaffold Flutter/Android masih terbuka |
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

Lanjutkan M1 di repository dan branch yang sama; jangan membuat repository baru dan jangan mengulang uji koneksi APK lama.

1. **Tutup temuan audit statis sebelum tes/build.** Perbaiki pembatalan koneksi saat pencarian room masih berjalan, teruskan sinyal akhir LIVE ke kontrak internal, dan rancang retensi ID serta identitas combo agar penggunaan ulang `groupId` tidak ditebak. Refactor pemrosesan agar perubahan ID/combo dapat disimpan bersama PrintJob dalam satu transaksi tanpa lebih dulu mengubah state memori yang tidak bisa dibatalkan.
2. **Verifikasi payload LIVE nyata.** Uji apakah `common.msgId` selalu terisi, berbeda pada setiap update combo sah, dan tetap sama ketika pesan yang sama dikirim ulang. Uji juga `groupId` saat combo berakhir/dipakai ulang dan perilaku reconnect. Sampai terbukti, `commonMsgIdVerified` wajib false dan auto-print tidak boleh aktif.
3. **Tetapkan kontrak PrintJob dan penyimpanan permanen.** Kunci bagaimana delta combo menjadi jumlah kartu/job, identitas job, profil kartu, dan transaksi atomik yang mencakup ID pesan, state combo, serta job yang dibuat. Reconnect/restart tidak boleh menggandakan cetakan.
4. **Verifikasi harga Coins.** Coba katalog TikTok tanpa tanda tangan dengan `room_id` yang nyata; cocokkan `giftId` dan nilai per unit dengan harga gift panel. Jika katalog gagal, gunakan mapping lokal yang tervalidasi. Jangan gunakan layanan signing berbayar. `diamondCount` tetap nilai mentah sampai kecocokan terbukti.
5. **Tutup keputusan media dan aset.** Selesaikan pemilihan video, waktu pergantian, perilaku antrean, audio video, sumber suara mekanisme, dan hak publikasi aset yang akan masuk repository public.
6. **Siapkan Flutter/Android dan jalur verifikasi.** Tool lokal sesi ini tidak menemukan Flutter, Dart, atau ADB; karena itu gunakan formatter/analyzer/tes melalui jalur yang tersedia setelah preflight source dan workflow lengkap. Jangan membuat APK sebelum scaffold dan pemeriksaan source siap.

Transport LIVE sekarang sudah menyampaikan enam ID terpisah ke model internal, tetapi kestabilan ID pada LIVE belum dibuktikan. Snapshot pemroses belum tersimpan ke database dan belum terhubung atomik dengan PrintJob. Fondasi ini belum boleh mengirim perintah cetak otomatis. M1 belum selesai; M2 belum dimulai.

## Status pengujian dan deliverable

- Source/workflow dengan kontrak `liveEnded` yang diuji berada pada commit `7936c6da081a993e591157996f512c46c2906725` (Actions run #7 lulus); HEAD `main` saat checkpoint 1 Januari 2027 adalah `713080bd53913e769002915b44eee89df448fa55`, setelah README diperbarui. Tidak ada perubahan source sesudah SHA pengujian. Belum ada UI Flutter, folder `android/`, penyimpanan permanen, atau APK dalam tree.
- Struktur tree awal berisi 46 entri; setelah perbaikan, tes, workflow, dan README ditambahkan, tree berisi 51 entri. Import/path yang diperiksa cocok dengan file yang ada; tidak ditemukan import lokal yang menunjuk ke file hilang.
- Root `pubspec.yaml` menetapkan Dart SDK `>=3.0.0 <4.0.0`, dependency PirateTok melalui path lokal, dan `test: ^1.24.0`. Package PirateTok menetapkan SDK `^3.0.0`, versi 0.2.1, tanpa dependency runtime eksternal. Root belum memiliki `pubspec.lock`.
- Tes: 18 kasus (16 root: 11 pemroses gift, 3 adapter payload, 2 lifecycle konektor PFP; 2 vendor: 1 decoder/router protobuf dan 1 lifecycle client) lulus pada run #7: 16 tes root dan 2 tes vendor. Formatter 12 file, analyzer root, dan analyzer vendor juga lulus. Bukti lifecycle memakai fake client; bukan pengujian WSS atau payload TikTok LIVE nyata.
- Celah lifecycle tersebut sudah diperbaiki pada `01c92b4c14ec8d83d1a39b56eb54c7be5a865e11`: sinyal stop dibuat sebelum room lookup; disconnect sebelum hasil lookup mencegah WSS/reconnect dimulai dan memancarkan status disconnected. Batasnya: request HTTP checkOnline yang sedang berlangsung tidak dibatalkan paksa; koneksi berhenti melanjutkan setelah lookup resolve atau timeout.
- Kontrak `LiveConnector` kini menyediakan `Stream<String> liveEnded` yang berbeda dari `connectionStates`. `TikTokLiveConnector` meneruskan room ID dari `EventType.liveEnded` dan meminta client menghentikan reconnect loop. Disconnect jaringan biasa tidak mengirim event akhir sesi. Tes fake client membuktikan kedua jalur ini terpisah; event nyata tetap perlu diverifikasi LIVE. `GiftEventProcessor` masih menyimpan kunci pesan dan combo-final tanpa retensi/kompaksi; penggunaan ulang kombinasi room + pengirim + gift + `groupId` dalam sesi yang sama belum dibuktikan.
- `GiftEventProcessor.process()` mengubah state memori sebelum ada transaksi penyimpanan. Integrasi database tidak boleh sekadar menyimpan snapshot setelah pemanggilan ini; bila commit database gagal, state memori dapat menolak ulang event yang belum pernah tersimpan beserta PrintJob-nya.
- Build environment lokal sesi ini memiliki Java 21.0.12.1, tetapi `dart`, `flutter`, dan `adb` tidak ditemukan; `ANDROID_HOME` dan `ANDROID_SDK_ROOT` kosong. Verifikasi Dart dilakukan melalui Actions, bukan lokal. Belum ada build Android/APK.
- Workflow `.github/workflows/dart-core-validation.yml` aktif dengan satu trigger push terfilter path pada `main`, satu job, permission `contents: read`, serta action dipatok SHA. Run #7 (`53006721345`) sukses pada source SHA `7936c6da081a993e591157996f512c46c2906725`: formatter 12 file tanpa perubahan, analyzer root/vendor tanpa masalah, 16 tes root dan 2 tes vendor lulus. Run #1–#5 berhenti pada formatter sehingga analyzer/tes dilewati; masalah tersebut telah diperbaiki. Workflow hanya memvalidasi Dart dan tidak membangun APK. Tidak ada APK uji/final.
- Lifecycle core Dart terbukti melalui formatter, analyzer, dan 18 tes CI. Ini bukan bukti koneksi LIVE nyata. Kelengkapan/stabilitas `commonMsgId`, retransmisi, update combo, penggunaan ulang `groupId`, reconnect jaringan, dan harga Coins tetap belum terbukti. `commonMsgIdVerified` wajib false.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.