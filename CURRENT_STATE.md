# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 31 Desember 2026. Jika status berubah, perbarui bagian ini; jangan menambahkan snapshot audit baru di bawah dokumen. Riwayat keputusan penting berada di DECISION_LOG.md.

## Status singkat dan titik sambung wajib untuk chat berikutnya

Bagian ini adalah ringkasan cepat agar chat baru langsung melanjutkan dari keputusan terbaru.

**Terakhir diselaraskan:** 31 Desember 2026.

**Posisi pekerjaan:**
- Milestone aktif: **M1 — kunci kebutuhan dan siapkan fondasi aplikasi**.
- Status: **IN PROGRESS, belum selesai**. Latar statis dan empat aset dinamis resmi sudah dipilih. Paket Dropbox v2 kini sudah diunggah ke chat dan isinya diperiksa: 12 template artwork, 12 file layout JSON, dan lembar susunan Free/Small tersedia. Aturan gift/event, sebagian ketentuan video/audio, kontrak data, dan fondasi Flutter masih belum selesai.
- Branch `main` masih hanya berisi `.gitignore`; belum ada source aplikasi, tes, workflow aplikasi, atau APK baru.
- Latar statis dan empat aset gerak resmi masih tersimpan di Library; paket artwork/layout v2 sudah tersedia di percakapan ini. Belum ada aset yang dimasukkan ke repository aplikasi.
- Tidak ada hasil integrasi gerakan yang sudah diuji di APK.

**Keputusan yang sudah disetujui; jangan ditanyakan ulang:**
- Repository tetap public.
- Semua chat memakai Bahasa Indonesia sederhana; istilah teknis harus dijelaskan dengan bahasa sehari-hari.
- Roadmap resmi adalah M1 → M2 → M3 → M4 → M5 → M6.
- Kode baru dibangun dari nol, tetapi tampilan dan proporsi aplikasi lama dipertahankan.
- Penilaian visual oleh pengguna dilakukan melalui APK yang bisa dipasang di HP.
- Screenshot menunjukkan panel printer hampir selebar area aplikasi. Makna angka 50% yang dimaksud pengguna masih perlu dikonfirmasi; jangan menerapkan lebar panel 50%.
- Gambar latar resmi adalah file yang terakhir dikirim pengguna (15045.png), sekarang tersimpan sebagai `PFP_Printer_Static_Background_With_Paper.png` di Library folder `/PFP Printer - Aset APK Baru`.
- Kertas dan lengkungannya sudah menyatu di gambar latar statis. Kertas tidak dibuat sebagai aset bergerak dan tidak dianimasikan.
- Rel kiri dan kanan adalah bagian latar statis. Empat aset dinamis yang disetujui adalah PNG terpisah: crossbar, slider kiri, slider kanan, dan print head.
- Crossbar bergerak bersama dua slider sebagai satu rakitan sepanjang rel statis; print head bergerak kiri-kanan di atas crossbar. Slider adalah dudukan/bantalan yang meluncur pada rel statis, bukan penjepit crossbar.
- Empat PNG dinamis v4 menggunakan transparansi alpha asli. Jangan membuat ulang atau mengganti aset tanpa permintaan pengguna.
- Video referensi utama adalah rekaman TikTok LIVE `Screenrecorder-2026-12-10-05-44-04-957.mp4` di Library root, durasi sekitar 4 menit 26 detik.
- Video pendamping berada di bawah area printer dengan rasio 16:9; video default berulang, berganti saat gift diproses, dan kembali ke default setelah cetak selesai.
- Video dapat dimasukkan dan diatur melalui Pengaturan.
- Suara printhead, proses cetak, dan slider/rel harus natural serta sinkron dengan tahap gerakan. Suara kertas hanya digunakan bila cocok dengan fase cetak yang disepakati; detail file suara masih harus diperiksa.
- Semua metode harus ringan; satu antrean/consumer, satu mesin gambar, satu pengatur waktu animasi, satu pemutar video aktif, dan satu pengelola suara sederhana.

