# SPEC — PFP Printer Android

## 1. Tujuan produk

Membangun aplikasi Android yang menampilkan simulasi printer kartu PFP. Pengguna harus melihat proses cetak yang meyakinkan: printhead bergerak, tinta/ornamen/bingkai muncul sinkron dengan sapuan, kertas keluar dari mulut printer, lalu melengkung dan mencapai posisi akhir.

Hasil harus mengutamakan realisme visual, ketepatan artwork, respons yang halus, konsumsi memori yang terkendali, dan implementasi yang sederhana untuk dipelihara.

Aplikasi bukan sekadar galeri gambar atau slideshow. Gerakan mekanis dan kemunculan hasil cetak harus terasa sebagai satu proses yang terhubung.

## 2. Batas dan sumber kebenaran

- Aplikasi dan source code baru berada di GitHub `main`.
- Empat catatan kesinambungan berada di branch `project-notes`.
- Artwork master, layer, video, dan referensi visual disediakan pengguna di Dropbox.
- Dropbox adalah sumber bahan kerja, bukan dependency saat aplikasi berjalan dan bukan lokasi catatan proyek.
- Aset yang telah diverifikasi dan digunakan aplikasi harus dimasukkan ke repository pada direktori aset yang sesuai.
- Pembangunan ulang dimulai dari nol. Jangan menyalin implementasi lama sebagai fondasi. Keputusan visual yang telah disetujui tetap menjadi persyaratan, bukan kewajiban mempertahankan kode lama.

Lokasi dan nama file Dropbox belum dianggap terverifikasi sampai diperiksa langsung. Jangan menciptakan path atau menyatakan aset sudah diimpor tanpa bukti.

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

Gunakan satu alur utama:

1. **Print queue:** menyimpan urutan job cetak.
2. **Satu consumer:** mengambil dan menjalankan satu job pada satu waktu.
3. **Print job/profile:** membawa identitas kartu, aset komposisi, dimensi, dan konfigurasi fase.
4. **Satu controller/timebase:** menjadi sumber waktu dan progres seluruh gerakan.
5. **Satu ticker:** meminta frame hanya selama animasi aktif.
6. **Satu Canvas renderer:** menggambar mekanisme printer, kertas, printhead, dan reveal hasil cetak dalam satu scene.

Kode boleh dipisah menjadi helper/fungsi yang terorganisasi, tetapi helper tersebut tetap bekerja di dalam satu alur renderer dan tidak membuat sistem render atau ticker terpisah.

Tidak boleh ada queue kedua, consumer kedua, renderer paralel, controller animasi kedua, atau fallback compositor yang menduplikasi tanggung jawab.

## 5. Pipeline artwork dan hasil cetak

### 5.1 Persiapan aset

Sebelum implementasi visual:

- Inventarisasi file Dropbox berdasarkan nama, tipe, ukuran, dimensi, transparansi, dan relasi antar-layer.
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
- Fase scan, jeda, transisi, return, dan feed didefinisikan sebagai data/tahapan dalam satu job.
- Posisi printhead, reveal cetak, pencahayaan, dan gerakan kertas harus sinkron terhadap timeline tersebut.
- Ticker berhenti saat tidak ada animasi aktif.
- Gerakan standby, scan, perpindahan, return, dan feed harus konsisten dan tidak saling melompat.

### Kecepatan sapuan

Kecepatan gerakan SCAN dari Run #63/64 adalah acuan kalibrasi yang telah diterima. Pertahankan karakter/kecepatan tersebut sebagai target, tetapi jangan menyalin lintasan, anchor, koordinat, geometri, atau mekanisme kode lama secara otomatis.

Ukur atau kalibrasi kecepatan secara terpisah dari bentuk lintasan. Jangan menyatakan angka kecepatan pasti sebelum pengukuran dan GIF pembanding mendukungnya.

### Detail printer

