# DECISION_LOG — PFP Printer Android

Catatan ini menyimpan keputusan yang perlu dipertahankan lintas sesi. Ini bukan log harian dan bukan daftar setiap perubahan kecil.

Status keputusan:
- **DITERIMA:** prinsip/desain yang harus dipertahankan.
- **DITOLAK:** pendekatan/hasil yang tidak boleh diulang.
- **BATASAN:** fakta yang harus dipakai secara terbatas.
- **BELUM DIVERIFIKASI:** jangan diperlakukan sebagai fakta sebelum diperiksa.

## A. Keputusan proyek baru

### DITERIMA — pembangunan dari nol
Pembangunan aplikasi baru dimulai dari fondasi kosong di repository `Printer-Live`. Jangan memigrasikan atau menjadikan source code lama sebagai dasar implementasi. Keputusan visual yang sudah diterima tetap menjadi persyaratan desain.

### DITERIMA — pemisahan repository
- `main`: source code aplikasi, aset runtime terpilih, tes, dan konfigurasi build.
- `project-notes`: empat dokumen kesinambungan.
- Dropbox: artwork dan video sumber dari pengguna, bukan tempat catatan proyek.

Aset yang diperlukan aplikasi harus dimasukkan ke repository setelah diverifikasi; aplikasi tidak boleh bergantung pada Dropbox saat runtime.

## B. Arsitektur dan metode

### DITERIMA — arsitektur tunggal
Gunakan satu print queue, satu consumer, satu alur Canvas renderer, satu controller/timebase, dan satu ticker. Setiap tipe kartu menggunakan konfigurasi/profil, bukan mesin render terpisah.

### DITERIMA — metode ringan sebagai pilihan default
Canvas 2D, komposisi raster sebelum animasi, cache terbatas, clipping/transformasi standar, serta satu timeline. Jangan decode, baca JSON, compose ulang, atau membuat bitmap besar pada setiap frame.

### DITERIMA — pendekatan sederhana harus diuji lebih dahulu
Jangan menambahkan shader khusus, simulasi fisika penuh, manipulasi pixel per-frame, banyak offscreen layer, package berat, atau sistem paralel kecuali pengukuran menunjukkan metode sederhana tidak memenuhi kebutuhan. Teknik kompleks harus membuktikan manfaatnya dan biaya implementasinya.

### DITERIMA — kecepatan SCAN sebagai acuan terpisah
Kecepatan sapuan dari SCAN Run #63/64 adalah acuan gerak yang sudah diterima. Acuan ini hanya untuk kalibrasi kecepatan/karakter sapuan. Jangan otomatis menyalin path, anchor, geometri, koordinat, atau kode lama.

### DITERIMA — prinsip sambungan kertas Run #179
Prinsip visual koreksi sambungan static-paper-to-mouth dari Run #179 diterima: segmen kertas baru harus menyatu, opaque, dan bergerak selaras dengan curl sampai mencapai posisi awal kertas statis. Ini adalah acuan perilaku, bukan kewajiban menyalin implementasi lama.

## C. Keputusan artwork dan gerakan

### DITERIMA — gunakan bingkai artwork asli
Bentuk dan ketebalan frame harus datang dari piksel/master artwork asli atau layer frame asli. Jangan mengganti dengan stroke/outline buatan. Jangan menggambar frame kedua bila frame sudah ada di layer sumber.

### DITERIMA — satu progres untuk scan dan reveal
Posisi printhead dan area gambar yang muncul harus diturunkan dari satu sumber progres/timebase. Ornamen, teks, dan frame tidak boleh bergerak/terungkap dengan waktu yang saling bertentangan.

### DITERIMA — efek cetak berasal dari area nozzle
Footprint cetak harus tampak berasal dari bagian dalam/tengah area nozzle printhead dan mengenai kertas di bawahnya, bukan muncul dari luar housing.

### DITERIMA — standby dan lampu
Referensi mekanisme standby printhead, slider kiri/kanan, dan crossbar harus diambil dari aset/referensi yang terverifikasi. Lampu bawah printhead mati saat standby dan aktif hanya selama fase cetak yang tepat.

