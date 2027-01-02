# SPEC — PFP Printer Android

## 1. Tujuan produk

Membangun aplikasi Android yang menampilkan simulasi printer kartu PFP. Pengguna harus melihat proses cetak yang meyakinkan: printhead bergerak, tinta/ornamen/bingkai muncul sinkron dengan sapuan, lembar kertas bergerak keluar, dan kartu yang telah tercetak ikut bergerak mengikuti lembar sampai ke area curl depan. Bentuk awal kertas/curl tetap bersumber dari latar resmi yang disetujui; selama fase feed, kertas tidak boleh diperlakukan sebagai bagian gambar yang diam.

Hasil harus mengutamakan realisme visual, ketepatan artwork, respons yang halus, konsumsi memori yang terkendali, dan implementasi yang sederhana untuk dipelihara.

Aplikasi bukan sekadar galeri gambar atau slideshow. Gerakan mekanis dan kemunculan hasil cetak harus terasa sebagai satu proses yang terhubung.

## 2. Batas dan sumber kebenaran

- Aplikasi dan source code baru berada di GitHub `main`.
- Dokumentasi proyek berada di branch `project-notes`; fungsi tiap file dijelaskan di `START_HERE.md`.
- Sumber kerja artwork, layout, dan aset mekanisme yang disediakan pengguna berada di Library ChatGPT, folder `/PFP Printer - Aset APK Baru`; video referensi mekanisme berada di Library root. Seluruh artwork yang dibutuhkan untuk pekerjaan saat ini sudah tersedia di Library.
- Folder tersebut memuat latar statis resmi, empat PNG mekanisme v4, paket aset dinamis, Free/Small T1–T6 V3 beserta PNG/JSON/bundle, serta layout Large+ V2 dan Dedication V2.
- Seluruh template Free/Small V3 T1–T6 telah disetujui pengguna. Pemetaan JSON V3 boleh menjadi dasar implementasi M2; pertahankan posisi, ukuran, gap, dan geometri yang disetujui. Verifikasi APK hanya menilai ketepatan implementasi dan tidak membuka ulang persetujuan desain.
- Aset yang telah diverifikasi dan digunakan aplikasi harus dimasukkan ke repository pada direktori aset yang sesuai; runtime tidak bergantung pada Library atau penyimpanan eksternal.
- Pembangunan ulang dimulai dari nol. Jangan menyalin implementasi lama sebagai fondasi. Keputusan visual yang telah disetujui tetap menjadi persyaratan, bukan kewajiban mempertahankan kode lama.

Nama, isi, dimensi, transparansi, dan peran setiap file di Library tetap harus diperiksa langsung sebelum integrasi. Jangan menciptakan path repository atau menyatakan aset runtime sudah diimpor sebelum benar-benar disalin dan diverifikasi.

## 2.1 Tampilan aplikasi dan kesetiaan pada versi sebelumnya

**Keputusan pengguna:** tampilan aplikasi baru harus mengikuti tampilan PFP Printer sebelumnya yang pernah dikembangkan. Pembangunan dari nol berarti kode dan bagian dalam aplikasi dibuat ulang; bukan berarti desain layar, susunan elemen, atau pengalaman pengguna boleh diganti sesuka hati.

Aturan:
- Pertahankan tampilan utama, gaya visual, susunan elemen, dan cara pengguna berinteraksi seperti versi sebelumnya sejauh dapat dibuktikan dari gambar/video/referensi yang tersedia.
- Jangan membuat desain baru, memindahkan tombol, mengganti warna, font, latar, ukuran, jarak, atau susunan layar tanpa kebutuhan nyata dan persetujuan pengguna.
- Tampilan printer virtual adalah bagian utama pengalaman aplikasi. Bentuk printer, kepala cetak, rel/penggeser kiri-kanan, batang penghubung, kertas, dan kartu harus mengikuti referensi visual sebelumnya.
- Posisi standby kepala cetak dan bentuk mekanisme harus dicocokkan dengan referensi lama yang benar, bukan dibuat berdasarkan perkiraan.
- Lampu di bawah kepala cetak mati ketika standby dan hanya menyala pada waktu pencetakan yang tepat.
- Gambar latar resmi menunjukkan bentuk awal kertas dan curl. Saat fase feed, lembar kertas harus bergerak mengikuti video referensi; artwork kartu yang telah dicetak tetap menempel pada lembar yang sama dan bergerak bersamanya menuju serta memasuki curl. Lingkungan printer, meja, dan rel pemandu tetap diam.
- Jenis kartu, status cetak, dan kontrol aplikasi tetap menggunakan tampilan yang sama; perbedaan perilaku kartu tidak menjadi alasan membuat layar atau mesin baru.

**Batas ingatan yang harus dijaga:** referensi proyek sebelumnya mengingatkan tentang tampilan printer, kepala cetak, rel/penggeser, batang penghubung, lampu standby, serta bentuk awal kertas/curl pada latar yang kini disetujui. Arahan pengguna terbaru 2 Januari 2027 menetapkan bahwa lembar dan kartu bergerak bersama menuju curl selama fase feed. Susunan persis semua tombol, menu, tulisan, font, jarak, dan navigasi belum dapat dinyatakan terverifikasi hanya dari ingatan. Periksa screenshot/video atau referensi visual yang tersedia pada M1. Jika bukti tidak cukup untuk menentukan tampilan suatu bagian, tanyakan kepada pengguna sebelum mendesain ulang bagian itu.

Jangan menganggap nama file seperti `14095.jpg`, `13899.webp`, atau `11021.mp4` sebagai bukti fungsi visual tertentu sebelum isi dan konteksnya diperiksa.

## 2.2 Proporsi layar berdasarkan screenshot yang diberikan pengguna

Screenshot referensi pengguna berukuran 691 × 1536 piksel dan menunjukkan tampilan aplikasi pada layar ponsel portrait. Angka ini hanya ukuran gambar referensi, **bukan ukuran tetap untuk dibuat di aplikasi**.

Susunan bagian yang harus dipertahankan:
1. **Header aplikasi:** berada tepat di bawah status bar Android. Judul "PFP PRINTER" di sisi kiri dan indikator koneksi di sisi kanan.
2. **Area printer utama:** bagian visual paling dominan. Printer, rel/kepala cetak, meja, serta kertas harus mengisi area utama dengan perbandingan ukuran dan ruang kosong seperti referensi.
3. **Area video pendamping:** berada di bawah area printer, berbentuk layar lebar 16:9. Pada screenshot ditunjukkan dengan bidang gelap dan label "VIDEO PENDAMPING · 16:9".
4. **Area kontrol bawah:** ruang di bawah area video. Tombol "SIMULASIKAN GIFT LARGE" pada screenshot adalah tombol tes sementara, bukan kontrol produksi yang harus dipertahankan. Pesan "Simulasi gagal..." di samping tombol adalah pesan diagnosis pengujian dan bukan desain final.

**Bukan bagian dari aplikasi:** jam (misalnya 2:27), ikon notifikasi, baterai, sinyal, Wi-Fi, dan ikon sistem di strip paling atas adalah milik Android. Aplikasi tidak boleh membuat elemen tiruan untuk bagian tersebut. Header aplikasi dimulai di bawah status bar Android.

**Prinsip proporsi:**
- Pertahankan urutan, bobot visual, lebar, tinggi relatif, margin, dan jarak antarbagian seperti screenshot.
- Area printer harus tetap menjadi fokus visual utama; jangan mengecilkannya hanya agar area lain tampak lebih besar.
- Pertahankan rasio 16:9 untuk area video pendamping.
- Gunakan ukuran yang menyesuaikan layar ponsel, bukan menyalin 691 × 1536 sebagai ukuran pixel tetap atau memakai tinggi absolut yang hanya cocok pada satu perangkat.
- Perubahan proporsi atau penghilangan area video harus mendapat persetujuan pengguna.
- Detail fungsi area video, serta kontrol produksi yang akan menggantikan tombol tes, harus diverifikasi dari aset/referensi atau dikonfirmasi sebelum implementasi final.

Screenshot ini adalah acuan tata letak dan proporsi. Ia tidak otomatis mengesahkan setiap tulisan pesan debug atau tombol tes sebagai fitur aplikasi final.

### Ukuran area layar printer — belum terkunci

Pengguna telah mengonfirmasi bahwa area visual printer menempati **50% dari tinggi keseluruhan area konten APK** (area aplikasi di bawah status bar Android). Lebarnya tetap hampir memenuhi layar seperti screenshot referensi. Dengan demikian, angka 50% merujuk pada tinggi area visual printer, bukan lebar panel.

Yang sudah dapat dipastikan dari screenshot:
- Urutan dan proporsi visual harus mengikuti gambar yang diberikan.
- Panel/area printer terlihat hampir selebar area aplikasi.
- Status bar Android berada di luar isi aplikasi.
- Ukuran pixel screenshot bukan ukuran tetap untuk layar HP lain.

Jangan menerapkan lebar panel 50%. Ukuran tinggi 50% sudah dikonfirmasi pengguna pada 31 Desember 2026 dan harus dipertahankan saat membuat layout responsif pada M2.

## 2.3 Video pendamping

**Kebutuhan produk yang telah ditetapkan:**
- Area video pendamping berada di bawah area printer dengan rasio tampilan 16:9.
- Video adalah konten yang dimasukkan dan dikelola pengguna melalui Pengaturan; bukan video produk permanen yang ditentukan developer atau wajib dibundel ke APK.
- Pengguna dapat menetapkan video default dan video untuk empat tier gift: Small, Large, Very Large, dan Super.
- Ketika tidak ada gift berbayar yang sedang dicetak, video default berulang. Pekerjaan Free tetap memakai video default karena belum ada slot video Free yang disetujui.
- Video tier berubah ketika PrintJob Gift benar-benar mulai aktif/dicetak, bukan ketika event diterima atau job masuk antrean. Gift yang masih menunggu tidak boleh mengubah video.
- Jika gift aktif selesai dan gift berikutnya langsung mulai, video langsung mengikuti tier job berikutnya tanpa berkedip kembali ke default. Video default dipulihkan ketika tidak ada PrintJob Gift aktif.
- Audio bawaan file video dibisukan secara default agar tidak bertabrakan dengan efek suara printer. Efek suara printer dikelola terpisah.
- Video tidak harus HD; prioritasnya jelas, tidak buram karena pembesaran, dan lancar pada perangkat sasaran.
- Video yang diimpor disimpan lokal dan dapat diputar tanpa internet atau penyimpanan sumber eksternal.

**Pembagian implementasi agar milestone tidak saling menunggu:**
- M2 membangun satu pemutar video 16:9 dan kontrak katalog media/slot (default + empat tier). Audit awal 1 Januari 2027 merekomendasikan satu instance native AndroidX Media3 ExoPlayer dengan satu tampilan/platform view; pergantian slot menggunakan Player.setMediaItem() pada instance yang sama. Flutter video_player tidak memenuhi kontrak pergantian sumber pada controller yang sama karena dataSource bersifat final/tanpa setter. Rekomendasi ini harus dibuktikan melalui integrasi dan uji perangkat. Pemutar diuji dengan katalog uji dan klip sementara debug-only yang dikecualikan dari APK rilis. M2 menyediakan perintah uji untuk memilih slot default/tier tanpa menunggu M3/M4.
- M2 tidak membuat UI impor/pengelolaan koleksi dan tidak mengasumsikan file video pengguna sudah tersedia.
- M4 membuat UI Pengaturan untuk memilih file dari HP, menetapkan slot default/tier, mengganti/menghapus video, memeriksa kompatibilitas file, menyimpan salinan lokal, dan menyediakan katalog persisten yang memakai kontrak M2. M4 tidak membuat pemutar/decoder kedua.
- M5 menguji video milik pengguna yang benar-benar diimpor pada HP sasaran, termasuk penggantian slot, pemulihan default, kompatibilitas, kejernihan, dan kelancaran.

**Batas format dan kualitas:**
**Profil target impor yang DISETUJUI pengguna pada 1 Januari 2027 (kompatibilitas aktual tetap diuji pada perangkat):**
- Gunakan container MP4, video H.264/AVC Baseline Profile, rasio 16:9, 1280×720, 30 fps, dengan target bitrate sekitar 2 Mbps. Track audio AAC-LC boleh ada atau tidak; bila ada tetap dibisukan secara default.
- Profil di atas adalah target impor yang telah disetujui, bukan jaminan universal bahwa setiap file MP4 atau variasi codec/level/bitrate akan kompatibel. Dukungan aktual tetap bergantung pada perangkat dan wajib diuji pada HP sasaran: https://developer.android.com/media/platform/supported-formats
- Flutter video_player memang memakai ExoPlayer pada Android, tetapi API controller saat ini memublikasikan dataSource sebagai nilai final tanpa setter: https://pub.dev/documentation/video_player/latest/video_player/VideoPlayerController-class.html. Karena produk mensyaratkan satu instance player yang dapat berganti sumber, rekomendasi audit M2 adalah bridge native AndroidX Media3 dengan satu ExoPlayer dan satu PlayerView/platform view. Player.setMediaItem() mengganti item pada instance Player yang sama: https://developer.android.com/reference/androidx/media3/common/Player#setMediaItem(androidx.media3.common.MediaItem). Ini pilihan implementasi yang perlu dibuktikan di APK/HP, bukan klaim performa yang sudah teruji.
- Video 1080p atau codec/profil lain hanya diterima setelah uji M2 membuktikan decoder perangkat dapat memutarnya lancar bersama animasi dan suara. Jangan menganggap ekstensi .mp4 sendiri membuktikan codec kompatibel.
- M4 memeriksa metadata/codec file saat impor. File yang tidak didukung ditolak dengan pesan jelas yang menyebut profil rekomendasi; aplikasi tidak melakukan konversi/transcode otomatis.
- File non-16:9 ditampilkan dengan contain/letterbox agar seluruh gambar tetap terlihat; jangan meregangkan atau memotong otomatis. Keputusan ini telah disetujui pengguna pada 1 Januari 2027.
- Hanya satu pemutar/decoder video aktif. Jangan memuat seluruh koleksi ke RAM.

**Aset aktual saat M1:**
- Belum ada video pendamping yang disediakan pengguna.
- Satu file Library Screenrecorder-2026-12-10-05-44-04-957.mp4 adalah rekaman layar TikTok LIVE portrait dengan overlay/chat; hanya referensi visual mekanisme, bukan video pendamping.
- Tidak ada video pendamping dalam repository aplikasi. Klip uji M2 harus sementara dan dikecualikan dari konten rilis.

## 2.4 Suara mekanisme printer