**Lokasi aset visual pilihan di Library:**
- `/PFP Printer - Aset APK Baru/PFP_Printer_Static_Background_With_Paper.png` — latar statis resmi 1536 × 1536 piksel.
- `/PFP Printer - Aset APK Baru/01_crossbar.png` — crossbar terpisah.
- `/PFP Printer - Aset APK Baru/02_slider_left.png` — slider kiri.
- `/PFP Printer - Aset APK Baru/03_slider_right.png` — slider kanan.
- `/PFP Printer - Aset APK Baru/04_print_head.png` — print head menghadap ke bawah.
- `/PFP Printer - Aset APK Baru/PFP_Printer_Dynamic_Transparent_v4.zip` — paket empat aset dinamis.
- `/Screenrecorder-2026-12-10-05-44-04-957.mp4` — video referensi TikTok LIVE.

**Hal yang masih harus dipastikan; jangan ditebak:**
- Makna angka 50% untuk area layar printer belum terkunci. Screenshot menunjukkan panel printer hampir selebar layar; konfirmasi bagian yang dimaksud sebelum menetapkan ukuran.
- Kebutuhan Dropbox kini dibatasi pada template tata letak dan artwork kartu. Isi paket v2 telah diperiksa; jangan mencari video atau efek suara di Dropbox.
- Sumber/platform gift dan bentuk data event.
- Nilai coin, threshold, mapping gift ke kartu, kuantitas, dasar pembanding prioritas, pemecah seri, dan perlakuan job yang sedang dicetak.
- Cara memilih video untuk gift, waktu perpindahan, perilaku beberapa gift menunggu, dan apakah suara asli video diputar.
- Sumber file efek suara serta kebutuhan tombol senyap/volume.

**Langkah berikutnya:** lanjutkan M1 dengan memasukkan 12 layout JSON dan 12 WebP artwork dari master v1.2 bersama latar resmi dan empat PNG dinamis v4 ke source aplikasi setelah struktur Flutter tersedia. Jangan memakai latar 720×800, empat komponen gerak lama, atau arsip artwork referensi lama yang ikut di dalam ZIP v2. Selesaikan keputusan M1 yang masih terbuka, termasuk arti angka 50%, sumber/platform event, aturan coin/prioritas, dan keputusan media. Jangan membuat aset baru dan jangan mulai M2 sebelum gerbang M1 terpenuhi.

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

Listing folder /PFP Printer Project pernah berhasil dibaca pada audit 31 Desember 2026. Metadata yang ditemukan:

- PFP_Printer_Visual_Motion_Assets_v2.zip — 33,237,434 byte; kandidat paket yang harus diperiksa.
- PFP_Printer_Visual_Motion_Assets_v1_SUPERSEDED_DO_NOT_USE.zip — 33,121,751 byte; jangan digunakan.
- 14095.jpg, 13899.webp, dan 13470.mp4 — tercatat tersedia.
- Screenrecorder-2026-12-23-01-57-30-293.mp4 — tercatat tersedia.
- 11021.mp4 terdiri dari part00 sampai part04 dan 11021.mp4.parts-manifest.json.

**Hasil pemeriksaan paket v2 yang diunggah ke chat:**

- `assets/layout/PFP_Printer_Approved_Free_Small_Layout_Templates_v1.png` — lembar visual enam susunan Free/Small (900 × 5994 px). Catatan paket menyebut band di bawah curl sudah dikoreksi pada v2; gunakan hanya sebagai acuan susunan, bukan latar printer runtime.
- `PFP_Printer_Artwork_Master_v1.2.zip` — master artwork yang ditandai telah disetujui secara visual; berisi 12 SVG master, 12 layout JSON, 12 PNG transparan, 12 WebP runtime, manifest, dan checksum.
- `runtime_extracted/cards/layout/` — 12 layout JSON; `runtime_extracted/cards/art_layers/` — 12 WebP transparan (9 profile + 3 dedication). Dimensi: profile Free/Small 1200 × 1200; Gift Large+ 1640 × 1390; dedication 480 × 350 atau 640 × 370.
- Semua 32 checksum pada paket runtime lulus; 12 WebP dan 12 JSON runtime cocok byte-per-byte dengan salinan di master artwork v1.2.
- `PFP-Print-Lab-Master-Artwork-Reference.zip` adalah arsip referensi lama; jangan gunakan sebagai sumber runtime utama.
- Paket juga memuat latar 720 × 800 dan empat aset gerak lama. Jangan gunakan karena sudah digantikan oleh latar resmi 15045.png dan komponen dinamis v4 dari Library.

