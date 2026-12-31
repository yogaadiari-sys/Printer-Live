# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 31 Desember 2026. Jika status berubah, perbarui bagian ini; jangan menambahkan snapshot audit baru di bawah dokumen. Riwayat keputusan penting berada di DECISION_LOG.md.

## Status singkat dan titik sambung wajib untuk chat berikutnya

Bagian ini adalah ringkasan cepat agar chat baru langsung melanjutkan dari keputusan terbaru.

**Terakhir diselaraskan:** 31 Desember 2026.

**Posisi pekerjaan:**
- Milestone aktif: **M1 — kunci kebutuhan dan siapkan fondasi aplikasi**.
- Status: **IN PROGRESS, belum selesai**. Latar statis dan empat aset dinamis resmi sudah dipilih. Paket Dropbox v2 sudah diperiksa: 12 layout JSON, 12 WebP artwork runtime, dan lembar susunan Free/Small tersedia. APK aplikasi lama sudah diaudit sebagian; struktur tier, event ternormalisasi, antrean, dan perilaku Free/Like ditemukan. Pengguna menetapkan nilai bawaan threshold: Gift Kecil 1–49, Gift Besar 50–299, Gift Sangat Besar 300–499, dan Gift Super Besar 500+ koin; nilai tersebut harus dapat diedit sendiri melalui Pengaturan dan disimpan di perangkat. Pasangan dua ID template utama untuk setiap tier sudah dipetakan dari metadata 12 layout dan dicocokkan dengan artwork APK lama. Metadata layout v2 mengubah font ke Noto, tetapi pengguna menjelaskan Noto sebelumnya diganti karena terlalu tipis ketika dicetak. APK lama memakai Roboto Serif Variable (normal + italic) dan Roboto Variable; ini menjadi rekomendasi font baseline dengan bobot lebih tebal, belum dikunci. Source PirateTok v0.2.1 sudah diaudit sampai decoder protobuf: event mengeluarkan `giftId`, `diamondCount` per-unit, `repeatCount`, `repeatEnd`, dan `groupId`, tetapi decoder membuang `common.msgId`, `logId`, serta `orderId` sebelum event diberikan ke aplikasi. Schema sumber memiliki kandidat identitas pesan, tetapi perlu patch kecil pada adapter dan verifikasi LIVE sebelum dipakai untuk deduplikasi. `groupId` tidak boleh dipakai sebagai ID pesan karena rekaman uji publik memperlihatkan nilai 0 pada beberapa gift non-combo yang berbeda. Harga coin juga belum final: PirateTok tidak memiliki fungsi katalog, tetapi ada jalur endpoint TikTok `webcast/gift/list/` yang dapat dicoba tanpa tanda tangan terlebih dahulu; bila gagal/kosong perlu mapping lokal tervalidasi. Kecocokan `giftId` dan `diamondCount` dengan harga Coins panel/katalog tetap harus dibuktikan pada LIVE yang digunakan. Kuantitas/combo, beberapa keputusan video/audio, kontrak data final, dan fondasi Flutter masih belum selesai. Aturan prioritas antrean kini sudah dipastikan pengguna: job gift berbayar diurutkan berdasarkan harga satu gift dari tertinggi ke terendah; job Free menunggu sampai tidak ada job gift berbayar yang tersisa menunggu. Pengguna juga telah menetapkan pilihan acak sederhana 50:50 dari dua template per tier dan arsitektur konektor LIVE yang dapat diganti melalui adapter internal; keduanya tidak memerlukan sistem berat.
- Branch `main` masih hanya berisi `.gitignore`; belum ada source aplikasi, tes, workflow aplikasi, atau APK hasil pembangunan ulang.
- Audit ulang source upstream tepat tag `piratetok_live v0.2.1` mengonfirmasi bahwa `common.msgId`, `common.logId`, gift-level `logId`, dan `orderId` tidak sampai ke callback. Selain itu, `WebcastResponse.messages[].msgId` dibaca lalu dibuang sebelum router, sementara `WebcastPushFrame.logId` hanya dipakai untuk ACK. Rincian dan batas tiap ID dicatat pada SPEC.md bagian 13.1 serta DECISION_LOG.md bagian AF. Kestabilan `roomId + common.msgId` belum diuji pada LIVE nyata.
- Percobaan katalog `webcast/gift/list/` tanpa tanda tangan belum dijalankan karena tidak ada `room_id`/username LIVE sumber uji yang diberikan. Source pihak ketiga yang diperiksa menunjukkan perbedaan antara implementasi unsigned-first pada commit lama dan dokumentasi yang menyebut signing wajib; jangan menganggap endpoint unsigned pasti berhasil.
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
- Identitas pesan transport sudah ditemukan pada schema sumber: `WebcastGiftMessage.common` field 1 berisi `CommonMessageData.msgId` field 2; pesan gift juga memiliki `logId` field 16 dan `orderId` field 28. PirateTok 0.2.1 tidak meneruskan tiga data itu ke map `TikTokEvent`, jadi adapter harus mengeksposekannya sebelum deduplikasi. Kandidat kunci utama adalah `roomId + common.msgId`, tetapi harus diverifikasi pada LIVE Indonesia. `orderId` hanya untuk menghubungkan rangkaian pesan satu pengiriman/combo, bukan untuk menolak seluruh langkah combo. Persistensi daftar ID pesan dan `lastRepeatCount` diperlukan agar reconnect tidak menggandakan cetakan.
- Aturan lama yang sudah ditemukan: antrean memiliki urutan dispatch `priority ASC, sequence ASC`; Free/Like dan gift Small dapat digabung pada lembar kapasitas 4/5/6; gift Large+ diproses sebagai pekerjaan tersendiri; Join/Follow/Share dibatasi satu klaim per pengguna per sesi LIVE dan jenis event; Like diproses melalui pencapaian jumlah Like tertinggi per sesi. Aturan prioritas, FIFO untuk harga sama, dan penyelesaian job aktif tanpa interupsi sudah dikonfirmasi pengguna; jangan tanyakan ulang.
- Cara memilih video untuk gift, waktu perpindahan, perilaku beberapa gift menunggu, dan apakah suara asli video diputar.
- Sumber file efek suara serta kebutuhan tombol senyap/volume.