**Kebutuhan produk yang telah ditetapkan:**
- Suara mekanisme harus terdengar natural, realistis, dan berkualitas; bukan bunyi elektronik sederhana seperti mainan.
- Suara sekurangnya mencakup fase printhead bergerak, proses cetak/tinta, gerakan slider/rel, dan bila relevan fase feed kertas. Suara kertas tidak wajib; hanya gunakan bila ada sumber natural yang cocok dan pengguna menyetujuinya.
- Semua efek harus disinkronkan dengan fase animasi dari satu sumber waktu/controller yang sama. Jangan mengatur sinkronisasi berdasarkan perkiraan timer terpisah.
- Suara panjang/berulang dimulai dan dihentikan mengikuti fase; suara pendek dipicu pada transisi fase. Jangan memanggil pemutaran audio setiap frame.
- Hanya satu pengelola audio yang mengatur seluruh efek dan jumlah suara yang dapat tumpang tindih dibatasi pada kombinasi yang benar-benar dibutuhkan.
- Audio bawaan video pendamping dibisukan secara default; suara printer tetap menjadi jalur audio terpisah.

**Pembagian implementasi:**
- M1 mengunci tuntutan kualitas, sinkronisasi, dan batas arsitektur; tidak memerlukan file audio siap pakai.
- M2 terlebih dahulu membangun gerakan dan timeline/fase yang nyata, lalu menentukan durasi dan pola suara yang diperlukan. Pencarian/pemilihan sumber efek suara natural yang memiliki hak penggunaan jelas, penyuntingan yang diperlukan, integrasi, dan kalibrasi dilakukan dalam M2, bukan diselesaikan dengan tebakan pada M1.
- Untuk membuktikan integrasi sebelum aset final tersedia, M2 boleh memakai sampel uji sementara yang jelas bukan aset rilis. Sampel uji tidak boleh dianggap memenuhi penerimaan kualitas suara final.
- SoundPool Android adalah kandidat untuk efek pendek yang dipersiapkan/dimuat terlebih dahulu dan cocok dengan batas teknisnya. Setiap sampel hasil decode dibatasi sekitar 1 MB (sekitar 5,6 detik pada 44,1 kHz stereo); karena itu SoundPool tidak boleh dipaksakan untuk suara panjang/kontinu. Backend untuk jenis suara tersebut dipilih setelah durasi, ukuran, latensi, dan perilaku loop diketahui. Referensi: https://developer.android.com/reference/android/media/SoundPool
- Apa pun API pemutarannya, semua suara tetap berada di satu pengelola audio dan mengikuti event fase dari timeline animasi yang sama. Jangan membuat audio engine/manager paralel.
- Sumber suara yang dipilih harus diperiksa kualitas dan lisensinya. Jangan mengambil audio insidental dari screen recording LIVE atau memakai efek generik tanpa persetujuan.

**Aset aktual saat M1:**
- Belum ada file audio/efek printer yang disediakan atau disetujui.
- Track AAC mono di dalam rekaman LIVE adalah audio insidental rekaman, bukan aset efek printer.
- M2 tidak boleh menyatakan kualitas suara final lulus hanya berdasarkan sampel uji sementara.

## 3. Jenis kartu dan cakupan cetak

Arsitektur bersama harus mendukung:

- Free Classic.
- Small Rose.
- Small Ribbon.
- Gift Small.
- Gift Large+.
- Kartu dedication dengan teks khusus.

Perbedaan layout, ukuran, posisi layer, urutan cetak, dan lintasan sapuan disimpan sebagai konfigurasi/profil data bila memungkinkan. Jangan membuat mesin cetak atau renderer baru untuk setiap jenis kartu.

### Perilaku per kelompok

- **Free/Small:** bingkai dan ornamen muncul mengikuti gerakan printhead di dalam area kartu.
- **Gift Small:** memakai prinsip reveal dan gerakan yang sama selama geometri kartu sesuai.
- **Gift Large+:** memiliki sapuan alami untuk area tambahan di luar bingkai utama, termasuk teks yang berada di bawah frame.
- **Dedication:** urutan cetak teks memiliki karakter gerakan sendiri, tetapi memakai queue, timebase, dan renderer yang sama.

Jangan mengasumsikan semua template memiliki ukuran atau urutan layer yang sama. Periksa setiap template nyata.

## 4. Arsitektur runtime yang dituju

- Satu queue dan satu consumer produksi ketika M3/M4 diaktifkan. M2 dapat diuji dengan satu `SyntheticPrintJob` tanpa queue produksi.
- Satu PrintJob/profile membawa identitas kartu, artwork siap gambar, dimensi, dan profil fase.
- Satu controller/timebase menjadi sumber waktu dan progres seluruh gerak, reveal, feed kertas, lampu, dan event audio.
- Satu Ticker hanya aktif selama animasi berjalan.
- Satu Canvas renderer menggambar mekanisme, printhead, artwork/reveal, serta transform kertas/kartu selama feed. Latar resmi mempertahankan lingkungan printer, meja, dan rel yang diam serta tampilan awal kertas/curl.
- Saat feed, kertas dan artwork kartu yang menempel bergerak bersama di dalam renderer Canvas yang sama. Jangan menggeser gambar latar gabungan sehingga printer/meja ikut bergerak.
- Helper/fungsi boleh dipisah untuk keteraturan kode, tetapi tidak boleh membentuk renderer, ticker, controller, queue, atau consumer paralel.

## 5. Pipeline artwork dan hasil cetak

### 5.1 Persiapan aset

Sebelum implementasi visual:

- Inventarisasi file di folder Library `/PFP Printer - Aset APK Baru` berdasarkan nama, tipe, ukuran, dimensi, transparansi, dan relasi antar-layer.
- Identifikasi master artwork dan video referensi yang benar.
- Periksa apakah frame, ornamen, teks, dan elemen latar berada dalam satu gambar atau beberapa layer.
- Cocokkan layout dengan artboard dan aspect ratio sumber.
- Catat mapping nama template ke file sumber secara eksplisit.

Jangan menebak asset master dari nama file saja. Preview atau inspeksi visual tetap diperlukan.

### 5.2 Komposisi siap cetak

Default metode adalah menyiapkan satu komposisi raster final per template/job sebelum animasi dimulai:

- Muat aset yang benar.
- Susun layer berdasarkan posisi, skala, dan urutan yang bersumber dari layout.
- Pertahankan alpha, tepi, dan piksel artwork asli.
- Render komposisi pada resolusi yang sesuai dengan kualitas keluaran dan batas memori perangkat.
- Gunakan kembali hasil komposisi selama job berlangsung.

Jangan merender ulang seluruh artwork pada setiap frame. Jangan melakukan decode gambar atau membaca file layout ketika animasi sedang berjalan.

Jika suatu kartu perlu fase visual berbeda, fase tersebut harus diturunkan dari data/progres pada komposisi yang sama. Pisahkan layer hanya bila dibutuhkan untuk urutan reveal yang benar dan memang tersedia/terdefinisi pada aset sumber.

### 5.3 Bingkai dan ornamen

- Bingkai berasal dari artwork master/layer asli.
- Jangan mengganti frame asli dengan `drawRect`, stroke, outline, atau ketebalan buatan jika frame sudah tersedia di sumber.
- Jangan menambah frame kedua di atas frame yang sudah ada.
- Sebelum membuat mask, pastikan batas dalam dan luar frame berasal dari geometri sumber, bukan perkiraan.
- Reveal harus menampakkan piksel sumber yang sama; ketebalan frame tidak boleh berubah karena clipping atau transformasi.
- Bingkai dan ornamen harus sinkron dengan progres sapuan printhead.
- Jika layer frame memang terpisah, gunakan sumber layer itu dan mapping yang terverifikasi.

### 5.4 Reveal / proses kemunculan cetak

- Gunakan Canvas 2D untuk menampilkan bagian komposisi secara bertahap.
- Utamakan clipping sederhana seperti `clipRect` atau path yang telah dipersiapkan sebelum animasi.
- Area reveal harus berasal dari posisi dan progres printhead yang sama.
- Titik awal efek tinta/raster berada di area tengah bagian dalam printhead/nozzle, lalu tampak tercetak pada kertas di bawah area kepala cetak.
- Jangan membuat tinta tampak berasal dari luar housing.
- Hindari loop manipulasi setiap pixel pada CPU untuk setiap frame.
- Jangan membuat bitmap atau mask baru setiap frame.
- Bila mask kompleks tidak terbukti perlu, gunakan bentuk clip yang lebih sederhana.

Kecepatan sapuan, geometri lintasan, dan ukuran area reveal adalah tiga hal terpisah. Kalibrasi kecepatan tidak boleh dipakai sebagai alasan untuk mempertahankan lintasan/geometri yang tidak tepat.

## 6. Timeline, printhead, dan mekanisme printer

- Semua gerakan mengambil progres dari satu timebase yang sama.
- Progres dihitung berdasarkan waktu berlalu, bukan jumlah frame yang sudah digambar. Dengan demikian, gerakan tidak bergantung pada frame rate perangkat.
- Fase scan, jeda, transisi, return, dan feed kertas didefinisikan sebagai data/tahapan dalam satu job dan satu timeline.
- Posisi printhead, gerakan rakitan crossbar-slider, reveal cetak, feed kertas, pergeseran artwork di atas kertas, dan pencahayaan harus sinkron terhadap timeline yang sama.
- Tidak boleh ada ticker atau timer khusus kertas/reveal. Ticker tunggal berhenti saat seluruh animasi aktif selesai.
- Gerakan standby, scan, perpindahan, return, dan feed harus konsisten dan tidak saling melompat.

### Kecepatan sapuan

Kecepatan sapuan, geometri lintasan, dan ukuran area reveal adalah tiga hal terpisah. Seluruh lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, serta parameter reveal runtime harus dirancang dari nol untuk implementasi baru, lalu diuji dan dikalibrasi melalui APK pada tahap ini. Video referensi boleh membantu memahami rupa mekanisme dan kualitas gerak secara kualitatif; jangan menyalin lintasan, angka, atau timing darinya. APK lama, eksperimen/run lama, dan sumber dari akun/repository terdahulu tidak boleh menjadi acuan parameter. Rancangan harus dibahas bersama pengguna dan memperoleh persetujuan eksplisit sebelum angka atau kode gerak ditetapkan.

Ukur atau kalibrasi kecepatan secara terpisah dari bentuk lintasan. Jangan menyatakan angka kecepatan pasti sebelum perbandingan hasil uji langsung melalui APK mendukungnya.

### Detail printer dan geometri komponen

- Gambar latar statis resmi memuat rel pemandu tetap di sisi kiri dan kanan. Rel tersebut tidak dibuat ulang sebagai aset bergerak.
- Empat aset dinamis adalah file PNG terpisah: crossbar, slider kiri, slider kanan, dan print head. Semua PNG dinamis harus mempertahankan transparansi alpha aslinya.
- Crossbar adalah batang lintang horizontal yang terpisah dari rol horizontal di bagian atas printer. Rol atas sudah menyatu dengan gambar latar dan harus tetap diam; jangan menggerakkan atau menggambarnya ulang sebagai crossbar.
- Crossbar dinamis bergerak naik-turun bersama slider kiri dan kanan di sepanjang rel pemandu sisi kiri/kanan. Slider berupa dudukan/bantalan yang meluncur pada rel; bukan komponen yang menjepit crossbar.
- Sambungan crossbar-slider harus benar-benar masuk ke lubang besar yang saling menghadap ke dalam. Saat rakitan turun, perspektif membuat jarak kedua rel bertambah ke arah bawah; panjang tampilan crossbar harus dihitung ulang mengikuti pusat kedua lubang slider pada setiap frame agar ujung batang tetap tersambung. Saat kembali naik, panjang batang berkurang kembali.
- Printhead terpasang pada crossbar melalui dua kuping hitam kecil di sisi kiri/kanannya; garis tengah crossbar harus melewati pusat kedua titik duduk tersebut. Printhead bergerak kiri-kanan sepanjang batang crossbar sebagai sumbu gerak terpisah. Bagian nozzle menghadap ke bawah, sedikit ke arah dalam permukaan kertas.
- Crossbar memakai batang berdiameter lebih ramping seperti aset yang disetujui. Jangan mempertebalnya tanpa bukti dan persetujuan.
- Posisi standby, ukuran tampilan, dan sambungan mekanik v2 telah disetujui pengguna pada 31 Desember 2026. Gunakan hanya `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json` pada branch `project-notes`. Peta v1 yang salah telah dihapus. Posisi standby menempatkan rakitan crossbar-slider di posisi parkir atas, printhead di tengah sepanjang crossbar, dan lampu mati. Ujung crossbar harus masuk ke lubang besar bagian dalam kedua slider serta duduk pada dua kuping hitam printhead.
- Lampu di bawah printhead mati ketika standby dan menyala hanya pada fase pencetakan yang sesuai.
- Jangan mengarang geometri mekanis atau mengubah anchor dan ukuran sambungan yang sudah disetujui pada peta v2. GIF studi v2 (65 frame) dan bagian `motion_study_only` pada JSON hanya menjelaskan hubungan mekanik secara ilustratif; durasi 2,13 detik, delta turun, jumlah/laju sapuan, jarak, clearance studi, serta seluruh nilai lain tidak boleh dipakai sebagai parameter gerak runtime. Seluruh lintasan dan parameter runtime dibuat dari nol, diuji melalui APK baru, dan disetujui pengguna sebelum implementasi.

## 7. Kertas bergerak, feed, lengkungan, dan kartu

### Arahan pengguna terbaru — feed kertas dan kartu menuju curl wajib

- Gambar PFP_Printer_Static_Background_With_Paper.png (1536×1536) adalah background resmi dan tidak boleh diedit, dihapus kertasnya, dibuat ulang, atau diganti.
- Setelah semua slot satu lembar aktif selesai dicetak, printhead/rakitan kembali ke standby. Setelah return selesai, kertas feed satu kali; artwork yang telah dicetak tetap mengikuti permukaan menuju curl.
- Lingkungan printer, meja, dan rel pemandu tetap diam. Semua rendering tetap dalam satu Canvas renderer dan satu timeline/controller/Ticker.
- Hasil idle harus tetap cocok dengan background resmi dan komposisi statis Run #53. Teknik geometri hanya sarana visual, bukan alasan mengubah desain.
- Perilaku akhir: kartu terakhir yang dicetak pada lembar aktif tetap terlihat dan berhenti di area muka curl dalam kotak oranye, dengan tepi atas tidak melewati batas atas kotak (sekitar Y=1300). Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir masuk ke balik body, tertutup secara progresif, lalu menghilang.
- Jangan membuat seluruh lembar/kartu menghilang sekaligus. Jangan menghilangkan kartu terakhir. Tidak ada lengkungan balik keluar di ujung jalur.
- Kartu harus terlihat seperti hasil cetak yang menyatu dengan kertas, mengikuti perspektif dan kontur curl. Hindari kesan stiker, melayang, menembus, seam, overlap atau distorsi tidak wajar.
- Metode teknis geometri belum diterima secara visual. Percobaan B memetakan raster artwork saja dengan mesh di atas background statis; ini eksperimen, bukan persetujuan produk. Detail isolasi branch ada di TASK1_APPROACH_EXPERIMENTS.md.
- Semua raster/texture harus di-load/decode satu kali lalu di-cache. Jangan decode ulang atau membangun bitmap besar setiap frame.