Dropbox tidak diperlukan untuk video atau suara, sesuai arahan pengguna. Arsip v1 yang ditandai superseded tetap dilarang dipakai.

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
- Kecepatan sapuan SCAN Run #63/64 adalah acuan kalibrasi speed saja; lintasan/geometri lama tidak otomatis dipakai.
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

**Ukuran area printer:** screenshot yang diperiksa menunjukkan panel printer hampir selebar area aplikasi. Angka 50% yang disebut pengguna belum dapat dipastikan merujuk ke bagian mana. Jangan menetapkan panel selebar 50% sebelum dikonfirmasi.

## Status bisnis gift dan antrean

**Sudah ditetapkan pengguna:**
- Gift yang lebih besar harus diprioritaskan daripada gift yang lebih kecil selama masih menunggu.
- Semua job menggunakan satu queue dan satu consumer.
- Event duplikat tidak boleh menghasilkan cetakan ganda.

**Belum final dan tidak boleh ditebak:**
- Dasar comparator untuk “gift lebih besar”: coin per unit, total coin event/kuantitas, kelas katalog, atau pemetaan lain.
- Nilai threshold coin dan mapping gift ke profil/kelas cetak.
- Perhitungan coin per gift/per unit/per event/akumulasi.
- Perlakuan kuantitas gift dalam satu event.
- Platform dan kontrak event final.
- FIFO untuk prioritas sama — masih usulan, belum disetujui.
- Tidak memotong job aktif — masih usulan teknis, belum disetujui.
- Kapasitas antrean dan kebijakan saat antrean penuh.

Sebelum M3, verifikasi kontrak sumber event/katalog dan minta konfirmasi untuk keputusan material yang tetap ambigu. Jangan menyisipkan default tersembunyi ke perilaku produksi.

## Roadmap resmi dan status saat ini

Pengguna telah menyetujui roadmap berikut pada 31 Desember 2026: **M1 → M2 → M3 → M4 → M5 → M6**. Pembagian ini adalah keputusan resmi, bukan lagi usulan. Semua chat wajib mengikuti urutan dan batas kerja dalam SPEC.md.

| Milestone | Tugas utama dan batasnya | Status |
|---|---|---|
| M1 — Kunci kebutuhan dan fondasi aplikasi | Periksa aset gambar/video/audio; kunci aturan gift, video, suara, sumber event, dan bentuk data; siapkan fondasi Flutter. | IN PROGRESS; aset visual utama sudah dipilih, gerbang M1 dan fondasi aplikasi belum selesai |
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

1. Periksa ulang file Library yang sudah dipilih, terutama latar statis 15045.png yang sekarang menjadi latar resmi dan empat PNG transparan v4. Jangan memakai versi draft visual lama atau membuat gambar baru tanpa permintaan pengguna.
2. Buka paket aset Dropbox v2 secara terarah. Identifikasi master artwork, seluruh template kartu, file suara, dimensi, susunan layer, serta hubungan aset-ke-kartu. Jangan gunakan paket v1 yang sudah ditandai superseded.
3. Tinjau video LIVE berdurasi sekitar 4:26 di Library sebagai acuan mekanisme dan perspektif. Jangan menyamakan video acuan printer ini dengan video pendamping 16:9 yang akan diputar di aplikasi.
4. Cocokkan geometri empat komponen dinamis dengan latar statis: rel kiri-kanan tetap di latar; crossbar dan kedua slider meluncur bersama; print head bergerak kiri-kanan pada crossbar. Kertas tidak bergerak; kartu harus mengikuti permukaan serta lengkungannya.
5. Konfirmasikan bagian mana yang dimaksud pengguna dengan ukuran 50% sebelum mengunci proporsi layar.
6. Periksa sumber/kontrak event gift, aturan coin dan prioritas, pemilihan/pergantian video, suara video, sumber efek suara, dan kebutuhan volume/senyap. Tanyakan hanya keputusan yang masih material dan belum bisa dibuktikan dari sumber.
7. Buat fondasi Flutter/Android minimal dan kontrak data PrintJob setelah masukan M1 cukup jelas. Lakukan build lokal; jangan gunakan Actions untuk percobaan.

M1 belum selesai sampai aset, kebutuhan bisnis/media, kontrak data, dan fondasi aplikasi sudah diverifikasi. Jangan mulai M2 hanya karena aset visual sudah dipilih.

## Status pengujian dan deliverable

- Source aplikasi: belum ada.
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