**Langkah berikutnya:** lanjutkan gerbang M1 yang masih terbuka tanpa mengulang keputusan layout, threshold, template, dan pose standby. Pemetaan mekanisme v2 telah disetujui pengguna; gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json` dan jangan mengulang pemetaan sambungan. Langkah langsung berikutnya adalah menuntaskan gerbang M1 yang masih terbuka: (1) verifikasi payload LIVE nyata, stabilitas ID pesan, harga coin per gift, delta combo dan deduplikasi; (2) kunci keputusan video pendamping/audio atau catat penundaan dengan persetujuan pengguna; (3) tetapkan kontrak data `NormalizedLiveEvent`, `PrintJob`, dan profil kartu; (4) pastikan hak publikasi aset yang akan masuk ke repo public; lalu (5) buat fondasi Flutter/Android dan buktikan build lokal berhasil tanpa GitHub Actions. Jangan mulai M2 sebelum hasil M1 terpenuhi. Di M2, integrasikan latar dan empat aset ke satu scene Canvas 2D berdasarkan peta v2, kemudian kalibrasi gerak di APK. Untuk font, gunakan Roboto Serif Variable + Roboto Variable sebagai kandidat, bukan Noto, dengan bobot awal yang masih perlu diuji. Pertahankan geometri `04_large_spotlight` 1640×1500, footer390, baseline Follow1436, Gratitude min96. PirateTok hanya berada di adapter `TikTokLiveConnector`; queue dan mesin cetak tetap platform-netral. Jangan mulai M2 sebelum gerbang M1 terpenuhi.

**Pemeriksaan branch:** HEAD `main` terakhir diverifikasi sebagai `4f5b6a246493b884a39a4ebfafa0b1d965af026d` dan masih hanya berisi `.gitignore`. HEAD `project-notes` harus selalu diperiksa langsung dari GitHub saat chat dimulai.

## Repository dan branch

- main: khusus source aplikasi, aset runtime yang disetujui, tes, dan konfigurasi build.
- project-notes: khusus empat dokumen kesinambungan.
- Branch main berisi hanya .gitignore dasar; belum ada aplikasi atau workflow.
- Branch project-notes berisi empat dokumen dan .gitignore yang diwarisi dari commit dasar.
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
| M1 — Kunci kebutuhan dan fondasi aplikasi | Periksa aset gambar; kunci aturan gift, video, suara, sumber event dan bentuk data; siapkan fondasi Flutter. | IN PROGRESS; aset/layout dan peta mekanik v2 sudah disetujui. Audit payload LIVE, coin, deduplikasi/combo, keputusan media, kontrak data, hak publikasi aset, dan fondasi Flutter masih perlu diselesaikan |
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

Lanjutkan M1 sebagai satu rangkaian kerja yang koheren:

1. Free/Small T1–T6 v3 sudah direvisi lebih besar untuk seluruh pola 4/5/6 kartu dengan faktor +11.7% sampai +17.0% per pola; seluruh bingkai terverifikasi tetap di dalam zona aman dan jarak relatif sumber dipertahankan. File: `PFP_FreeSmall_T1-T6_Layout_Revision_v3.png`, GIF v3, JSON v3, serta bundle `PFP_Layout_Mapping_Revision_v3_Bundle.zip`. **Pengguna sudah menyetujui v3; jangan meminta penilaian atau persetujuan ulang dan jangan mengubah ukuran, rasio, susunan, jarak, maupun posisi.** Gift Besar+ 04–09 v2 dan Dedication 10–12 v2 juga sudah disetujui dan dibekukan. Peta mekanik empat aset v2 juga sudah disetujui; jangan ulangi pekerjaan visual tersebut.
2. Paket layout/artwork v2 yang sama juga tersedia di Library root dan digunakan sebagai sumber layout yang disetujui. Jangan ulang audit arsip. Gunakan 12 layout JSON dan 12 WebP artwork master v1.2; jangan gunakan latar lama 720×800 sebagai runtime background dan jangan gunakan empat komponen gerak lama dalam paket.
3. Metadata video LIVE sudah diverifikasi (720×1600 HEVC, sekitar 23,96 fps, 266,51 detik, AAC mono 44,1 kHz). Pemeriksaan lanjutan mengambil cuplikan dari berbagai titik sepanjang rekaman, termasuk bagian atas dan bawah lintasan. Belum seluruh video ditinjau dan sumber isi audionya belum dikenal. Video ini hanya acuan mekanisme/perspektif, bukan video pendamping 16:9.
4. Pemetaan mekanik visual empat aset **sudah selesai dan disetujui pengguna**. Gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`, bukan peta v1. Standby: rakitan crossbar-slider di posisi parkir atas, printhead di tengah sepanjang crossbar, lampu mati. Crossbar terpasang pada dua kuping hitam printhead dan kedua ujungnya masuk ke lubang besar slider. Saat turun, panjang crossbar mengikuti pelebaran jarak antarlubang agar sambungan tetap utuh. GIF v2 (65 frame, sekitar 2,13 detik per putaran) adalah studi visual yang disetujui, bukan angka kecepatan/percepatan final runtime. Integrasi ke satu Canvas 2D renderer dan kalibrasi performa dilakukan di M2. Kertas tidak bergerak; kartu harus mengikuti permukaan serta lengkungannya.
5. Terapkan ukuran area visual printer 50% dari tinggi area konten APK dan pertahankan lebar hampir penuh seperti screenshot; ukur responsif, bukan dengan pixel tetap.
6. Threshold, pasangan template, random 50:50, dedication, dan seluruh aturan prioritas antrean sudah ditetapkan. Jangan ulangi pemetaan tersebut. Coba ambil katalog langsung dari endpoint TikTok `webcast/gift/list/` tanpa tanda tangan melalui adapter dengan `room_id`; implementasi konektor lain mencoba jalur unsigned lebih dahulu karena dapat berhasil untuk banyak klien. Jika ditolak/kosong, gunakan mapping lokal `giftId → coinPrice` tervalidasi, jangan bergantung pada sign-server berbayar/API pihak ketiga. Dalam kedua jalur, cocokkan `giftId` dan `diamondCount` per-unit dengan harga Coins gift yang sama sebelum memetakannya ke `individualCoinPrice`. Patch adapter agar meneruskan `common.msgId`, `logId`, dan `orderId`; uji `roomId + common.msgId` sebagai kunci pesan, lalu deduplikasi sebelum delta combo. Simpan kemajuan streak dan ID pesan agar reconnect tidak menggandakan job. Uji kuantitas/combo, event ulang, dan payload invalid. Kunci keputusan media yang masih material. Pertahankan geometri khusus `04_large_spotlight` 1640×1500/footer390/follow baseline1436.
7. Tetapkan kontrak data internal `NormalizedLiveEvent`, `PrintJob`, dan profil kartu; pastikan izin publikasi aset untuk repository public; lalu buat fondasi Flutter/Android dan buktikan build lokal tanpa GitHub Actions. Pemeriksaan ulang lingkungan kerja pada 31 Desember 2026: Java 21 tersedia; Flutter, Dart, dan ADB tidak ditemukan; `ANDROID_HOME` dan `ANDROID_SDK_ROOT` kosong; DNS `pub.dev` gagal di lingkungan ini. Karena itu build lokal dan uji WSS tidak dapat dilakukan dari lingkungan sesi ini. Jangan beralih ke GitHub Actions; verifikasi ulang ketersediaan alat pada lingkungan lokal yang akan dipakai sebelum menentukan langkah build.

M1 belum selesai sampai aset, kebutuhan bisnis/media, kontrak data, dan fondasi aplikasi sudah diverifikasi. Jangan mulai M2 hanya karena aset visual sudah dipilih.

## Status pengujian dan deliverable

- Source aplikasi: belum ada. Java 21 tersedia, tetapi Flutter, Dart, ADB, dan Android SDK tidak tersedia/terdeteksi di lingkungan sesi ini; `ANDROID_HOME` dan `ANDROID_SDK_ROOT` kosong serta DNS `pub.dev` gagal. Belum ada build lokal.
- Formatter/analyzer/unit test: belum dapat dijalankan karena source belum ada.
- Workflow GitHub Actions aplikasi: belum dibuat dan tidak dijalankan untuk dokumentasi.
- APK uji proyek baru: belum ada.
- APK final proyek baru: belum ada.
- Tidak ada hasil visual proyek baru yang sudah diterima pengguna.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- APK uji/final yang benar-benar tersedia dan sudah diverifikasi;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.