### Posisi akhir kartu tergulung — batas wajib dari peta pengguna 2 Januari 2027

- Kartu terakhir yang dicetak pada lembar aktif berhenti dan tetap terlihat di area oranye MUKA CURL / LENGKUNG DEPAN.
- Muka curl berada kira-kira pada rentang Y=1300–1436. Batas tertinggi kartu terakhir adalah garis oranye paling atas kotak muka curl (sekitar Y=1300); kartu tidak boleh melewati garis itu ke arah atas. Zona transisi Y≈1220–1300 bukan area parkir akhir.
- Kartu terakhir mengikuti kontur dan perspektif curl serta harus tetap terlihat pada keadaan akhir. Sebagian boleh tertutup sesuai kontur bibir curl, tetapi kartu tersebut tidak boleh hilang di balik body.
- Kartu-kartu sebelumnya bergerak terus ke belakang dan tertutup body secara progresif sampai menghilang.

### Pemetaan proyeksi geometri awal bidang kertas — hasil ukur 31 Desember 2026

Sumber pengukuran: `/PFP Printer - Aset APK Baru/PFP_Printer_Static_Background_With_Paper.png`, gambar RGB asli 1536 × 1536 piksel. File latar tidak diubah.

**Batas sisi bidang utama yang terlihat** (koordinat piksel; x dihitung dari kiri, y dari atas):
- Berlaku pada rentang y = 220 sampai y = 1260.
- Pendekatan batas kiri: `x_left(y) = 338.8 - 0.22569 × y`.
- Pendekatan batas kanan: `x_right(y) = 1196.1 + 0.22549 × y`.
- Garis hasil pendekatan cocok dengan tepi gambar yang terukur dengan sisa maksimum sekitar 2 piksel. Angka ini hanya pemetaan proyeksi gambar, bukan ukuran fisik dalam milimeter.

| y | x kiri | x kanan | Lebar terlihat |
|---:|---:|---:|---:|
| 220 | 289 | 1246 | 957 px |
| 500 | 226 | 1309 | 1083 px |
| 700 | 181 | 1354 | 1173 px |
| 900 | 136 | 1399 | 1263 px |
| 1100 | 91 | 1444 | 1353 px |
| 1220 | 63 | 1472 | 1409 px |
| 1260 | 54 | 1480 | 1426 px |

**Zona lengkungan depan:**
- Perubahan bayangan/bentuk menuju curl mulai tampak bertahap sekitar y = 1220–1300; ini zona transisi, bukan garis batas fisik tunggal.
- Muka curl terlihat jelas kira-kira dari y = 1300 sampai y = 1436. Titik sisi yang terukur: y1300 ≈ x49–1485; y1340 ≈ x49–1485; y1380 ≈ x54–1480; y1400 ≈ x58–1476; y1430 ≈ x70–1464.
- Batas bawah sebagian tertutup badan printer di sekitar y = 1436; jangan menganggap garis itu sebagai tepi kertas yang sepenuhnya terukur.
- Batas atas lembar kertas tertutup rol horizontal. Garis tampak sekitar y = 220 (x ≈ 289–1246) hanya batas area kertas yang terlihat di bawah rol, bukan tepi asli lembar.

Bagian video referensi yang ditinjau memperlihatkan lembar dan artwork terus berlanjut menuju muka curl; hasil cetak mengikuti permukaan lengkung dan mekanisme printhead kembali ke area parkir atas setelah tugas cetak. Ini acuan visual kualitatif; koordinat maupun angka waktunya tidak dipindahkan ke runtime.

**Batas penggunaan hasil ukur:** peta ini menetapkan siluet dan proyeksi 2D pada posisi awal gambar. Ia belum menentukan ukuran fisik, kedalaman/radius curl, area aman, atau transformasi final artwork ketika kertas bergerak. Pemetaan artwork pada bidang utama dan muka curl harus dirancang serta dibuktikan melalui preview APK.

### Batas media cetak untuk pemetaan layout template — DIKONFIRMASI PENGGUNA 31 Desember 2026

- Batas atas media cetak sejajar label **BIDANG UTAMA**, sekitar y = 250 pada gambar 1536×1536. Area di atas garis ini bukan media cetak.
- Garis biru y = 1100 adalah jangkauan maksimum bawah media cetak/gambar dinamis, bukan target wajib setiap template.
- Batas kiri dan kanan mengikuti bentuk tepi kertas. Margin aman **5% dari lebar lokal kertas pada masing-masing sisi** telah disetujui. Gunakan persentase lebar lokal pada setiap posisi y, bukan jarak pixel tetap.
- Di y250, batas kertas sekitar x282–1252 dan area aman sekitar x331–1204. Di y1100, batas kertas sekitar x91–1444 dan area aman sekitar x158–1376.
- Area di bawah y1100 bukan area cetak normal template. Kartu yang sudah penuh dapat tetap terlihat sebagian saat lembar yang sama masuk zona transisi lengkung oranye y1220–1300; ini kelanjutan raster kartu sebelumnya, bukan kartu/template/job tambahan.

### Pemetaan layout 12 template ke media cetak baru

Sumber: 12 layout JSON dan artwork pada `PFP_Printer_Visual_Motion_Assets_v2.zip` di Library root, diproyeksikan ke latar resmi `PFP_Printer_Static_Background_With_Paper.png` 1536×1536. Latar asli tidak diubah.

**Free/Small T1–T6 — revisi ukuran v3 DISETUJUI PENGGUNA (31 Desember 2026)**
- Jumlah kartu utama: T1=4, T2=4, T3=5, T4=5, T5=6, T6=6.
- Tiga kelas ukuran dari layout sumber dipertahankan:
  - T1: besar, agak besar, normal, normal.
  - T2: agak besar, besar, normal, normal.
  - T3: besar, agak besar, agak besar, normal, normal.
  - T4: agak besar, besar, normal, agak besar, normal.
  - T5: besar, agak besar, normal, normal, agak besar, besar.
  - T6: besar, agak besar, normal, normal, besar, agak besar.
- Revisi v3 membesarkan **semua enam pola, termasuk T1/T2 yang berisi 4 kartu**, dengan satu skala seragam per pola terhadap pusat seluruh susunan. Dengan cara ini ukuran kartu, jarak, stagger, dan hubungan relatif antarkartu tetap terjaga; tidak ada kartu yang diperbesar sendiri-sendiri atau disusun ulang.
- Faktor pembesaran terhadap peta v2: T1 1.169612× (+17.0%); T2 1.155403× (+15.5%); T3 1.133213× (+13.3%); T4 1.144840× (+14.5%); T5 1.116724× (+11.7%); T6 1.129403× (+12.9%).
- Faktor tiap pola dibatasi oleh sudut kartu paling dekat dengan batas area aman. Pemeriksaan geometris menunjukkan semua bingkai berada di dalam quadrilateral aman dengan jarak sisa minimum 13.4 px; margin fisik 5% ke tepi kertas tetap dihormati.
- Panduan avatar dan garis nama hanya untuk menunjukkan area dinamis dan seluruhnya berada di dalam bingkai. Tidak ada garis panduan yang keluar menjadi tempelan di sekitar kartu.
- Posisi, tiga kelas ukuran, dan jarak relatif v2 dianggap sesuai arahan pengguna; perubahan v3 ini khusus memperbesar seluruh komposisi T1–T6. Pengguna menyetujui v3 pada 31 Desember 2026 setelah meninjau hasil. Revisi v3 menjadi acuan visual Free/Small saat ini; jangan mengubah faktor skala, jarak, atau susunan tanpa instruksi baru.

**Gift Large+ — pemetaan v2 DISETUJUI PENGGUNA**
- `04_large_spotlight` memakai artboard khusus 1640×1500, rasio asli, footer 390 px, dan Follow baseline 1436 px.
- `05_large_comet`, `06_very_large_emerald`, `07_very_large_diamond`, `08_super_ruby_crown`, dan `09_super_ruby_flourish` memakai artboard asli 1640×1390.
- Satu gift menggunakan satu lembar. Rasio asli dipertahankan tanpa peregangan; ukuran proporsional dan cukup besar sebagai reward, dengan margin aman samping 5%, batas atas y250, dan batas bawah maksimum y1100.
- Pengguna menyetujui hasil pemetaan visual Large+ v2. Jangan mengubah ukuran, proporsi, atau posisinya tanpa instruksi baru.

**Dedication — pemetaan v2 DISETUJUI PENGGUNA**
- `10_dedication_large`, `11_dedication_very_large`, dan `12_dedication_super` masing-masing memakai satu lembar dengan artboard asli 1640×1390.
- Rasio dan koordinat elemen sumber dipertahankan; tidak meregangkan halaman atau memotongnya untuk memenuhi bidang.
- Pengguna menyetujui hasil pemetaan visual Dedication v2. Jangan mengubah ukuran, proporsi, atau posisinya tanpa instruksi baru.

**Simulasi kartu yang tetap tampak pada curl**
- Ketika kartu pertama sudah penuh dan lembar yang sama masuk ke zona transisi lengkung, renderer mempertahankan sebagian raster kartu yang sama pada zona y1220–1300 dan memotongnya mengikuti permukaan/occlusion kertas.
- Bagian ini bukan kartu tambahan dan tidak mempunyai template/job/artwork terpisah.

**Berkas preview dan data**
- Free/Small v2 (digantikan khusus pada ukuran oleh v3): `PFP_FreeSmall_T1-T6_Layout_Revision_v2.png/.gif`.
- Free/Small v3: `PFP_FreeSmall_T1-T6_Layout_Revision_v3.png`, `PFP_FreeSmall_T1-T6_Layout_Revision_v3.gif`, dan `PFP_NewPaper_Layout_Mapping_Revision_v3.json`.
- Large+: `PFP_LargePlus_04-09_Layout_Revision_v2.png`.
- Dedication: `PFP_Dedication_10-12_Layout_Revision_v2.png`.
- GIF Large+/Dedication: `PFP_LargePlus_Dedication_Layout_Revision_v2.gif`.
- Bundle lengkap terbaru: `PFP_Layout_Mapping_Revision_v3_Bundle.zip`.
- Seluruh hasil yang disetujui disimpan dan diverifikasi di Library: `/PFP Printer - Aset APK Baru/`.
- Enam file pola terpisah: `T1_new_paper_v3.png` sampai `T6_new_paper_v3.png`.
- Indeks folder: `README_Pemetaan_Layout_Disetujui.txt`.

GIF tersebut hanya pergantian antar-preview layout untuk membandingkan template, bukan animasi mekanisme printer atau hasil renderer APK. Layout yang disetujui sudah dimasukkan ke bundle runtime M2 dan dibaca oleh `PrinterArtworkComposer`; Actions Run #53 menghasilkan preview full-scene aktual untuk semua kelompok template terkait. Preview statis masih menunggu penilaian pengguna dan belum menjadi penerimaan visual atau bukti uji APK/perangkat. Jangan revisi layout yang sudah disetujui tanpa instruksi baru. Pemetaan mekanisme empat aset bergerak adalah pekerjaan terpisah yang telah selesai pada tingkat geometri/sambungan di `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`; jangan mengulang pengukuran sambungan. Integrasi gerakan, reveal dinamis, dan kalibrasi performa tetap menjadi pekerjaan M2 setelah rancangan gerak disetujui.
 
### Persyaratan hasil cetak di atas kertas yang melengkung

- Artwork kartu harus tampak tercetak pada bidang kertas yang terlihat di latar, bukan seperti gambar yang melayang atau ditempel sebagai kartu datar di atas foto.
- Posisi, ukuran, perspektif, dan batas kartu harus mengikuti bidang kertas serta lengkungan depan yang sudah tampak pada gambar latar.
- Saat hasil cetak mencapai area lengkungan, tampilannya harus menyesuaikan bentuk permukaan. Pendekatan B yang diuji memetakan raster artwork transparan dengan mesh sementara background resmi tetap statis; ia hanya diterima bila visualnya meyakinkan dan kartu terakhir tetap terlihat.
- Perubahan bentuk hanya diterapkan sejauh diperlukan pada area lengkung. Jaga artwork, bingkai, dan teks tetap terbaca serta tidak tampak melebar, menebal, terpotong, atau berubah proporsi secara tidak wajar.
- Siapkan geometri atau parameter yang diperlukan sebelum animasi bila memungkinkan. Gunakan cara Canvas 2D paling sederhana yang menghasilkan tampilan meyakinkan; hindari simulasi fisika penuh, decode ulang, atau pembuatan bitmap besar setiap frame.
- Area hitam dan tepi depan latar/kertas harus dihormati sebagai batas perspektif. Jangan menggambar bagian kartu di luar permukaan kertas.
- Komposisi/pemetaan statis pertama Free/Small, Gift Large+, dan Dedication sudah dirender di atas latar printer/kertas pada preview Run #53 dan **DITERIMA pengguna pada 2 Januari 2027**. Penerimaan ini hanya untuk komposisi diam; belum membuktikan perilaku dinamis saat feed/curl. Pemetaan saat gerakan/reveal dan performa tetap harus dibuktikan melalui APK setelah rancangan disetujui.

### Performa ketika diam

- Ketika seluruh scene printer diam, ticker tunggal berhenti. Tidak boleh ada repaint periodik saat idle.
- Feed kertas berjalan hanya selama fase aktif dari ticker/timebase yang sama dengan gerak mekanisme dan reveal; tidak ada ticker tambahan.
- Ketika mekanisme atau kertas bergerak, renderer menggambar ulang layer yang diperlukan dan memakai ulang raster/cache yang telah disiapkan. Layer lingkungan statis tidak dibuat ulang.
- Klaim ringan harus dibuktikan melalui APK pada perangkat sasaran (terakhir tercatat Redmi 13C, Android 15, RAM 6 GB; verifikasi saat tes). Ukur kelancaran, frame drop/jank, CPU, dan penggunaan memori ketika gerak printer, feed, video, dan audio berjalan bersama.

## 8. Strategi performa dan memori