- Posisi standby printhead, rel/slider kiri-kanan, dan crossbar harus mengikuti referensi visual terverifikasi.
- Lampu di bawah printhead mati ketika standby dan menyala hanya pada fase pencetakan yang sesuai.
- Geometri mekanis tidak boleh dikarang dari screenshot yang tidak memiliki skala atau detail cukup.

## 7. Kertas, mulut printer, dan curl

Prioritaskan satu permukaan kertas visual yang konsisten dan transformasi Canvas ringan; tidak perlu simulasi fisika penuh.

Persyaratan:

- Kertas yang muncul dari mulut printer harus menyentuh dan menyambung dengan bagian kertas yang sudah terlihat.
- Saat kertas penuh dan curl bergerak, segmen lanjutan yang muncul dari mulut printer bergerak sinkron dengan curl depan sampai mencapai posisi awal kertas statis.
- Sambungan harus opaque, tanpa celah, garis seam, overlap yang terlihat, beda lebar, atau perbedaan tekstur/pencahayaan.
- Perspektif, lebar, tekstur, dan pencahayaan harus konsisten.
- Bagian depan kartu mengikuti perspektif kertas dan menghilang pada batas hitam/mulut printer sesuai referensi.
- Setelah mencapai posisi awal kertas statis, transisi harus berhenti tanpa loncatan.

Metode awal yang disarankan adalah crop/segmen bitmap dan transformasi Canvas yang sederhana. Prinsip sambungan crop-based dari Run #179 diterima sebagai perilaku visual, bukan sebagai kewajiban menyalin kode lama. Jangan memakai dua renderer atau simulasi fisika berat untuk membuat curl.

## 8. Strategi performa dan memori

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
- Fase scan, jeda, return, feed, dan curl tersambung alami.

### Kertas dan mekanik

- Kertas terhubung dengan mulut printer.
- Tidak ada seam, transparansi tak disengaja, overlap, atau perubahan lebar.
- Perspektif kartu dan kertas konsisten sepanjang gerakan.
- Lampu printer hanya aktif pada fase yang tepat.

### Performa

- Tidak ada decode atau komposisi penuh setiap frame.
- Ticker berhenti ketika idle.
- Cache dan resource dibatasi.
- Uji pada perangkat sasaran dan periksa kelancaran serta penggunaan memori, bukan hanya tes desktop.

Perangkat sasaran yang pernah tercatat adalah Redmi 13C, Android 15, RAM 6 GB. Verifikasi kembali bila perangkat uji berubah.

## 10. Pengujian dan bukti hasil

- Tes logika queue, timeline, pemetaan profil, dan geometri yang deterministik.
- Gunakan tes Dart biasa (`test()`) untuk logika async non-widget; jangan memaksa pekerjaan engine non-widget ke pola `testWidgets/tester.runAsync` tanpa kebutuhan.
- Jalankan formatter, analyzer, dan tes yang relevan sebelum CI.
- Setiap run/preview yang dipakai untuk menilai visual wajib menghasilkan GIF animasi.
- Review Free/Small memakai beberapa template nyata (target 4–6 variasi bila aset tersedia), bukan satu kartu saja.
- Untuk perubahan yang memengaruhi kertas/curl, tinjau keseluruhan transisi dari kertas statis sampai segmen keluar printer menyatu.
- APK dibuat ketika dibutuhkan untuk uji perangkat atau diminta sebagai deliverable. Berikan APK secara langsung dan pastikan file benar-benar tersedia.
- Catat batasan yang belum diuji. Jangan menyamakan tes lulus dengan kualitas visual yang sudah diterima pengguna.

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

- Nama dan path final aset di Dropbox.
- Dimensi, DPI/resolusi, dan batas pixel final tiap artwork.
- Koordinat final setiap layer dan mekanisme printer.
- Durasi angka pasti untuk setiap fase.
- Batas cache/bitmap final.
- Apakah layer tertentu sudah menyatu atau masih terpisah.
- Apakah satu bentuk clipping cukup untuk setiap template.

Isi bagian yang belum diketahui setelah inspeksi dan pengujian, bukan dengan tebakan.