### DITERIMA — perbedaan fase per kartu memakai mesin yang sama
- Free/Small dan Gift Small: reveal di area kartu sesuai artwork.
- Gift Large+: sapuan natural tambahan untuk area di bawah frame.
- Dedication: urutan teks khusus, tetapi tetap berbagi timebase dan renderer.

## D. Pendekatan/hasil terdahulu yang ditolak

### DITOLAK — stroke bingkai 32 px dan 48 px
Eksperimen menebalkan bingkai dengan stroke buatan 32 px lalu 48 px tidak boleh dipakai sebagai desain. Pendekatan tersebut membuat bentuk/ketebalan tidak sesuai artwork dan memperburuk tampilan pada bagian curl.

### DITOLAK — Run #340 dan Run #342 sebagai desain final
Hasil visual tersebut bukan hasil yang diterima. Run #342 memperlihatkan bingkai/hasil cetak yang tidak sesuai, termasuk bingkai terlalu tebal pada area curl. Jangan menggunakan keduanya sebagai target desain atau dasar stroke baru.

### DITOLAK — Run #156
Eksperimen outlet continuation dan preview pada Run #156 telah ditolak. Jangan mengulang pendekatan yang sama tanpa diagnosis dan alasan teknis baru yang dapat dibuktikan.

### DITOLAK — Run #175
Hasil Run #175 ditolak. Jangan menjadikannya referensi kualitas.

### DITOLAK — menebak geometri atau mask
Jangan membuat angka stroke, batas mask, koordinat, anchor, ukuran artboard, atau durasi fase berdasarkan tebakan. Periksa aset/layout atau ukur dari bukti visual yang dapat dipercaya.

### DITOLAK — pengulangan eksperimen melalui Actions
Jangan menjalankan rangkaian workflow berulang hanya untuk menguji hipotesis atau perubahan kecil. Eksperimen harus dilakukan dalam lingkungan lokal/kerja yang tersedia terlebih dahulu dan digabungkan sebelum satu CI yang diperlukan.

## E. Pelajaran kegagalan proses

1. Pengulangan GitHub Actions yang tidak perlu memboroskan penggunaan workflow dan memperlambat pengembangan. Ke depan, CI hanya setelah satu rangkaian perubahan siap.
2. Perubahan visual berdasarkan dugaan, terutama ketebalan frame, menghasilkan regresi. Selalu periksa master artwork sebelum mengubah frame/mask.
3. Hasil tes kode yang lulus tidak membuktikan hasil visual diterima. GIF harus ditinjau.
4. Dokumentasi yang berisi diagnosis belum terverifikasi menyesatkan sesi berikutnya. Labeli fakta, asumsi, dan unknown secara jelas.
5. Catatan yang tidak diperbarui menyebabkan chat baru mengulang pekerjaan. Perbarui CURRENT_STATE setelah kemajuan bermakna.
6. Terlalu banyak micro-task dan penjelasan tanpa deliverable mengurangi waktu untuk menghasilkan aplikasi. Kerjakan rangkaian teknis terkait secara utuh.
7. Chat tidak boleh menyatakan APK/GIF/CI berhasil tanpa memeriksa file atau hasil aktual.

## F. Status dan batas penggunaan referensi lama

Referensi visual lama digunakan hanya untuk bagian yang telah diterima dan disebutkan di atas. Kode, lintasan, geometri, serta mekanisme yang ditolak atau belum diverifikasi tidak otomatis dipulihkan.

Jika referensi yang pernah diterima tidak tersedia di sesi kerja, jangan mengarang isi visualnya. Cari file sumber yang tepat di Dropbox atau minta pengguna menyediakan kembali file yang memang tidak dapat diakses.

## G. Menambahkan keputusan baru

Tambahkan entri baru hanya bila ada keputusan yang akan memengaruhi pekerjaan berikutnya:
- tanggal atau tahap (bila diketahui);
- status DITERIMA/DITOLAK/BATASAN/BELUM DIVERIFIKASI;
- keputusan atau hasil ringkas;
- alasan/bukti;
- konsekuensi untuk implementasi berikutnya.

Jangan menambahkan setiap commit, setiap perintah, atau semua hasil tes rutin ke file ini. Status teknis terkini berada di `CURRENT_STATE.md`.