**SYARAT MUTLAK PENGGUNA (2 Januari 2027):** metode untuk ketiga task, return printhead, serta feed kertas/kartu sampai curl wajib menjaga APK tetap ringan. Jangan menambah ticker/controller/renderer, jangan decode atau menyusun ulang artwork setiap frame, dan jangan menggunakan simulasi fisika penuh. Pilih transformasi, clip, dan cache paling sederhana yang tetap menjaga kualitas visual; performa harus dibuktikan melalui pengukuran APK di perangkat sasaran, bukan perkiraan source.

**Prinsip mutu-performa yang dikonfirmasi pengguna (1 Januari 2027):** pilih metode paling ringan yang tetap memberi hasil visual maksimal, gerakan natural, respons halus, dan kualitas artwork yang utuh. Penghematan RAM/CPU tidak boleh dicapai dengan mengorbankan resolusi yang diperlukan, detail, kejernihan, sinkronisasi, atau mutu hasil cetak. Utamakan menghilangkan pekerjaan berulang, memuat dan memakai ulang aset secara tepat, membatasi resource/cache, serta menghentikan pekerjaan saat idle. Pilih solusi yang sederhana dan mudah dipelihara; teknologi yang lebih rumit hanya boleh ditambah bila pengukuran menunjukkan kebutuhan nyata.

Kualitas dan performa dinilai bersama. Ukuran raster/cache harus ditetapkan dari aset, hasil yang terlihat, dan pengukuran perangkat—bukan diperkecil secara membabi buta. Kode yang terlihat ringan belum membuktikan APK ringan; klaim performa menunggu pengukuran APK pada perangkat sasaran.

### Sebelum animasi

- Decode hanya aset yang dibutuhkan.
- Buat komposisi raster satu kali per template/job dan resolusi.
- Persiapkan path/parameter yang diperlukan.
- Gunakan cache terbatas untuk aset aktif dan aset yang segera dibutuhkan.
- Hindari memuat seluruh artwork resolusi besar sekaligus bila tidak diperlukan.

### Selama animasi

- Tidak ada file I/O, decode gambar, parse JSON, komposisi ulang, atau alokasi bitmap besar setiap frame.
- Gunakan transformasi dan clipping Canvas yang sederhana.
- Hindari perhitungan geometri berulang yang dapat dipersiapkan sebelumnya.
- Hindari shader khusus, filter mahal, manipulasi pixel per-frame, banyak layer offscreen, dan package tambahan kecuali ada bukti kebutuhan.
- Jangan memanggil `setState` seluruh aplikasi untuk setiap frame animasi; update scene melalui jalur renderer yang sesuai.

### Setelah job

- Lepaskan resource sementara yang tidak digunakan.
- Cache harus punya batas dan aturan eviksi yang jelas.
- Jangan membiarkan gambar hasil komposisi menumpuk tanpa batas ketika antrean kartu panjang.
- Pastikan lifecycle dispose untuk image, recorder, controller, dan ticker benar.

Ukuran raster dan cache harus ditentukan dari ukuran aset, kualitas yang terlihat, dan pengukuran perangkat. Jangan menetapkan resolusi atau budget memori secara asal.

## 8.1 Performa video dan suara

Multimedia tidak boleh mengurangi kejernihan, kualitas suara, atau kelancaran gerakan printer demi penghematan sumber daya yang tidak terukur.

- Satu pemutar video aktif dan paling banyak satu decoder video aktif pada area pendamping.
- Utamakan decoding hardware Android bila tersedia dan cocok; tetap sediakan penanganan aman bila decoder hardware tidak mendukung file tertentu.
- Jangan memuat seluruh koleksi video ke RAM. Buka hanya media untuk slot yang sedang aktif dan lepaskan resource ketika tidak lagi dibutuhkan.
- Gunakan satu instance pemutar yang dapat mengganti sumber/slot dengan bersih; jangan membuat pemutar baru untuk setiap gift.
- Profil impor utama yang direkomendasikan adalah MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, sekitar 2 Mbps; AAC-LC opsional karena audio video dibisukan. Ini target kompatibilitas, bukan jaminan universal. File lain wajib lulus validasi codec dan uji pada perangkat sasaran sebelum diterima. Referensi format Android: https://developer.android.com/media/platform/supported-formats.
- Rekomendasi hasil audit M2: gunakan satu native AndroidX Media3 ExoPlayer yang dikendalikan melalui bridge Flutter/Android. Pertahankan satu instance dan ubah sumber dengan Player.setMediaItem(); verifikasi lifecycle, surface, pergantian file, mute dan loop pada perangkat sasaran. Jangan membuat player baru untuk setiap Gift. API video_player standar tidak menyediakan setter dataSource pada controller yang sama.
- Hindari decode, transcode, resize, atau komposisi video/audio berulang pada setiap frame animasi.
- Utamakan file lokal yang kompatibel dan pemutaran langsung; jangan transcode otomatis di latar belakang tanpa persetujuan.
- Klip sementara untuk tes M2 tidak boleh ikut menjadi video default atau aset konten dalam APK rilis.
- Audio dikelola satu manager. SoundPool hanya digunakan untuk efek pendek yang sesuai batas memori/durasi; suara panjang atau kontinu memakai jalur pemutaran yang lebih sesuai di bawah manager yang sama.
- Mulai/stop/loop audio berdasarkan transisi fase dari satu timeline animasi. Batasi suara tumpang tindih, hindari pemanggilan per frame, dan pastikan tidak ada suara tertinggal setelah fase berakhir.
- Video, audio, dan animasi diuji bersamaan di HP sasaran. Ukur kelancaran, frame drop, penggunaan CPU/RAM, waktu perpindahan, dan kestabilan; jangan mengklaim ringan hanya dari analyzer atau tes desktop.
- Perangkat sasaran yang pernah tercatat adalah Redmi 13C, Android 15, RAM 6 GB. Verifikasi kembali ketika uji perangkat dilakukan.

## 9. Kriteria kualitas dan penerimaan

Satu implementasi tidak dianggap selesai hanya karena analyzer atau unit test lulus. Penilaian harus mencakup kualitas visual dan perilaku.

### Kualitas gambar

- Frame sesuai piksel dan bentuk artwork master.
- Tidak ada frame ganda, ketebalan yang berubah, atau tepi yang terpotong.
- Ornamen dan teks berada pada posisi dan skala yang benar.
- Tidak ada blur akibat memperbesar preview kecil.
- Komposisi akhir cocok dengan artwork sumber.

### Sinkronisasi cetak

- Reveal bergerak sejalan dengan printhead.
- Titik keluarnya efek cetak berasal dari area nozzle yang benar.
- Tidak ada bagian yang muncul sebelum atau tertinggal dari scan.
- Fase scan, jeda, return, perpindahan mekanisme, dan feed kertas tersambung alami dalam satu timeline; kartu tetap menyatu dengan lembar saat menuju curl.

### Kertas, curl, dan mekanik

- Gambar latar resmi adalah sumber bentuk awal. Saat fase feed, kertas serta artwork yang telah tercetak bergerak menuju curl; lingkungan dan rel tetap diam.
- Kartu terakhir yang dicetak pada lembar aktif harus berhenti dan tetap terlihat di kotak oranye MUKA CURL / LENGKUNG DEPAN; posisi akhirnya tidak boleh melewati garis oranye atas area muka curl. Kartu-kartu sebelumnya tertutup body dan menghilang secara progresif.
- Kartu tampak menyatu dengan permukaan kertas, mengikuti perspektif dan lengkungan tanpa efek melayang, menembus, atau berubah bentuk secara aneh. Kartu tergulung diam di dalam batas kotak oranye muka curl dan tidak melewati batas atasnya.
- Rol horizontal paling atas yang menyatu pada latar tetap diam. Crossbar lintang kedua masuk ke lubang besar bagian dalam pada kedua slider dan terpasang pada dua kuping hitam printhead. Crossbar dan kedua slider bergerak naik-turun bersama mengikuti rel statis; panjang batang menyesuaikan jarak lubang slider yang melebar ke arah bawah. Printhead bergerak kiri-kanan di sepanjang batang crossbar.
- Tidak ada latar/bercak transparansi yang kotor di PNG komponen dinamis.
- Lampu printer hanya aktif pada fase yang tepat.

### Video pendamping dan suara

- Video default berulang ketika tidak ada gift aktif.
- Video berganti mengikuti gift yang sedang diproses dan kembali ke default setelah cetak selesai.
- Pengguna dapat menambahkan dan mengatur video melalui Pengaturan.
- Hanya satu video berjalan; gambar jelas, tidak buram karena diperbesar, dan tidak tersendat pada perangkat sasaran.
- Suara printhead, proses cetak, dan slider/rel natural serta sinkron dengan gerakan. Suara kertas hanya dipakai bila cocok dengan fase cetak yang disepakati dan tidak menyiratkan gerakan kertas.
- Suara berhenti pada akhir fase dan tidak berulang akibat pemanggilan setiap frame.
- Video, suara, dan animasi bersama-sama tidak membuat aplikasi tersendat atau boros memori secara berlebihan.

### Performa

- Tidak ada decode atau komposisi penuh setiap frame.
- Ticker berhenti ketika idle.
- Cache dan resource dibatasi.
- Uji pada perangkat sasaran dan periksa kelancaran serta penggunaan memori, bukan hanya tes desktop.

Perangkat sasaran yang pernah tercatat adalah Redmi 13C, Android 15, RAM 6 GB. Verifikasi kembali bila perangkat uji berubah.

## 10. Pengujian, penilaian pengguna, dan deliverable wajib

### 10.1 Gate otomatis
- Tes logika queue, timeline, pemetaan profil, dan geometri yang deterministik.
- Gunakan tes Dart biasa (`test()`) untuk logika async non-widget; jangan memaksa pekerjaan engine non-widget ke pola `testWidgets/tester.runAsync` tanpa kebutuhan.
- Jalankan formatter, analyzer, dan tes yang relevan sebelum CI. Hasil ini membuktikan aspek teknis yang diuji saja; bukan penerimaan visual, gerakan, atau audio.

### 10.2 Penilaian visual — preview WAJIB
- Jika suatu perubahan/run memerlukan penilaian visual pengguna, run tersebut wajib menghasilkan dan mengunggah preview yang dapat dibuka/diunduh, minimal PNG hasil render aktual.
- Preview harus menunjukkan konteks hasil yang perlu dinilai. Untuk komposisi artwork di printer, tampilkan adegan utuh dengan latar printer dan kertas resmi serta artwork yang benar-benar ditempatkan pada kertas. Jangan hanya menyerahkan raster transparan, screenshot kode, log, tabel koordinat, atau gambar placeholder.
- Gunakan aset/layout/geometri repository yang disetujui. Data uji boleh berupa fixture, tetapi harus jelas ditandai sebagai data contoh. Sertakan variasi/template relevan dalam satu paket preview; jangan menyimpulkan semua template dari satu gambar bila batch mengubah banyak template.
- GIF/MP4 hanya wajib sebagai bukti bila yang dinilai adalah animasi aktual. GIF slideshow perbandingan layout statis tidak boleh disebut animasi mekanisme printer. Preview statis tetap PNG.
- Jika yang sedang dinilai mencakup tampilan sekaligus gerakan/audio, preview tetap wajib dan tidak boleh diganti hanya dengan APK.

### 10.3 Penilaian gerakan atau audio — APK pada gate uji perangkat
- APK debug wajib dibuat pada run yang memang disiapkan untuk meminta pengguna menilai gerakan atau audio aktual pada perangkat. APK harus benar-benar dapat dipasang dan memuat jalur uji PrintJob sintetis/kontrol uji; tidak boleh mensyaratkan Gift LIVE produksi, auto-print, atau aset eksternal yang belum tersedia.
- **Pengecualian tahap geometri-first yang dikonfirmasi pengguna 2 Januari 2027:** ketika pekerjaan masih memvalidasi bentuk permukaan kertas, kontinuitas sambungan, perspektif kartu, curl, dan sambungan mekanik melalui gambar diagnostik—dan pengguna belum diminta menilai gerakan pada HP—Actions menghasilkan PNG saja. Jangan membangun APK pada tahap ini.
- **Aturan Task 1 untuk gate uji perangkat:** sebelum pengguna diminta menilai gerakan aktual, satu run yang sama wajib menghasilkan APK debug dan PNG diagnostik yang relevan dari satu committed `VALIDATED_SOURCE_SHA`. APK harus memuat urutan foto lima scan, nama, bingkai, return printhead ke standby, dan feed kertas/kartu hingga berhenti di curl.
- Untuk audio, verifikasi bahwa file suara benar-benar masuk ke APK, dapat dipicu, terdengar pada perangkat, dan sinkron dengan gerakan/timeline yang dimaksud. Lulus compile/analyzer tidak membuktikan audionya terdengar benar.
- GIF/MP4 rekaman implementasi aktual boleh menjadi bukti tambahan untuk gerakan, tetapi tidak menggantikan APK. Penilaian kualitas gerak/audio pada HP tetap dilakukan melalui APK setelah gate perangkat dimulai.

### 10.4 Persyaratan pipeline dan penyerahan
- Tentukan sejak preflight apakah batch memerlukan tes otomatis saja, preview visual, APK, atau keduanya. Semua deliverable yang diwajibkan harus menjadi langkah dalam workflow/run gabungan yang memvalidasi SHA source yang sama.
- Jika workflow belum menghasilkan deliverable yang sesuai tahapnya, siapkan/perbaiki workflow sebelum memicu run. Tahap geometri-first memakai push PNG-only. Gate uji perangkat memakai commit M2 dengan penanda `[device-eval]` agar APK dan PNG dibuat dalam satu run.
- Hemat Actions dengan menggabungkan perubahan saling terkait dan variasi yang relevan ke satu batch/run. Ini bukan izin build APK untuk perubahan kecil yang tidak perlu penilaian perangkat.
- Sebelum membagikan, periksa artifact benar-benar ada, dapat diunduh, berisi jenis file yang benar, dan berasal dari SHA yang diuji. Berikan tautan unduhan langsung; tautan halaman Actions/repository saja tidak cukup.
- Bila deliverable gagal dibuat/diunggah, penilaian belum siap dilakukan. Jelaskan blocker; jangan menggantinya dengan klaim tes otomatis lulus.
- Catat batasan yang belum diuji. Jangan menyamakan tes lulus dengan hasil yang sudah diterima pengguna.

### 10.5 Cakupan preview artwork M2
- Review Free/Small memakai pola T1–T6 dan beberapa template nyata (target 4–6 variasi bila aset tersedia), bukan satu kartu saja.
- Komposisi Gift Large+ dan Dedication harus ditinjau untuk profil relevan yang diubah. Preview gerak harus memperlihatkan kertas dan kartu mengikuti jalur sampai zona curl, bukan hanya komposisi statis.
- Komposisi artwork M2 sudah menghasilkan preview statis aktual pada Actions Run #53 (ID `53171363760`): 15 PNG full-scene 1536×1624 untuk Free/Small T1–T6, Large+ 04–09, Dedication 10–12, dan satu contact sheet 1536×2707. Artifact `pfp-m2-visual-previews-53` (ID `18413843545`) tersedia melalui https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760. Preview berisi data contoh yang ditandai, bukan data LIVE. **Status komposisi statisnya DITERIMA pengguna pada 2 Januari 2027**; tes otomatis Run #53 (23 tes lulus) bukan persetujuan desain. Jangan mengulang generator/run ini hanya untuk menampilkan artifact yang sudah tersedia.

## 11. Kesederhanaan implementasi

Urutan pilihan solusi:

1. Gunakan aset sumber yang sudah benar.
2. Gunakan data konfigurasi yang sudah ada/terverifikasi.
3. Gunakan Canvas 2D dan raster yang dipersiapkan.
4. Gunakan clipping dan transformasi standar.
5. Tambahkan teknik lebih rumit hanya bila pendekatan sebelumnya terbukti tidak dapat memenuhi kebutuhan.

Jangan memilih teknologi karena terlihat canggih. Sebelum menerima teknik baru, jelaskan masalah spesifik yang diselesaikannya, biaya implementasi, dampak performa, dan cara mengujinya. Bila solusi tidak bisa dibuktikan atau terlalu rumit untuk manfaatnya, pilih metode yang lebih sederhana.

## 12. Hal yang belum boleh diasumsikan

Sampai diperiksa langsung, hal berikut belum ditetapkan sebagai fakta implementasi:

- Path final aset runtime setelah file terpilih disalin ke repository.
- Dimensi, DPI/resolusi, dan batas pixel final tiap artwork.
- Koordinat final setiap layer dan mekanisme printer.
- Durasi angka pasti untuk setiap fase.
- Batas cache/bitmap final.
- Apakah layer tertentu sudah menyatu atau masih terpisah.
- Apakah satu bentuk clipping cukup untuk setiap template.

Isi bagian yang belum diketahui setelah inspeksi dan pengujian, bukan dengan tebakan.


---

## 13. Sistem gift, coin, dan aturan antrean cetak

Bagian ini mengatur perilaku bisnis di atas arsitektur satu queue/consumer/renderer. Prioritas utama ditentukan oleh harga satu gift individual dari tertinggi ke terendah; FIFO hanya menjadi pemecah seri ketika harga satu gift sama.

### 13.1 Normalisasi event Gift dan konektor LIVE

- Sumber koneksi yang dipilih adalah `piratetok_live 0.2.1`. Semua tipe dan payload paket harus berhenti di satu adapter `TikTokLiveConnector`; logika PFP memakai model internal.
- Adapter menormalisasi identitas gift, kuantitas, combo, waktu/urutan penerimaan, dan metadata transport. `GiftStreakTracker` menghitung delta dari `repeatCount` kumulatif; jangan menjumlahkan nilai kumulatif berulang kali.
- Identitas yang tersedia harus tetap terpisah: `commonMsgId`, `commonLogId`, `giftLogId`, `responseMessageMsgId`, `pushFrameLogId`, dan `orderId`. Jangan menyatukan field yang berbeda cakupan.
- `groupId` mengaitkan update combo; bukan ID pesan universal. `orderId` bukan ID setiap update combo. Jangan memakai timestamp, pengirim, nama gift, harga, `groupId`, atau `orderId` sebagai fallback ID pesan.
- **Gate produksi tetap fail-closed:** `commonMsgIdVerified=false`. Selama false, event Gift LIVE tidak boleh membuat PrintJob atau auto-print. Keunikan ID dalam satu sesi belum membuktikan ketahanan terhadap replay/retransmisi/reconnect. Perubahan gate memerlukan bukti dan keputusan pengguna terpisah.
- Harga/tier Gift dihitung dari harga Coins satu gift individual, bukan total combo. Untuk region Indonesia, harga hanya sah bila `giftId` sama, harga katalog regional positif, dan nilai event per-unit cocok persis. Region lain fail-closed; `panelPriceVerified=false`. Rincian pemetaan harga ada di §13.2.
- Gunakan satu kontrak internal `LiveConnector` untuk status koneksi, event, penghentian, dan error. Hanya satu konektor aktif. Perubahan provider memerlukan adapter/pemetaan baru, bukan perubahan ke mesin cetak atau queue.
- Disconnect jaringan biasa tidak boleh diperlakukan sebagai akhir LIVE. Hanya sinyal akhir sesi yang eksplisit boleh menutup room dan membersihkan state sesi sesuai kontrak penyimpanan.
- Pengamat LIVE adalah alat diagnostik saja; hasil observasi tidak membuka gate produksi dan tidak boleh membuat PrintJob.

### 13.1.6 Aturan Free Event dan Like — keputusan pengguna dan implementasi M1 terbaru 1 Januari 2027

**Keputusan pengguna yang berlaku:**
- Join, Follow, Share, dan Comment masing-masing paling banyak satu klaim cetak per penonton untuk setiap kategori dalam satu sesi LIVE. Penonton yang sama tetap boleh mendapat klaim untuk kategori lain.
- Like dihitung dari total Like sesi. Setiap 100 Like total (100, 200, 300, ...) menghasilkan satu milestone. Lompatan total harus menghasilkan seluruh milestone yang dilewati satu kali; total berulang atau turun tidak memicu ulang.
- Lima kategori memiliki sakelar independen: Join, Follow, Share, Comment, Like. Semua default OFF.
- Identitas mentah penonton tidak boleh disimpan atau diteruskan keluar adapter.

**Implementasi saat ini di main:**
- NormalizedLiveActivityEvent membawa viewerSessionHash, bukan ID mentah, username, nama tampilan, atau teks komentar. Adapter menghitung SHA-256 atas room ID dan viewer ID. Ini pseudonimisasi, bukan anonimisasi kriptografis.
- SQLite schema saat ini version 4. Migrasi mempertahankan konfigurasi master Free lama dan membentuk lima kolom sakelar independen.
- LiveSessionManager memproses stream activity melalui satu jalur berurutan dan mengirim hasil komit.
- Free job memakai PrintJobKind.freeActivity dengan ID stabil dan profil tetap 01_free_classic; Free job disimpan ke tabel print_jobs.
- Klaim viewer/progress Like dan penyimpanan Free PrintJob terjadi dalam transaksi SQLite yang sama. Ini menutup celah lama ketika klaim sudah tersimpan tetapi request hanya berada pada stream memory.
- Pengaturan disediakan melalui UI Pengaturan Flutter dan AppSettingsRepository; aplikasi Android memakai SqliteAppSettingsRepository yang membungkus store SQLite.
- Tes core mencakup klaim per kategori, deduplikasi, missing viewer identity, milestone/lompatan/out-of-order, OFF, reset LIVE, persistensi job setelah restart, queue cap, serta migrasi v3→v4.
- Tes UI dan adapter SQLite Flutter dibedakan: widget test menggunakan repository in-memory; persistensi adapter diuji pada tes async terpisah memakai SQLite FFI.

**Perilaku OFF dan queue penuh yang sekarang diterapkan:**
- Bila kategori Free OFF, klaim Join/Follow/Share/Comment tetap dicatat; progress Like tetap diperbarui. Tidak ada PrintJob untuk event/milestone tersebut, dan mengaktifkan kategori kemudian tidak mencetak ulang yang terlewat.
- Bila kapasitas Free tidak cukup, job baru ditolak dan tidak dibuat. Klaim/progress yang sudah diperbarui tetap dikonsumsi; tidak ada retry otomatis saat kapasitas kosong.
- Perilaku di atas adalah perilaku source dan tes saat ini. Jangan mengubahnya secara diam-diam saat mengerjakan queue atau UI.

**Keterbatasan yang tetap berlaku:**
- Hash deterministik SHA-256 adalah pseudonim; jangan menyebutnya anonimisasi atau mustahil ditebak. Jangan menulis ID pengguna mentah.
- Free PrintJob persisten bukan berarti ada consumer produksi. Tidak ada auto-print.
- commonMsgIdVerified=false tetap untuk jalur Gift LIVE dan tidak dapat dibuka oleh setting Free.

### 13.1.7 Segmentasi lembar Free/Small — keputusan pengguna dan integrasi logis PrintJob 1 Januari 2027

**Aturan yang dikonfirmasi:**
- T1/T2 berkapasitas 4 kartu; T3/T4 berkapasitas 5; T5/T6 berkapasitas 6. Artwork/geometri tidak boleh diubah.
- Kartu yang tersedia langsung ditempatkan; lembar parsial tetap terbuka.
- Lembar penuh ditutup/digulung.
- Gift Large/Very Large/Super mengakhiri lembar Free/Small yang masih parsial dan ditempatkan pada lembar mandiri.
- LIVE berakhir menutup lembar Free/Small yang masih terbuka.
- Pada lembar baru, hitung job Free/Small berurutan yang tersedia (termasuk job yang akan ditempatkan): 1–4 memilih kapasitas 4, 5 memilih kapasitas 5, dan 6+ memilih kapasitas 6.
- Untuk kapasitas tersebut, pilih salah satu dari dua layout yang tersedia dengan peluang 50:50 sekali ketika lembar baru dibuka. Pilihan dikunci selama lembar tersebut; jangan mengacak ulang per kartu atau per frame.

**Implementasi saat ini:**
- PrintJobSheetSegmenter menerima satu daftar PrintJob menunggu yang sudah diurutkan oleh pemanggil; ia mengubah Gift Free/Small menjadi assignment lembar tanpa membuat queue kedua.
- Free dan Gift Small dipetakan menjadi slot pada template T1–T6. Large/Very Large/Super mendapat sheet standalone dan menutup sheet parsial.
- Pilihan layout 50:50 ditentukan saat lembar baru dibuka, lalu template dan kapasitas menetap pada sheet tersebut.
- Tes mencakup kapasitas, pemilihan pasangan, lembar parsial, slot terakhir, preemption oleh Large+, akhir LIVE, dan assignment dari daftar PrintJob terurut.

**Batas yang tetap berlaku:**
- Pemanggil masih harus memberikan daftar PrintJob dalam urutan dispatch yang benar. Belum ada scheduler/prioritas runtime atau consumer yang memanggil segmenter sebagai bagian pencetakan.
- Assignment belum disimpan sebagai state produksi dan belum menggerakkan renderer, penggulung, atau printer fisik.
- Jangan membangun queue/consumer kedua.

### 13.2 Perhitungan nilai coin

- Penentuan tier gift menggunakan nilai koin untuk satu gift individual (individualCoinPrice), sesuai jejak field yang ditemukan pada APK lama dan rentang default yang diberikan pengguna.
- Jumlah pengulangan/combo (repeatCount) tidak boleh otomatis menaikkan tier. Nilai satu gift dan jumlah gift dalam combo adalah dua hal berbeda; kuantitas diproses terpisah setelah adapter menghitung delta event dengan benar.
- Nilai coin yang sudah berupa total event tidak boleh dikalikan lagi. Jangan menjumlahkan nilai kumulatif repeatCount berulang kali.
- Source PirateTok 0.2.1 mengeluarkan `giftId` dan `gift.diamondCount` per satu unit; `diamondTotal` dibentuk dari nilai itu × `repeatCount`. Simpan `diamondCount` sebagai nilai sumber mentah per-unit, bukan total combo atau total Diamonds payout.
- Kebijakan resmi TikTok membedakan Coins yang digunakan viewer untuk mengaktifkan Gift dari Diamonds yang dipakai untuk mengukur popularitas/creator. Karena itu event `diamondCount` tidak diterima hanya berdasarkan nama field; ia harus dicocokkan dengan katalog berdasarkan `giftId` dan nilai per-unit.
- Untuk region Indonesia, dokumentasi teknis web-player ReelShift (16 Oktober 2026) menjelaskan bahwa field katalog TikTok `diamond_count` adalah harga viewer Coins yang ditampilkan pada panel. Katalog harga regional BeetGames (diperbarui 29 Desember 2026) secara independen mencantumkan harga Coins yang sama untuk gift sampel. Kedua situs hanya menjadi bukti semantik/pembanding dan bukan dependency runtime.
- Tiga sampel lama cocok 3/3 berdasarkan `giftId`, nilai mentah event per-unit, katalog resmi TikTok, dan katalog Indonesia: Caterpillar Chaos (`17359`) 149 Coins; Blow a kiss (`10716`) 1 Coin; Nusantara Coin (`1546655`) 1 Coin. Ini cukup untuk mengonfirmasi pemetaan field pada region `ID`, bukan bukti bahwa panel akun pengguna sendiri direkam. `panelPriceVerified` tetap false dan berbeda dari `coinPriceSemanticsVerified`.
- `TikTokGiftCoinPriceCatalog` memakai satu request global resmi `GET /webcast/gift/list/` tanpa `room_id`, profil browser yang terbukti, batas streaming keras 8 MiB, timeout, parser fail-safe, penolakan harga nonpositif/ID ganda, dan cache 24 jam. Runtime tidak memakai API katalog pihak ketiga, API key, proxy, atau sign-server.
- `coinPriceSemanticsVerified` hanya diaktifkan untuk katalog region `ID`. Region lain tidak otomatis diperlakukan sebagai Coin price tanpa bukti regional tersendiri. Factory memerlukan `giftId` yang sama, harga positif, nilai event per-unit positif yang sama persis, serta basis bukti harga yang sah.
- Katalog sudah dihubungkan ke `LiveSessionManager.open()` dan factory default. Manager tetap menetapkan `commonMsgIdVerified=false`; jadi harga/tier yang siap pada factory tidak berarti event diterima ke SQLite atau PrintJob produksi dibuat. Tidak ada auto-print.
- Probe resmi Indonesia 1 Januari 2027 pada branch `diagnostics/gift-coins-regional-catalog-20270101`, commit `8605bf396124d90351238e4ebce69ffa26c12053`, menghasilkan HTTP 200, `status_code=0`, JSON valid 3.906.705 byte, 897 baris gift, 889 ID harga positif tunggal, dan 4 ID ganda yang dikecualikan. Probe tidak diulang saat batch integrasi.
- Nilai harus berupa bilangan bulat yang sah. Nilai 0 dan event Free/Like tidak masuk ke empat rentang gift berbayar ini; event gratis mengikuti aturan Free yang terpisah.
- Penentuan tier, kuantitas job, dan prioritas antrean harus disimpan sebagai keputusan yang terpisah. Jangan menggunakan total combo untuk mengubah tier individual tanpa keputusan baru.

### 13.3 Threshold coin dan pemetaan gift

**Nilai bawaan yang DISETUJUI pengguna pada 31 Desember 2026:**

| Tingkatan gift | Nilai satu gift |
|---|---:|
| Gift Kecil | 1–49 koin |
| Gift Besar | 50–299 koin |
| Gift Sangat Besar | 300–499 koin |
| Gift Super Besar | 500 koin ke atas |

**Pemetaan template utama yang sudah diverifikasi dari metadata layout v2:**

| Tingkatan gift | `tier` pada layout | Template A | Template B | Dedication pendamping |
|---|---|---|---|---|
| Gift Kecil (1–49) | `small` | `02_small_rose` | `03_small_ribbon` | — |
| Gift Besar (50–299) | `large` | `04_large_spotlight` | `05_large_comet` | `10_dedication_large` |
| Gift Sangat Besar (300–499) | `very_large` | `06_very_large_emerald` | `07_very_large_diamond` | `11_dedication_very_large` |
| Gift Super Besar (500+) | `super` | `08_super_ruby_crown` | `09_super_ruby_flourish` | `12_dedication_super` |

- Free menggunakan satu template tetap: `01_free_classic`; bukan bagian dari empat undian gift berbayar.
- Pilih satu dari dua template utama secara acak dengan peluang seimbang untuk **setiap kartu individual** yang dibuat, bukan satu pilihan untuk seluruh lembar gabungan. Simpan ID template yang terpilih pada data kartu/PrintJob agar tidak berubah selama render.
- Dedication Large/Very Large/Super adalah halaman tambahan tetap yang cocok dengan tingkatannya; dedication bukan pilihan ketiga dan tidak ikut diacak. Profil utama Large+ harus selesai lebih dahulu, lalu halaman dedication sesuai urutan yang ditemukan pada APK lama.
- Dasar pemetaan adalah field `tier` pada layout JSON. Paket menyediakan 9 artwork utama (1 Free + 8 gift berbayar) dan 3 artwork dedication. Seluruh 12 WebP runtime paket v2 cocok byte-per-byte dengan 12 artwork yang tertanam di APK lama.

**Pengecualian geometri dan teks yang sudah disetujui — jangan tertimpa metadata arsip:**
- `04_large_spotlight` memakai artboard khusus **1640 × 1500**, area footer **390 px**, dan baseline Follow **1436 px**. Geometri ini telah diterima pengguna; APK lama juga memuat tiga nilai geometri tersebut.
- JSON `04_large_spotlight` pada ZIP v2 saat ini menyebut 1640 × 1390, footer 260 px, dan baseline Follow 1330 px. Angka arsip itu tidak boleh menggantikan geometri khusus yang telah disetujui. Terapkan override khusus saat layout dinormalisasi.
- Gratitude `04_large_spotlight` memakai ukuran dasar 104 px dan minimum **96 px** sesuai persetujuan terdahulu. JSON v2 memang mencantumkan `min_font_size_px: 96`, tetapi string `fit` masih menyebut `wrap_then_scale_min_88`; saat membaca JSON, gunakan angka `min_font_size_px` yang eksplisit dan selaraskan aturan fit ke minimum 96. Jangan turunkan ke 88.
- Untuk profil lain, gunakan konfigurasi layout masing-masing; jangan menerapkan ukuran `04_large_spotlight` ke semua Large+.

**Audit tipografi layout v2 dan font runtime:**
- Semua 12 artwork WebP pada paket v2 sama byte-per-byte dengan aset yang tertanam di APK lama. Perubahan keluarga font berada di metadata JSON, bukan di gambar artwork.
- JSON v2 mengganti Roboto Serif menjadi Noto Serif Display untuk nama/Gratitude dan Roboto menjadi Noto Sans Display pada Follow. Ini hanya perubahan metadata paket v2; pengguna menegaskan Noto sebelumnya sengaja diganti karena terlalu tipis dan kurang jelas saat dicetak. **Noto bukan pilihan font yang disetujui untuk pembangunan ulang.**
- Ekstraksi `FontManifest.json` dari APK lama membuktikan aplikasi lama memakai `Roboto Serif` (normal + italic) dan `Roboto` variable. File yang tertanam: `RobotoSerif-Variable.ttf`, `RobotoSerif-Italic-Variable.ttf`, dan `Roboto-Variable.ttf`.
- Sumbu Roboto Serif: `wght` 100–900, `wdth` 50–150, `opsz` 8–144, `GRAD` -50–100. Roboto: `wght` 100–900 dan `wdth` 75–100. Sumbu `GRAD` dapat menambah bobot visual tanpa mengubah lebar huruf/line fit; gunakan bila perlu untuk cetak.
- **Rekomendasi awal untuk koreksi pengguna, belum keputusan final:** Roboto Serif Variable untuk nama dan Gratitude, mulai bobot 700 (uji kisaran 650–750) dan grade positif ringan jika hasil cetak masih tipis; Roboto Variable untuk Follow/label kecil, mulai bobot 600–700. Hindari Light/Thin dan bobot regular 400 pada teks yang akan dicetak. Gunakan italic Roboto Serif hanya pada bagian yang memang perlu miring.
- Rekomendasi ini memakai dua keluarga font yang sudah ada di APK lama. Saat integrasi, ambil font dari sumber resmi Google Fonts dan sertakan lisensinya; jangan mengandalkan font sistem HP atau mengunduh saat runtime. Uji ketajaman/ketebalan pada raster akhir dan kertas sebelum mengunci bobot.
- Keluarga font, ketebalan, dan ukuran adalah tiga hal terpisah. Untuk `04_large_spotlight`, minimum Gratitude **96 px** tetap berlaku; jangan menurunkannya menjadi 88 px karena string `fit` di JSON v2.



Rentang ini adalah nilai bawaan, bukan batas permanen. Pengguna harus bisa mengubahnya sendiri melalui menu **Pengaturan** tanpa mengubah kode atau meminta pembuatan APK baru untuk setiap perubahan.

**Kebutuhan Pengaturan threshold:**
- Tampilkan tiga batas atas yang dapat diedit: batas atas Gift Kecil (default 49), Gift Besar (default 299), dan Gift Sangat Besar (default 499). Batas bawah setiap tingkatan dihitung otomatis agar tidak ada celah; Gift Super Besar selalu dimulai satu angka di atas batas atas Gift Sangat Besar.
- Tampilkan rentang efektif semua tingkatan secara langsung setelah angka diubah.
- Simpan konfigurasi secara lokal di perangkat dan pertahankan nilainya setelah aplikasi ditutup atau HP dinyalakan ulang; pengaturan tetap dapat digunakan tanpa internet.
- Sediakan tindakan untuk mengembalikan semua batas ke nilai bawaan.
- Validasi agar nilai berupa bilangan bulat positif dan urut menaik. Tolak penyimpanan bila batas sama, menurun, tumpang tindih, atau membuat rentang tidak sah.
- Nilai bawaan harus terisi otomatis pada pemasangan pertama atau ketika pengguna memilih pulihkan bawaan.
- Perubahan ambang di Pengaturan tidak memerlukan perubahan kode atau pembaruan APK.

**Pemilihan template sederhana dan ringan:**
- Setiap tingkatan gift berbayar memiliki tepat dua template kartu.
- Untuk setiap kartu individual yang perlu memakai template dari suatu tingkatan, pilih salah satu dari dua ID template tersebut secara acak dengan peluang seimbang (sekitar 50:50).
- Lakukan pemilihan satu kali saat pekerjaan dibentuk, lalu simpan ID template terpilih di data pekerjaan. Jangan mengacak ulang pada setiap frame atau setiap kali layar digambar.
- Pilihan yang sama boleh terulang berturut-turut. Tidak perlu riwayat pemakaian, sistem anti-pengulangan, pengocokan daftar, atau proses acak yang lebih rumit.
- Proses acak hanya memilih ID dari dua template yang sudah tersedia; tidak membuat artwork baru atau menambah kerja gambar. Kedua template tetap dimuat/cache mengikuti aturan memori yang sama seperti aset lain.

**Pemetaan terpisah yang masih harus ditelusuri:**
- Bagaimana gift tertentu dari katalog TikTok diterjemahkan ke individualCoinPrice dan salah satu dari empat tingkatan.
- Apakah aplikasi lama memiliki pengecualian per gift (GiftTierOverrides), dan bagaimana aturan pengecualian tersebut bekerja.
- Pemetaan dua ID template utama per tingkatan sudah selesai dan dirinci pada tabel di atas; integrasi aset serta pengujian pemilihan acak di APK masih diperlukan.
- Perlakuan kuantitas gift/combo menjadi jumlah print job atau isi lembar cetak.

Periksa tabel dan validasi agar tidak ada rentang bertumpang tindih atau celah. Default threshold di atas sudah ditetapkan pengguna; jangan menanyakannya ulang atau menggantinya dengan angka yang ditemukan/tidak ditemukan dalam APK.

### 13.4 Prioritas antrean

**DITETAPKAN PENGGUNA — 31 Desember 2026:**
- Prioritas berdasarkan **harga coin satu gift individual (individualCoinPrice)**, bukan jumlah seluruh combo atau total event.
- Selama masih menunggu, gift dengan harga satuan paling tinggi dicetak lebih dahulu. Gift dengan harga lebih rendah mengikuti urutan prioritas di bawahnya. Artinya, urutan job gift berbayar adalah dari harga satuan tertinggi ke terendah.
- Kartu gratis (Free) berada di bawah semua gift berbayar yang masih menunggu. Job Free baru boleh dipilih untuk dicetak ketika tidak ada lagi job gift berbayar yang menunggu. Dengan begitu, kartu gratis tetap mendapat giliran setelah antrean gift berbayar yang sedang menunggu selesai.
- Bila gift berbayar baru masuk ketika job Free masih menunggu tetapi belum mulai dicetak, gift berbayar itu harus didahulukan.
- Kuantitas/combo tetap dihitung terpisah. repeatCount delta menentukan berapa unit baru yang diterima; kuantitas tidak menaikkan harga satu gift dan tidak mengubah tier/prioritas unit tersebut.
- Jika dua atau lebih gift memiliki harga satuan yang sama, gunakan FIFO: gift yang diterima lebih dahulu dicetak lebih dahulu di antara gift dengan harga sama.
- Job yang sudah mulai dicetak harus diselesaikan sampai tuntas. Gift berprioritas lebih tinggi yang datang saat cetakan berlangsung tidak boleh memotong atau membatalkan job aktif; setelah job aktif selesai, consumer memilih job menunggu dengan prioritas tertinggi.
- Sistem tetap memakai satu queue dan satu consumer. Prioritas hanya mengatur job mana yang dipilih berikutnya; jangan membuat consumer paralel.

**Konsekuensi yang perlu dipahami:** jika gift berbayar terus datang sehingga antrean gift tidak pernah kosong, job Free dapat tertunda. Ini mengikuti aturan bahwa semua gift yang menunggu harus dicetak lebih dahulu.

**Hal yang masih harus diverifikasi:**
- Nilai individualCoinPrice tetap harus divalidasi dari giftId dan katalog/panel. Jangan mengurutkan dengan angka diamondCount sebelum kecocokan harga coin terbukti.

Jangan menambahkan aging, banyak lane, worker paralel, atau algoritma penjadwalan kompleks. Mulai dari satu queue prioritas sederhana yang menyortir job gift berbayar berdasarkan harga satuan menurun dan menempatkan Free paling akhir.

### 13.5 Duplikasi, event invalid, dan kestabilan antrean

- ID event yang sama hanya boleh menghasilkan satu keputusan/job, termasuk saat koneksi sumber mengirim ulang event. Pada integrasi PirateTok, verifikasi dahulu apakah payload mentah memuat ID yang stabil; `TikTokEvent` sendiri hanya memiliki `type`, `data`, dan `roomId`. `GiftStreakTracker` melacak combo dengan `groupId`, bukan ID event unik, sehingga tidak menggantikan deduplikasi permanen.
- Event invalid, tidak dikenal, atau tanpa data coin yang dapat diverifikasi tidak boleh diam-diam menghasilkan cetakan dengan profil yang salah.
- Catat alasan penolakan secara ringkas untuk diagnosis; jangan menyimpan log tanpa batas.
- Queue harus tetap terbatas agar lonjakan event tidak menghabiskan RAM. Batas dan perilaku saat penuh harus ditentukan dari kebutuhan nyata, serta tidak boleh membuang job secara diam-diam.
- Status source saat ini: tabel print_jobs menyimpan PrintJob gift dengan queueSequence AUTOINCREMENT. getPrintJobs membaca sequence ASC; ini hanya urutan masuk, bukan scheduler prioritas. Belum ada batas kapasitas, dispatcher, atau consumer produksi. Jangan mengartikan tabel ini sebagai antrean produksi yang sudah aktif.
- FreePrintRequest dan FreeSmallSheetSegmenter sudah ada pada core, tetapi belum menghasilkan/menempatkan PrintJob persisten. Integrasi ke model PrintJob dan satu tabel/queue menjadi pekerjaan berikutnya. Jangan membuat queue kedua untuk Free.
- Status minimal job: diterima/validasi, menunggu, aktif dicetak, selesai, atau gagal/dibatalkan. Hindari sistem status yang berlebihan.
- Setelah job selesai/gagal, consumer mengambil job prioritas tertinggi berikutnya sesuai aturan.
- Jangan mengubah urutan prioritas karena urutan render, urutan callback, atau waktu selesai proses async.

### 13.6 Tes wajib untuk aturan gift dan queue

Tes logika lokal yang deterministik wajib mencakup:
1. Gift dengan harga satuan lebih tinggi harus dipilih sebelum gift dengan harga satuan lebih rendah ketika keduanya masih menunggu.
2. Job Free tidak boleh dipilih selama masih ada job gift berbayar yang menunggu; Free dipilih setelah seluruh gift berbayar yang menunggu selesai.
3. Gift berbayar yang datang ketika Free masih menunggu tetapi belum aktif harus mendahului Free.
4. Dua gift dengan harga satuan sama diproses FIFO: yang diterima lebih dahulu dipilih lebih dahulu di antara job dengan harga sama.
5. Jika gift lebih mahal datang saat kartu sedang dicetak, job aktif tetap selesai dan tidak dipotong; sesudahnya gift dengan prioritas tertinggi dari antrean yang tersisa dipilih berikutnya.
6. Event duplikat tidak membuat job/cetakan kedua.
7. Nilai coin tidak dihitung dua kali dan total tidak keliru dikalikan kembali.
8. Kuantitas/combo ditangani sebagai jumlah unit baru, bukan sebagai harga individual untuk tier/prioritas.
9. Batas setiap threshold diuji tepat di bawah, pada, dan di atas nilai batas.
10. Rentang threshold tidak tumpang tindih dan tidak memiliki celah yang tidak disengaja.
11. Gift tidak dikenal atau payload invalid tidak memicu cetakan yang salah.
12. Lonjakan antrean tidak menyebabkan kehilangan job diam-diam atau pertumbuhan memori tanpa batas.
13. Kegagalan satu job tidak merusak job berikutnya dan consumer kembali mengambil job sesuai prioritas.

Tes tersebut adalah tes logika lokal yang deterministik; jangan memerlukan GitHub Actions untuk setiap variasi kasus.

Cakupan Free/Like dan segmentasi yang sudah ada pada main:
- Join/Follow/Share/Comment: klaim per viewerHash dan kategori, duplikasi, actor hilang, setting OFF, serta reset hanya setelah LIVE berakhir.
- Like: total sesi pada 100/200/300; lompatan beberapa milestone, total berulang/turun, dan perilaku saat OFF.
- Sheet: lembar parsial tetap terbuka; pengisian slot terakhir; kapasitas T1–T6; Large+ berdiri sendiri dan menutup sheet parsial; endLive menutup lembar terbuka.
- Adapter: viewerSessionHash pseudonim; ID mentah dan teks komentar tidak diteruskan.
- Integrasi manager: hasil Free disalurkan melalui stream; tes harus menunggu hasil stream secara asynchronous, bukan menganggap drain() menunggu delivery ke subscriber.
- Cakupan itu tidak membuktikan FreePrintRequest sudah dipersistenkan sebagai PrintJob, queue scheduler/consumer, perilaku printer fisik, SQLite Android, atau auto-print.



## 14. Roadmap resmi pembangunan ulang — batas kerja, kontrak, dan dependensi

Urutan milestone tetap M1 → M2 → M3 → M4 → M5 → M6. Revisi ini memperjelas siapa yang membuat komponen, siapa yang menyediakan data, dan bagaimana setiap milestone dapat diuji tanpa menunggu milestone yang belum menjadi dependensinya.

**Prinsip wajib lintas milestone:**
- Satu print queue, satu consumer produksi, satu mesin/renderer Canvas, satu controller/timebase animasi, satu pemutar video, dan satu pengelola audio.
- M2 harus dapat diuji mandiri dengan satu PrintJob contoh dan katalog media uji. M2 tidak boleh menunggu queue M3 atau UI impor M4.
- M3 mengonsumsi mesin M2 dan wajib menghasilkan status siklus hidup job yang stabil untuk M4. M3 tidak membuat video/audio runtime.
- M4 menghubungkan katalog media persisten dan UI impor ke pemutar M2, serta status job M3 ke pilihan video. M4 tidak menulis ulang engine atau membuat pemutar/manager kedua.
- Tidak ada media uji yang menjadi konten permanen APK rilis. Video produk berasal dari file yang diimpor pengguna.
- commonMsgIdVerified=false tetap berlaku sampai bukti dan persetujuan terpisah memenuhi pengaman identitas. Tidak ada PrintJob Gift produksi dari LIVE dan tidak ada auto-print sebelum gerbang dibuka.

### M1 — Kunci kebutuhan dan siapkan fondasi aplikasi

**Tujuan:** menutup aturan produk, data, aset, dan kontrak lintas komponen agar M2–M4 tidak harus menebak keputusan atau menunggu bahan yang seharusnya belum diperlukan.

**Status saat penutupan M1 (1 Januari 2027):** M1 selesai dengan fondasi data/PrintJob Free, kapasitas queue, segmentasi logis, konektor LIVE dengan gate fail-closed, fondasi Flutter/Android, serta kontrak video/audio. Pengguna menyetujui standar impor video pada tanggal tersebut. Pada saat snapshot penutupan M1 dibuat, audit awal M2 selesai dan implementasi source M2 belum dimulai. Kalimat terakhir itu adalah catatan historis, bukan status M2 saat ini. Untuk status implementasi terbaru, lihat `CURRENT_STATE.md` pada branch `project-notes`.

**Bagian M1 yang telah selesai:**
- Aset visual dan layout yang disetujui sudah dipetakan: Free/Small T1–T6 v3, Large+/Dedication v2, latar statis resmi, dan mekanisme v4.
- Threshold gift default dan pasangan template ditetapkan. Audit GiftTierOverrides warisan APK selesai sampai batas bukti; konfigurasi override yang tidak dapat dipulihkan tidak boleh dikarang.
- Sumber LIVE PirateTok 0.2.1 telah diadaptasi ke model internal. Enam ID transport tetap dipisahkan; katalog Coins Indonesia terintegrasi dengan batas bukti langsung yang dijelaskan pada §13.2.
- Core Free/Like, lima toggle, transaksi atomik, satu model PrintJob Gift/Free, kapasitas queue, dan segmentasi logis PrintJob telah dibuat.
- Fondasi Flutter/Android minimal telah dibuat. UI Pengaturan memuat lima toggle Free dan pengaturan kapasitas; SQLite adapter produksi digunakan aplikasi; analyzer, tes, dan build debug berhasil pada Actions #41.
- Pemeriksaan aktual Library dan repository untuk media telah dilakukan: belum ada video pendamping atau efek suara printer. Rekaman LIVE yang ada hanya referensi visual mekanisme dan track audio AAC-nya bukan efek printer.

**Kontrak media yang sudah disepakati untuk M2–M4:**
- Video bukan konten permanen yang ditentukan developer. Pengguna akan memasukkan/mengelola video melalui Pengaturan pada M4; video disimpan lokal.
- Tersedia slot video default dan empat slot tier gift: Small, Large, Very Large, Super.
- Default berulang ketika tidak ada Gift PrintJob aktif. Video tier berganti ketika Gift PrintJob benar-benar mulai dicetak; job yang menunggu tidak mengganti video. Bila gift berikutnya langsung aktif, pemutar beralih ke tier berikutnya tanpa kedip ke default. Free job dan idle memakai video default.
- Audio bawaan video dibisukan secara default agar tidak bertabrakan dengan efek suara printer.
- M2 membangun satu pemutar 16:9 dan kontrak katalog media; tes memakai file/katalog sementara yang bukan konten produk dan tidak masuk APK rilis. M4 membuat UI impor/pengelolaan dan katalog persisten pada kontrak yang sama.
- Suara printer harus natural/berkualitas dan sinkron dengan fase mekanisme dari satu timeline. SoundPool adalah kandidat untuk efek pendek, bukan pilihan wajib bagi suara panjang/kontinu. Pemilihan backend final mengikuti durasi, ukuran, latensi, dan uji perangkat setelah gerakan M2 tersedia.
- Belum ada file video pengguna atau file audio printer. Ketidaktersediaan file tersebut tidak menghalangi pembangunan kontrak dan runtime M2: player diuji dengan fixture sementara; efek suara M2 dimulai dengan sampel uji lalu sumber final yang berlisensi dipilih setelah fase gerakan diukur.

**Penutupan M1 — selesai pada 1 Januari 2027:**
- Inventaris Library/repository memastikan belum ada video pendamping atau efek suara printer. Rekaman LIVE hanya referensi visual mekanisme; audionya bukan efek printer.
- Pengguna menyetujui standar impor MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, target sekitar 2 Mbps; AAC-LC opsional dan dibisukan; file non-16:9 memakai contain/letterbox; file tidak kompatibel ditolak tanpa transcode otomatis.
- Video pengguna akan diimpor dan dikelola melalui Pengaturan M4, bukan dibundel permanen. M2 membangun player satu-decoder dengan fixture uji sementara yang dikeluarkan dari APK rilis.
- Suara printer natural dan sinkron akan dikerjakan bersama gerakan pada M2 setelah timeline nyata tersedia. SoundPool hanya kandidat untuk efek pendek; backend final mengikuti durasi/pola suara dan uji perangkat.
- File video/audio final tidak diperlukan untuk memulai M2; kekosongan aset final adalah penundaan yang disetujui dan bukan blocker.
- Pemeriksaan replay/reconnect/reuse identitas Gift LIVE tetap ditunda ke pengujian APK/perangkat; commonMsgIdVerified=false tidak berubah.
- Tidak ada lagi pertanyaan atau blocker media M1 yang menahan M2. Perubahan dokumentasi ini tidak memerlukan GitHub Actions.

**Hasil M1 yang tersedia:** satu kontrak PrintJob Gift/Free dan penyimpanan Free/Like atomik; kapasitas queue; segmentasi Free/Small 4/5/6 dan Large+ standalone; lima toggle Free; fondasi Flutter/Android tervalidasi; spesifikasi media yang memisahkan player M2 dari impor M4.

**M1 selesai bila:** pengguna telah mengonfirmasi standar impor/penampilan video, kontrak job dan aturan bisnis tersedia, player M2 terpisah dari importer M4, kebutuhan sinkronisasi audio M2 jelas, dan seluruh penundaan lintas-milestone tercatat tanpa blocker tersembunyi. **Kriteria ini terpenuhi pada 1 Januari 2027.**

### M2 — Bangun satu mesin cetak, gerakan, dan runtime media

**Tujuan:** menghasilkan mesin satu-kartu yang nyata dan dapat dinilai melalui APK, termasuk kemampuan pemutaran video dan suara yang mengikuti gerakan.

**Input dari M1:** artwork/geometry yang sudah disetujui, PrintJob schema, profil kartu, keputusan media di atas. M2 tidak membutuhkan queue produksi, koneksi LIVE, UI impor, atau koleksi video final pengguna.

**Urutan kerja dalam M2:**
1. Buat satu mesin Canvas 2D, satu controller/timebase, satu ticker, dan satu renderer untuk seluruh profil kartu.
2. Rancang dan implementasikan dari nol gerakan standby, crossbar-slider, printhead, cahaya, scan, jeda, return, feed kertas/kartu ke curl, serta reveal kartu dan Dedication. Untuk Task 1, return printhead ke standby wajib termasuk dalam task dan APK uji Task 1. **Wajib koordinasikan rancangan gerakan dengan pengguna dan dapatkan persetujuan eksplisit sebelum menetapkan atau mengimplementasikan lintasan, urutan, kecepatan, akselerasi, durasi, jeda, maupun batas gerak. Jangan menentukan parameter gerakan sendiri atau memakai kembali hasil/run dari akun GitHub yang terkena suspend sebagai referensi.** Geometri, anchor, ukuran aset, dan layout yang telah disetujui tetap dipertahankan; persetujuan gerakan tidak membuka ulang persetujuan desain tersebut.
3. Tetapkan fase dan event timeline dari gerakan yang benar-benar berjalan; ini menjadi satu-satunya sumber waktu untuk efek audio.
4. Bangun satu pemutar video 16:9 dengan satu decoder aktif serta kontrak katalog slot default/Small/Large/Very Large/Super. Uji pergantian slot melalui perintah uji dan katalog/klip sementara, bukan melalui UI impor atau queue produksi.
5. Setelah durasi dan overlap fase mekanik diketahui, pilih/susun sumber efek suara natural dengan hak penggunaan jelas. Integrasikan melalui satu audio manager; uji SoundPool untuk efek pendek yang cocok dan jalur playback yang sesuai untuk efek kontinu/panjang. Sampel sementara hanya untuk tes sinkronisasi, bukan bukti kualitas akhir.
6. Uji satu PrintJob contoh dari awal sampai selesai. APK uji dapat menjalankan contoh tanpa LIVE atau scheduler M3.

**Batas M2:**
- Tidak membuat queue/consumer produksi, tidak menghubungkan LIVE, dan tidak membuat auto-print.
- Tidak membuat UI impor, daftar koleksi, atau menu pengelolaan video; itu M4.
- Tidak membundel klip/video produk permanen. Klip fixture hanya untuk tes dan dikeluarkan dari APK rilis.
- Tidak membuat renderer, player, controller, ticker, atau audio manager paralel.

**Hasil M2:** satu mesin cetak untuk seluruh jenis kartu; timeline fase mekanisme; feed kertas/kartu sampai curl; satu pemutar dan satu audio manager; katalog uji yang dapat memilih default/tier; preview PNG untuk penilaian visual, serta APK debug untuk pengujian gerakan/audio pada perangkat. Setiap run implementasi/validasi gerakan Task 1 harus menghasilkan APK; bila visual juga dinilai, run yang sama juga menghasilkan preview PNG.

**M2 selesai bila:** semua profil kartu yang disepakati dapat dijalankan pada mesin yang sama; gerak dan hasil visual diterima; video fixture jernih/lancar dan perpindahan slot uji benar; suara mekanik final terdengar natural dan sinkron; dan uji bersamaan tidak menyebabkan performa buruk pada perangkat sasaran. UI impor video dan video pribadi pengguna bukan syarat selesai M2.

### M3 — Buat antrean produksi dan status siklus hidup job

**Tujuan:** memilih satu PrintJob pada satu waktu sesuai aturan prioritas dan menyerahkannya ke mesin M2 tanpa membuat mesin cetak lain.

**Input:** PrintJob dan aturan bisnis M1; satu mesin cetak M2 yang sudah dapat menerima satu job.

**Cakupan:**
- Satu queue produksi persisten dan satu consumer.
- Prioritas Gift berdasarkan harga satu gift individual tertinggi, FIFO pada harga satuan sama, Free di belakang Gift berbayar, dan job aktif tidak dipotong.
- Penanganan queue penuh, gift tidak dikenal, jumlah combo, kegagalan, retry yang diizinkan, dan deduplikasi sesuai bukti/gate.
- Consumer memanggil mesin M2 yang sama dan mengelola satu job aktif.
- M3 wajib menerbitkan satu kontrak status siklus hidup job untuk M4: identitas job internal, kind (Gift/Free), gift tier bila Gift, serta status queued, started/active, completed, dan failed. Urutan perubahan status harus stabil dan tidak ambigu. Status cancelled hanya ditambahkan bila aturan pembatalan job telah disetujui dan benar-benar diimplementasikan. M4 tidak boleh menebak job aktif dari event LIVE atau isi queue.
- Tes menggunakan event dan job contoh; tidak membutuhkan koneksi LIVE nyata atau media player.

**Batas M3:** tidak mengelola video/audio, tidak membuat player, tidak membuat renderer, dan tidak mengubah pilihan media. M3 hanya menyediakan status job yang menjadi input resmi bagi M4.

**M3 selesai bila:** satu queue dan satu consumer mengatur prioritas dengan benar; job dikirim ke mesin M2 yang sama; lifecycle status terbukti stabil untuk transisi aktif dan terminal; tes prioritas, penuh, deduplikasi, dan kegagalan lulus.

### M4 — Integrasikan LIVE, job, dan pengelolaan video pengguna

**Tujuan:** menyatukan komponen M2/M3 dan memungkinkan pengguna mengelola video sendiri.

**Input:** mesin dan player/audio manager M2; queue/consumer dan lifecycle status M3; connector dan aturan event M1.

**Cakupan:**
- Hubungkan event LIVE ternormalisasi ke M3 melalui gate keselamatan yang berlaku. Selama commonMsgIdVerified=false, event Gift produksi tetap tidak boleh menjadi PrintJob dan auto-print tetap mati; Free dan alur simulasi mengikuti batas aman yang ditetapkan.
- Hubungkan status started/active dari M3 ke satu media coordinator/player M2. Video tier berubah hanya untuk Gift job yang benar-benar aktif; waiting job tidak mengubah layar; selesai/beralih ke Free/idle mengembalikan default sesuai aturan M1.
- Buat Pengaturan untuk memilih video dari HP, menetapkan video default dan slot tier Small/Large/Very Large/Super, melihat video yang terpasang, mengganti/menghapus, dan melihat alasan bila file tidak kompatibel.
- Salin file yang diterima ke penyimpanan lokal aplikasi dan simpan metadata/slot secara persisten; runtime tidak bergantung pada URI sementara atau internet.
- Implementasikan adapter katalog persisten sesuai kontrak player M2. Jangan membuat player/decoder kedua.
- Audio video tetap dibisukan secara default; efek printer tetap dari audio manager M2.
- Tambahkan editor threshold gift sesuai §13.3 dengan validasi, simpan lokal, dan pemulihan default.

**Batas M4:** menghubungkan dan mengelola; bukan membangun ulang mesin cetak, antrean, player, decoder, atau audio manager. Tidak membuka commonMsgIdVerified hanya karena konektor LIVE berhasil tersambung.

**M4 selesai bila:** alur komponen tersambung; job aktif yang dilaporkan M3 menentukan video yang benar; file video dapat diimpor dan dikelola lokal; default/tier/return bekerja; tidak ada duplikasi engine atau pelanggaran gate Gift.

### M5 — Uji terpadu dan perbaiki pada perangkat sasaran

**Tujuan:** membuktikan kualitas dan kestabilan semua komponen bersama pada HP, bukan hanya pada runner komputer.

**Cakupan:**
- Buat APK uji yang dapat dipasang dan lakukan tes pada perangkat sasaran (terakhir tercatat Redmi 13C, Android 15, RAM 6 GB; verifikasi saat tes).
- Uji seluruh profil/layout kartu, gerakan printhead dan return ke standby, feed kertas, kartu mengikuti kertas sampai curl, Dedication, standby, pergantian video, impor/ganti/hapus video, persistensi katalog, codec yang didukung, audio sinkron, audio mute, dan transisi antar-job.
- Ukur frame drop, latensi pergantian video/audio, CPU, RAM, ukuran file, dan kestabilan setelah penggunaan panjang.
- Jalankan pemeriksaan identitas/replay/reconnect/reuse yang sebelumnya ditunda hanya pada kondisi APK/perangkat yang sesuai. commonMsgIdVerified tetap false sampai bukti mencukupi dan pengguna menyetujui perubahan gate. Jika gate tidak dapat dibuka, Gift LIVE tetap fail-closed; status tersebut harus dilaporkan, bukan disamarkan sebagai alur Gift produksi selesai.
- Gabungkan temuan terkait menjadi satu batch perbaikan, audit statis/lokal sebelum satu workflow gabungan bila memang diperlukan, lalu buat APK uji baru untuk satu titik penilaian yang jelas.

**M5 selesai bila:** kualitas visual/multimedia dan stabilitas perangkat diterima; tes penting lulus; status gate Gift dinyatakan jujur dan aman; tidak ada ketergantungan pada data contoh yang menyamar sebagai jalur LIVE nyata.

### M6 — Buat dan serahkan APK final

**Tujuan:** mengemas dan menyerahkan hasil yang sudah diterima.

**Cakupan:** tetapkan identitas/versi/izin, siapkan tanda tangan dengan aman, lakukan satu validasi final yang diperlukan, buat APK release, verifikasi pemasangan, ukuran dan checksum, lalu serahkan file APK langsung beserta informasi versi.

**M6 selesai bila:** APK dapat dipasang dan dibuka; alur yang statusnya sudah disetujui berjalan; video impor lokal dan suara printer berfungsi sesuai penerimaan; source, konfigurasi, dan catatan sesuai dengan APK.

### Peta dependensi dan kontrak keluaran

| Milestone | Input wajib | Keluaran yang wajib disediakan |
|---|---|---|
| M1 | Kebutuhan pengguna, aset dan aturan yang sudah diverifikasi | PrintJob dan aturan; kontrak video/audio; batas keselamatan |
| M2 | Keluaran M1 | Mesin satu-job, timeline, player/audio manager, test catalog dan APK uji |
| M3 | PrintJob M1 + mesin M2 | Queue/consumer tunggal + lifecycle status job yang stabil |
| M4 | Engine M2 + lifecycle M3 + connector M1 | Integrasi LIVE yang fail-closed + katalog video lokal dan UI Pengaturan |
| M5 | Integrasi M4 | Bukti uji APK/perangkat, pengukuran dan persetujuan kualitas/gate |
| M6 | Hasil penerimaan M5 | APK release terverifikasi |

**Jalur uji mandiri untuk mencegah blocker:**
- M2: PrintJob contoh → mesin M2 → video dari test catalog → suara dari test/approved samples. Tidak menunggu M3/M4.
- M3: event contoh → queue/consumer → mesin M2 → lifecycle status. Tidak menunggu LIVE nyata atau UI Pengaturan.
- M4: katalog video persisten dari file picker → player M2; lifecycle M3 → pilihan slot; connector LIVE tetap dibatasi gate. Tidak membuat engine baru.
- M5: uji integrasi di perangkat dan buka gate hanya bila bukti/izin tersedia.

### Aturan menjalankan roadmap
- Urutan M1 → M2 → M3 → M4 → M5 → M6 tetap wajib.
- Selesaikan satu milestone sebagai satu rangkaian kerja utuh; jangan memecah pekerjaan menjadi micro-task tanpa alasan teknis.
- Jangan menahan milestone karena bahan yang baru dibutuhkan pada milestone berikutnya. File video pribadi tidak dibutuhkan untuk membangun player M2; UI impor tidak dibutuhkan untuk menguji player M2; queue M3 tidak dibutuhkan untuk menguji satu PrintJob M2.
- Setiap antarmuka lintas milestone harus disediakan oleh milestone pemiliknya dan memiliki tes kontrak sebelum milestone berikutnya mengintegrasikan.
- Bila ada keputusan/izin pengguna yang benar-benar dibutuhkan, lanjutkan pekerjaan independen dan tandai hanya bagian terkait sebagai menunggu. Jangan mengarang persetujuan atau mengganti keputusan dengan placeholder produksi.
- Tes lokal dan audit source dilakukan terlebih dahulu. Actions tetap hemat: satu workflow gabungan pada satu SHA yang telah diaudit, bukan run dokumentasi atau eksperimen kecil.

## 15. Status pelaksanaan

Status branch, kode yang sudah ada, validasi terbaru, artifact, dan pekerjaan aktif hanya dicatat di `CURRENT_STATE.md` agar tidak ada tabel status yang cepat usang di dalam spesifikasi.


## 16. Kebijakan workflow validasi dan build APK

- Workflow `.github/workflows/dart-core-validation.yml` pada branch M2 menjalankan formatter, analyzer, tes, dan mengunggah PNG diagnostik pada push biasa.
- Push biasa tidak membangun APK. Build APK hanya aktif jika pesan commit pada branch M2 secara eksplisit memuat penanda `[device-eval]`.
- Gunakan penanda itu hanya untuk satu batch yang memang siap meminta pengguna menilai gerak/audio aktual pada perangkat. Run tersebut menjalankan validasi, build APK debug, dan upload APK bersama PNG diagnostik dari satu `VALIDATED_SOURCE_SHA`.
- Jangan menambahkan penanda `[device-eval]` pada commit geometri-first/preview-only. Jangan mengubah branch `main`; workflow M2 mengendalikan gate ini sendiri.
- Bila build dijalankan, file `app/build/app/outputs/flutter-apk/app-debug.apk` diunggah sebagai artifact bernama `pfp-printer-debug-<run_number>` dengan masa simpan 7 hari. Jangan menyatakan APK tersedia sebelum artifact run diperiksa.
- Action upload-artifact dipatok ke SHA `cf430e030ddbb5b0abf93d22962f4752f3646cd9` (v7.0.2).
- Build hanya dilakukan ketika APK dibutuhkan untuk evaluasi perangkat, diminta pengguna, atau menjadi deliverable tahap tersebut. Pengambilan aset, pembaruan font, dokumentasi, formatter, analyzer, dan tes tidak dengan sendirinya menjadi alasan untuk mengaktifkan build.
- Dokumentasi pada branch `project-notes` dan README tidak boleh memicu workflow aplikasi. Perubahan workflow dan dokumentasi di sesi koreksi ini memakai `[skip ci]`; tidak diperlukan build untuk memeriksa dokumentasi.
- Jangan mengubah aturan produk/milestone lain hanya karena kebijakan workflow ini diperbarui.

## 17. Catatan pemulihan implementasi Task 1

Persyaratan produk dan urutan dua tahap Task 1 tidak berubah. Status implementasi setelah Run #71, checkpoint pemulihan, metode 2.5D textured mesh Canvas 2D, batas performa, dan aturan penghematan Actions dirinci dalam `TASK1_RECOVERY_PLAN.md` dan `TASK1_PAPER_GEOMETRY.md`. Dokumen ini tetap menjadi spesifikasi produk/roadmap; jangan memperlakukan kegagalan implementasi Run #71 sebagai perubahan kebutuhan produk.


## 18. Status Task 1 dan isolasi percobaan — checkpoint 2 Januari 2027

Status rinci ada pada `CURRENT_STATE.md`, `TASK1_APPROACH_EXPERIMENTS.md`, `TASK1_RECOVERY_PLAN.md`, dan `TASK1_PAPER_GEOMETRY.md`.

- Baseline eksperimen: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`, branch `m2/task1-paper-surface-rebuild-20270102`; immutable.
- Semua metode baru harus dibuat langsung dari SHA baseline. Metode gagal dibekukan, bukan ditambal.
- Run #71 ditolak visual. B `m2/task1-approach-b-artwork-mesh-20270102` pada `dd8b0d2` dihentikan; jangan port.
- C `m2/task1-approach-c-paper-surface-first-20270102` aktif, HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`.
- Run #76 ID `53282350372` SUCCESS: formatter, analyzer, 33 tests. Artifact `18458094821` berisi tiga PNG paper-surface: idle grid 1536×1536, material unwrapped 1536×1187, curl detail 1536×536.
- Idle mesh tampak selaras dengan kertas background. Unwrapped texture masih membawa gradien pencahayaan/bayangan foto bawah/curl; bukan albedo murni.
- Pekerjaan aktif berikutnya: pisahkan/estimasi base paper appearance dari illumination/shading, lalu rekonstruksi idle ke background resmi. Setelah itu baru feed/deformasi/lighting/underside/occlusion tanpa artwork.
- Satu foto tidak memisahkan albedo dan illumination secara unik tanpa asumsi. Metode harus dibuktikan dari piksel, bukan ditebak atau image-generated.
- Tahap 2 baru setelah Tahap 1 diterima: tempatkan artwork Run #53 pada koordinat material sama tanpa pre-projection ke artboard dan tanpa redraw.
- Kartu terakhir tetap terlihat di kotak oranye muka curl (batas atas sekitar Y=1300); kartu sebelumnya masuk ke balik body dan menghilang progresif.
- Pertahankan satu Canvas renderer, satu controller/timebase/Ticker dan cache resource. Tahap 1/2 PNG-only, `BUILD_APK=false`, tanpa `[device-eval]`.

Run #76 adalah bukti teknis awal, bukan penerimaan visual Tahap 1 atau bukti performa perangkat.


### Checkpoint aktual material split — Run #78 (2 Januari 2027)

Source C HEAD `bba886f0ffc79fade9f739878683cbf21aad5a29`. Pemisahan dua map frekuensi (Gaussian sigma 5) sudah dianalyzer, tetapi idle reconstruction gagal pixel-match: MAE `25.504168175245514` (target <1.5). Formatter/analyzer lulus; Flutter tests 32 passed / 1 failed. Preview tidak diunggah karena test fail. Jangan turunkan threshold. Diagnosa UV/sampling, alpha/coverage, compositing dan mask dengan PNG painter produksi. Satu foto tidak menentukan albedo fisik secara unik. Tahap 1 belum diterima.


## Checkpoint implementasi Task 1 setelah Run #82 — 2 Januari 2027

Status repository saat ini: source C pada 38eefb1c41e17e317395498760e3d66edebd4a09; baseline d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 tetap immutable.

- Run #82 53290243791: formatter/analyzer SUCCESS, 33 Flutter tests passed, preview artifact uploaded. Idle reconstruction MAE RGB 0.262744086808187, P95=1, P99=1, maximum=20. Ambang tidak diubah.
- Compositing dua map telah diperbaiki dengan intermediate layer: semua triangle illumination dirasterisasi memakai src, lalu layer digabungkan sekali memakai Paint.blendMode=modulate pada restore. Jangan kembali ke modulate langsung pada setiap drawVertices.
- Artifact diagnostik: pfp-m2-visual-previews-82, ID 18462198138. Pixel gate membuktikan idle match pada mask kertas; ini belum merupakan persetujuan visual seluruh Tahap 1.
- Pekerjaan berikutnya tetap Tahap 1 tanpa artwork: analisis video referensi Screenrecorder-2026-12-10-05-44-04-957.mp4, evaluasi kandidat backing Mekanisme Printer di Atas Meja Kayu.png, lanjutkan geometri flat→transition→curl→underside, feed kertas masuk ke balik body, dan buktikan backing/occlusion lewat PNG painter produksi.
- Aliran kertas tidak melengkung balik keluar: kertas masuk ke belakang printer dan tertutup/hilang di balik body. Kartu terakhir (baru relevan pada Tahap 2) tetap terlihat di kotak oranye muka curl, tepi atas sekitar Y=1300; kartu sebelumnya hilang progresif di balik body.
- Tahap 2/Run #53 dan gerakan cetak belum dimulai. PNG-only, BUILD_APK=false, tanpa [device-eval].

Lihat CURRENT_STATE.md, TASK1_PAPER_GEOMETRY.md dan TASK1_RECOVERY_PLAN.md untuk urutan kerja operasional. Status implementasi ini tidak mengubah spesifikasi produk atau persetujuan mekanisme v2.
