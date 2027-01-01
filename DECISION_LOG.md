# DECISION_LOG — PFP Printer Android

Catatan ini menyimpan keputusan yang perlu dipertahankan lintas sesi. Ini bukan log harian dan bukan daftar setiap perubahan kecil.

Status keputusan:
- **DITERIMA:** prinsip/desain yang harus dipertahankan.
- **DITOLAK:** pendekatan/hasil yang tidak boleh diulang.
- **BATASAN:** fakta yang harus dipakai secara terbatas.
- **BELUM DIVERIFIKASI:** jangan diperlakukan sebagai fakta sebelum diperiksa.
- **DIUSULKAN:** rekomendasi teknis, bukan keputusan pengguna; perlu persetujuan sebelum menjadi perilaku produk.

## A. Keputusan proyek baru

### DITERIMA — pembangunan dari nol
Pembangunan aplikasi baru dimulai dari fondasi kosong di repository `Printer-Live`. Jangan memigrasikan atau menjadikan source code lama sebagai dasar implementasi. Keputusan visual yang sudah diterima tetap menjadi persyaratan desain.

### DITERIMA — pemisahan repository
- `main`: source code aplikasi, aset runtime terpilih, tes, dan konfigurasi build.
- `project-notes`: empat dokumen kesinambungan.
- Library ChatGPT: sumber kerja artwork, layout, dan aset mekanisme yang disediakan pengguna; bukan tempat catatan proyek.

Aset yang diperlukan aplikasi harus diperiksa dari Library lalu dimasukkan ke repository setelah diverifikasi; aplikasi tidak boleh bergantung pada Library saat runtime.

## B. Arsitektur dan metode

### DITERIMA — arsitektur tunggal
Gunakan satu print queue, satu consumer, satu alur Canvas renderer, satu controller/timebase, dan satu ticker. Setiap tipe kartu menggunakan konfigurasi/profil, bukan mesin render terpisah.

### DITERIMA — metode ringan sebagai pilihan default
Canvas 2D, komposisi raster sebelum animasi, cache terbatas, clipping/transformasi standar, serta satu timeline. Jangan decode, baca JSON, compose ulang, atau membuat bitmap besar pada setiap frame.

### DITERIMA — pendekatan sederhana harus diuji lebih dahulu
Jangan menambahkan shader khusus, simulasi fisika penuh, manipulasi pixel per-frame, banyak offscreen layer, package berat, atau sistem paralel kecuali pengukuran menunjukkan metode sederhana tidak memenuhi kebutuhan. Teknik kompleks harus membuktikan manfaatnya dan biaya implementasinya.

### DITERIMA — kecepatan SCAN sebagai acuan terpisah
Arahan terdahulu yang menjadikan kecepatan sapuan lama sebagai target dinyatakan tidak berlaku setelah koreksi pengguna pada 31 Desember 2026. Seluruh gerakan runtime—lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas, dan reveal—harus dirancang dari nol. Run #63/#64 atau run eksperimen lain dari akun/repository GitHub terdahulu, APK lama, maupun GIF/JSON studi tidak boleh dianggap acuan yang diterima atau dipakai untuk mengambil parameter gerak. Video/mapping hanya boleh membantu memahami rupa dan hubungan mekanik secara kualitatif. Angka final dibahas dan disetujui eksplisit pengguna sebelum coding dan diuji pada APK baru.

### HISTORIS — prinsip sambungan kertas Run #179 (digantikan untuk desain baru)
Prinsip visual Run #179 pernah diterima sebagai acuan perilaku untuk kertas bergerak yang menyambung ke mulut printer. Setelah pengguna memilih kertas sebagai bagian gambar latar statis pada 31 Desember 2026, gerakan sambungan tersebut tidak lagi menjadi perilaku runtime yang diminta. Jangan mengimplementasikan feed/curl kertas bergerak berdasarkan Run #179 untuk desain baru.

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
3. Hasil tes kode yang lulus tidak membuktikan hasil visual diterima. Pengguna harus memasang dan menilai APK langsung pada HP.
4. Dokumentasi yang berisi diagnosis belum terverifikasi menyesatkan sesi berikutnya. Labeli fakta, asumsi, dan unknown secara jelas.
5. Catatan yang tidak diperbarui menyebabkan chat baru mengulang pekerjaan. Perbarui CURRENT_STATE setelah kemajuan bermakna.
6. Terlalu banyak micro-task dan penjelasan tanpa deliverable mengurangi waktu untuk menghasilkan aplikasi. Kerjakan rangkaian teknis terkait secara utuh.
7. Chat tidak boleh menyatakan APK atau CI berhasil tanpa memeriksa file atau hasil aktual.

## F. Status dan batas penggunaan referensi lama

Referensi visual lama digunakan hanya untuk bagian yang telah diterima dan disebutkan di atas. Kode, lintasan, geometri, serta mekanisme yang ditolak atau belum diverifikasi tidak otomatis dipulihkan.

Jika referensi yang pernah diterima tidak tersedia di sesi kerja, jangan mengarang isi visualnya. Periksa kembali Library aset yang sudah disediakan; minta pengguna mengirim ulang hanya bila file yang benar-benar diperlukan memang tidak tersedia.

## G. Menambahkan keputusan baru

Tambahkan entri baru hanya bila ada keputusan yang akan memengaruhi pekerjaan berikutnya:
- tanggal atau tahap (bila diketahui);
- status DITERIMA/DITOLAK/BATASAN/BELUM DIVERIFIKASI;
- keputusan atau hasil ringkas;
- alasan/bukti;
- konsekuensi untuk implementasi berikutnya.

Jangan menambahkan setiap commit, setiap perintah, atau semua hasil tes rutin ke file ini. Status teknis terkini berada di `CURRENT_STATE.md`.


---

## H. Gift, coin, dan prioritas antrean

### DITERIMA — gift bernilai lebih besar diprioritaskan

Pengguna menetapkan bahwa gift yang lebih besar harus didahulukan cetaknya dibanding gift yang lebih kecil selama masih menunggu. Aturan ini menjadi persyaratan bisnis inti, bukan optimasi opsional.

### DITERIMA — satu queue dan satu consumer tetap berlaku

Prioritas tidak boleh menciptakan queue atau consumer paralel. Semua job diproses oleh satu consumer melalui satu mekanisme renderer.

### DITERIMA — FIFO untuk gift dengan harga satuan sama

Pengguna menyetujui FIFO sebagai pemecah seri: di antara gift dengan harga coin satuan yang sama, gift yang diterima lebih dahulu dicetak lebih dahulu. FIFO hanya memecahkan seri; gift dengan harga satuan lebih tinggi tetap mendahului gift yang lebih rendah.

### DITERIMA — job aktif diselesaikan, tidak dipotong

Pengguna menyetujui bahwa kartu yang sudah mulai dicetak harus diselesaikan sampai tuntas. Gift dengan prioritas lebih tinggi yang datang ketika proses cetak sedang berjalan tidak boleh memotong atau membatalkan kartu aktif. Setelah kartu aktif selesai, satu consumer memilih job dengan prioritas tertinggi dari antrean yang tersisa.

### DITERIMA — dasar pembanding prioritas dan batas verifikasi data

Prioritas bisnis ditentukan oleh harga coin untuk satu gift individual (`individualCoinPrice`), bukan total event/combo atau jumlah pengulangan. Job gift berbayar diurutkan dari harga satuan tertinggi ke terendah; Free menunggu sampai tidak ada gift berbayar yang menunggu. Sumber nilai harga coin tetap harus divalidasi melalui pencocokan `giftId` dan harga yang tampil pada katalog/panel sebelum `diamondCount` dipakai sebagai harga coin.



### DITETAPKAN — cegah cetak ganda

Event gift yang dikirim ulang dengan ID sama tidak boleh menghasilkan print job kedua. Validasi/deduplikasi dilakukan sebelum enqueue.

### DITERIMA — threshold bawaan gift dan pengaturan mandiri

Pada 31 Desember 2026 pengguna menetapkan rentang bawaan berdasarkan harga satu gift:
- Gift Kecil: 1–49 koin.
- Gift Besar: 50–299 koin.
- Gift Sangat Besar: 300–499 koin.
- Gift Super Besar: 500 koin ke atas.

Rentang tersebut adalah nilai awal, bukan batas permanen. Aplikasi wajib menyediakan menu Pengaturan untuk mengubah batas tanpa coding atau pembaruan APK, menyimpan perubahan secara lokal di perangkat, menampilkan rentang hasil, memvalidasi agar tidak ada tumpang tindih/celah, dan menyediakan pemulihan nilai bawaan. Rincian UI/validasi berada di SPEC.md bagian 13.3.

### BELUM DIVERIFIKASI — pemetaan dan semantik event gift

Nilai bawaan threshold sudah ditentukan pengguna. Hal yang masih harus ditelusuri atau dikunci:
- field sumber TikTok yang sah untuk mengisi individualCoinPrice; jangan menyamakan dengan diamondCount tanpa bukti adapter;
- pemetaan gift dalam katalog ke tingkatan dan profil/template kartu;
- isi dan perilaku pengecualian per gift (GiftTierOverrides);
- pengaruh kuantitas/combo terhadap jumlah job/isi lembar, terpisah dari tier harga satu gift;
- comparator prioritas antrean ketika jumlah/kelas gift dibandingkan dan event memiliki kuantitas lebih dari satu.

Jangan mengarang pemetaan, nilai coin sumber, atau perilaku kuantitas yang belum terbukti. Struktur konfigurasi ambang yang dapat diedit harus mengikuti nilai bawaan yang diberikan pengguna.
## I. Persetujuan roadmap pembangunan ulang

### DITERIMA — roadmap resmi enam milestone

Pengguna menyetujui roadmap M1 → M2 → M3 → M4 → M5 → M6 pada 31 Desember 2026. Roadmap berlaku untuk pembangunan baru dari nol; status penyelesaian proyek lama tidak dipindahkan. Rincian tugas, hasil, batas, dan hubungan antar-milestone hanya dijelaskan lengkap pada bagian **K. Roadmap resmi dan batas antar-milestone** di bawah. Jangan membuat salinan roadmap kedua di bagian lain dokumen.

### DITERIMA — tidak melompat milestone dan tidak memecah pekerjaan secara artifisial

Selesaikan syarat milestone aktif sebelum berpindah ke tahap berikutnya. Rangkaian yang saling bergantung dikerjakan bersama sebagai satu batch yang utuh. Pisahkan hanya bila ada kebutuhan nyata seperti konfirmasi pengguna, pemeriksaan hasil di HP, dependensi yang belum tersedia, atau risiko yang perlu dipisahkan.


## J. Aturan konfirmasi dan kesinambungan antarchat

### DITETAPKAN — wajib konfirmasi pada ketidakpastian material

Pengguna secara eksplisit meminta setiap chat untuk bertanya sebelum melangkah bila belum yakin, agar keputusan yang salah tidak terlanjur masuk implementasi. Chat wajib memeriksa sumber dan catatan dahulu, lalu meminta konfirmasi jika masih ada ketidakpastian yang memengaruhi requirement, perilaku, hasil visual, aturan bisnis, performa, arsitektur, atau cakupan. Jangan menebak. Jangan mengulang pertanyaan yang sudah terjawab.

### DITETAPKAN — GitHub adalah checkpoint kesinambungan

Branch `project-notes` adalah sumber kebenaran untuk aturan, spesifikasi, keadaan proyek, dan keputusan. Branch aplikasi menyimpan implementasi. Konteks chat atau memori bukan pengganti repository.

### DITETAPKAN — handoff sebelum chat berakhir

Sesi yang membuat kemajuan harus memperbarui CURRENT_STATE dan memverifikasi hasil baca balik. Catatan status harus menyebut commit/branch, perubahan, hasil tes aktual, output visual/APK yang ada, status diterima/ditolak/belum diuji, blocker, dan langkah berikutnya.

### DITETAPKAN — checkpoint koheren, bukan commit per edit

Simpan batch perubahan yang sudah koheren/stabil. Jangan membuat commit setiap perubahan kecil. Jika sesi mungkin terputus, simpan checkpoint yang jujur tentang status parsialnya agar chat berikutnya tidak bergantung pada konteks yang hilang.

### STATUS TERBARU — aset visual tersedia di Library

Folder Library `/PFP Printer - Aset APK Baru` telah diperiksa dan berisi latar statis resmi, empat aset mekanisme v4, paket aset dinamis, layout Free/Small T1–T6 V3 beserta pemetaan JSON/bundle, serta layout Large+ V2 dan Dedication V2. Folder ini menjadi sumber kerja artwork untuk M2; tidak ada kebutuhan mencari paket aset di tempat lain. Aset yang akan dipakai runtime tetap harus disalin dan diverifikasi di repository.

### DITERIMA — repository tetap public

Pengguna secara eksplisit memilih repository `yogaadiari-sys/Printer-Live` tetap public pada 31 Desember 2026. Jangan menanyakan ulang atau mengubah visibilitas tanpa instruksi baru. Tetap lindungi kredensial, signing secret, dan aset pihak ketiga yang tidak boleh dipublikasikan.

### DITETAPKAN — bahasa sederhana untuk semua chat

Semua chat proyek wajib menggunakan Bahasa Indonesia sehari-hari dan menganggap pengguna tidak memahami pemrograman. Istilah teknis harus dijelaskan singkat; laporan harus menyebut akibatnya bagi aplikasi, bukan membebani pengguna dengan jargon.


---

## K. Roadmap resmi dan batas antar-milestone — 31 Desember 2026

### DITERIMA — kunci semua masukan lebih awal di M1

M1 tidak hanya membuat kerangka aplikasi. M1 juga harus menemukan dan mengunci semua masukan yang dapat menghalangi M2–M4: sumber/master artwork, daftar profil kartu, bentuk data permintaan cetak, platform/sumber event, aturan coin/threshold/mapping/kuantitas, dasar perbandingan prioritas, pemecah seri, kebijakan job aktif, dan penanganan event tidak valid/antrean penuh. Jika ada bagian yang tidak dapat dipastikan, minta keputusan pengguna atau dapatkan persetujuan untuk menunda fitur tersebut. Tujuannya mencegah blocker baru muncul terlambat.

### DITERIMA — pisahkan hasil kerja M2, M3, dan M4

- M2 membuat satu mesin yang mencetak satu permintaan (PrintJob) dan membuktikan hasil visual dengan data contoh. M2 tidak membuat antrean produksi, consumer produksi, atau koneksi platform live.
- M3 membuat satu antrean produksi dan satu consumer yang memakai mesin cetak M2. M3 memakai data event contoh yang sudah dinormalkan; tidak memasang koneksi platform live.
- M4 menghubungkan platform sebenarnya ke antrean dan mesin cetak yang sudah ada, menyatukan status/tampilan dan menangani gangguan. M4 tidak membuat ulang mesin cetak atau antrean.

Alat contoh untuk preview M2/M3 hanya boleh ada untuk tes, bukan menjadi sistem runtime kedua.

### DITERIMA — urutan dependensi M1–M6

M1 memberi aset, aturan, dan kontrak data kepada M2/M3/M4. M2 memberi mesin cetak kepada M3/M4. M3 memberi antrean prioritas kepada M4. M4 memberi aplikasi terhubung kepada M5. M5 memberi hasil yang sudah diperiksa kepada M6. Jangan memulai tahap berikutnya sebelum hasil yang dibutuhkan tersedia.

### DITETAPKAN — pekerjaan tidak dipecah menjadi micro-task

Satu milestone dikerjakan sebagai rangkaian utuh yang saling bergantung. Jangan membuat tugas terpisah per file/fungsi atau menghentikan pekerjaan untuk laporan administratif. Pecah hanya pada keputusan pengguna, pemeriksaan hasil visual, dependensi nyata, atau risiko yang memang perlu dipisahkan.

**STATUS: DITERIMA PENGGUNA pada 31 Desember 2026.** Ini adalah roadmap resmi pembangunan ulang. Jangan mengubah urutan atau batasnya tanpa alasan nyata dan persetujuan pengguna.


## L. Tampilan aplikasi lama sebagai acuan resmi

### DITERIMA — tampilan aplikasi baru mengikuti tampilan aplikasi sebelumnya

Pengguna meminta agar aplikasi hasil pembangunan ulang memiliki tampilan seperti PFP Printer sebelumnya yang belum selesai akibat masalah akses akun GitHub. Pembangunan dari nol hanya berlaku untuk source/implementasi; bukan izin untuk mendesain ulang tampilan atau pengalaman pengguna.

Yang sudah diingat sebagai persyaratan visual:
- Tampilan utama berpusat pada simulasi printer kartu PFP dan proses cetaknya.
- Bentuk printer, kepala cetak, rel/penggeser kiri-kanan, dan batang penghubung mengikuti tampilan lama.
- Lampu di bawah kepala cetak mati saat standby dan menyala hanya saat mencetak.
- Kertas dan lengkungan depan sudah menyatu pada gambar latar statis resmi. Kertas tidak bergerak; kartu/hasil cetak yang ditampilkan di atasnya harus mengikuti perspektif dan lengkungan permukaan.
- Tampilan dan proses Free/Small/Gift Large+/Dedication tetap berada dalam satu pengalaman aplikasi.

### BELUM DIVERIFIKASI — detail layar lama

Susunan persis tombol, menu, tulisan, navigasi, font, warna, jarak, ukuran elemen, dan seluruh keadaan layar harus dicocokkan dengan screenshot/video/referensi lama pada M1. Jangan mengarang detail tersebut hanya dari ingatan. Jika referensi tidak cukup, tanyakan pengguna sebelum membuat perubahan visual yang berarti.

Catatan historis tentang koordinat atau posisi lama tidak boleh langsung dipakai sebagai angka final sebelum skala dan artboard sumbernya dipastikan.


### DITERIMA — proporsi layar dari screenshot pengguna

Pada 31 Desember 2026 pengguna memberikan screenshot tampilan aplikasi lama (portrait, 691 × 1536 piksel) dan menjelaskan bahwa yang harus dipertahankan terutama adalah **proporsi susunan layar**.

Bagian yang menjadi acuan:
1. Header aplikasi di bagian atas: "PFP PRINTER" di kiri dan status koneksi di kanan.
2. Area printer utama sebagai bagian visual terbesar.
3. Area video pendamping dengan rasio 16:9 di bawah area printer.
4. Area kontrol di bagian bawah.

Batasan penting:
- Status bar Android (jam, notifikasi, baterai, sinyal, Wi-Fi, dan ikon sistem) bukan bagian aplikasi dan tidak boleh digambar ulang.
- Tombol "SIMULASIKAN GIFT LARGE" dan pesan diagnosis di sampingnya hanya untuk pengujian, bukan kontrol final.
- Jangan menyalin ukuran 691 × 1536 sebagai ukuran tetap. Sesuaikan layar secara responsif sambil menjaga proporsi.
- Jangan menghapus/mengubah area video atau mendesain ulang susunan layar tanpa konfirmasi pengguna.


## M. Video pendamping dan suara mekanisme printer — diterima pengguna

### DITERIMA — perilaku video pendamping

- Area video pendamping di bawah area printer memakai rasio 16:9.
- Video default terus berulang saat tidak ada gift yang sedang diproses.
- Ketika ada gift yang diproses, video pendamping berganti otomatis ke video yang sesuai.
- Setelah cetakan gift selesai, video kembali ke video default.
- Pengguna dapat memasukkan dan mengatur video melalui menu Pengaturan.
- Video tidak perlu HD; harus jelas, tidak buram, dan tidak patah-patah.

### DITERIMA — suara mekanisme printer

Suara kepala cetak, proses cetak, dan slider/rel harus natural serta sinkron dengan gerakan. Efek suara kertas hanya dipakai bila ada sumber yang sesuai dan tahapnya disepakati; keputusan kertas menjadi gambar statis tidak boleh diiringi suara yang menyiratkan kertas sedang bergerak.

### DITERIMA — batas performa media

Gunakan satu pemutar video aktif dan satu pengelola suara sederhana. Jangan memutar banyak video bersamaan, memproses media setiap frame, atau memuat seluruh koleksi ke memori. Ukuran video disesuaikan dengan area tampil dan hasil diuji pada perangkat sasaran.

### DITERIMA — letak dalam roadmap

- M1 memeriksa file video/suara dan mengunci perilaku pemilihan, pergantian, pengaturan, serta sumber suara.
- M2 membuat area video, satu pemutar video default berulang yang dapat diuji dengan perintah gift contoh, dan suara mekanisme yang mengikuti gerakan komponen bergerak.
- M3 menyediakan status job gift yang sedang aktif/selesai; tidak mengelola video atau suara.
- M4 menghubungkan gift sebenarnya ke pemutar video dan membuat menu Pengaturan untuk memasukkan/mengelola video.
- M5 menguji video, audio, dan animasi berjalan bersama.
- M6 memastikan semuanya bekerja dalam APK final.

### BELUM DIKUNCI — detail media yang perlu dipastikan di M1

- Apakah video dipilih menurut jenis gift, nama gift, atau aturan lain.
- Pergantian video terjadi saat event diterima atau saat job mulai dicetak.
- Perilaku video ketika beberapa gift menunggu.
- Apakah suara asli video diputar atau dibisukan.
- Apakah perlu tombol senyap/pengatur volume.
- Sumber file suara efek printer.

### DIBATALKAN — tafsir lebar panel printer 50%

Catatan sebelumnya keliru menafsirkan angka 50% sebagai lebar panel aplikasi. Setelah gambar asli diperiksa ulang, panel printer yang tampak di screenshot membentang hampir selebar layar, bukan setengah lebarnya. Tafsir "lebar panel = 50%" dibatalkan dan tidak boleh diterapkan.

### DITERIMA — area visual printer 50% tinggi area konten APK

Pengguna mengonfirmasi pada 31 Desember 2026 bahwa area visual printer menempati 50% dari tinggi keseluruhan area konten APK (di bawah status bar Android). Lebarnya tetap hampir memenuhi layar sesuai screenshot referensi. Angka 50% bukan ukuran lebar panel.


## N. Penilaian visual melalui preview PNG dan APK perangkat — aturan terdahulu disupersesi oleh BX

### HISTORIS — APK uji pernah diminta untuk penilaian visual dan gerakan
Pada tahap keputusan awal, pengguna meminta APK yang dapat dipasang untuk menilai tampilan/gerakan secara langsung pada HP. Catatan ini menjelaskan keputusan pada waktu itu; aturan deliverable yang lebih baru di bagian BX memperjelas jenis bukti yang wajib untuk setiap jenis penilaian.

### ATURAN AKTIF — rujuk bagian BX
- Penilaian komposisi/tampilan statis dilakukan melalui PNG preview aktual dari renderer yang sedang diuji. Untuk penempatan artwork di printer, PNG harus memperlihatkan printer, kertas, dan artwork pada posisi sebenarnya.
- Penilaian gerakan atau audio pada perangkat wajib menggunakan APK debug installable dari run yang sama. GIF/MP4 rekaman implementasi aktual boleh menjadi bukti tambahan, bukan pengganti APK.
- Jika satu checkpoint menilai tampilan statis sekaligus gerakan/audio pada perangkat, run yang sama wajib menghasilkan PNG preview dan APK.
- Jangan menerapkan butir historis pada bagian ini dengan menganggap APK sebagai pengganti preview statis. Bagian BX dan SPEC 10.2–10.4 adalah aturan yang berlaku.

## O. Konfirmasi wajib dan prompt kesinambungan

### DITETAPKAN — wajib bertanya saat chat bingung atau tidak yakin

Setiap chat wajib meminta konfirmasi pengguna bila setelah memeriksa catatan, repository, aset, dan bukti yang tersedia masih bingung, tidak yakin, menemukan dua kemungkinan makna, atau tidak memiliki dasar yang cukup. Jangan menebak, jangan memilih diam-diam, dan jangan memakai nilai sementara untuk keputusan yang memengaruhi tampilan, perilaku, aturan gift/coin, performa, atau arah pekerjaan.

Hentikan hanya bagian yang terdampak; bagian lain yang tidak bergantung pada ketidakpastian boleh diteruskan. Jangan mengulang pertanyaan yang sudah dijawab atau keputusan yang sudah disetujui.

### DITERIMA — prompt universal

Template prompt singkat untuk chat baru maupun chat yang terputus disimpan di `START_HERE.md`. Gunakan template itu untuk mengarahkan chat kembali ke repository dan `CURRENT_STATE.md`, tanpa harus menjelaskan ulang seluruh proyek.


## P. Koreksi tafsir ukuran 50% pada area printer

Tafsir sebelumnya yang menyatakan lebar panel printer = 50% dibatalkan. Screenshot menunjukkan panel hampir selebar layar. Pada 31 Desember 2026 pengguna mengonfirmasi arti angka 50%: area visual printer menempati 50% dari tinggi area konten APK, sedangkan lebarnya hampir memenuhi layar. Ketidakpastian ini telah ditutup; jangan tanyakan ulang.


## Q. Keputusan lama tentang kertas bergerak — SUPERSEDED

Keputusan sebelumnya yang menyetujui kertas sebagai gambar terpisah yang bergerak melalui Canvas telah digantikan secara eksplisit oleh keputusan pengguna pada 31 Desember 2026. Jangan memakai bagian ini sebagai spesifikasi aktif.

Acuan sambungan kertas Run #179 tetap tersimpan sebagai sejarah hasil visual lama, tetapi bukan lagi perilaku runtime untuk desain latar yang sekarang.

## R. Kertas menjadi bagian gambar latar statis — DITERIMA 31 Desember 2026

Pengguna meminta kertas menjadi satu gambar statis bersama meja/printer karena aset kertas bergerak sebelumnya tidak cocok perspektifnya dan berisiko menyulitkan implementasi. Pengguna menyetujui gambar latar yang memuat kertas lebar dengan lengkungan realistis di tepi depan.

Konsekuensi:
- Kertas dan curl adalah bagian dari satu gambar latar statis resmi.
- Tidak ada gambar kertas terpisah, animasi feed/curl, GIF/video kertas, transformasi kertas, atau ticker kertas.
- Latar dimuat sekali dan digunakan kembali.
- Kartu/hasil cetak tetap harus tampak tercetak di permukaan kertas. Saat melintasi bagian lengkung, tampilan kartu harus mengikuti perspektif dan lengkungan permukaan, bukan melayang atau menembus kertas.
- Cara pemetaan kartu ke bidang lengkung harus dibuktikan lewat APK. Jangan mengklaim berhasil sebelum diuji.

## S. Gambar latar statis resmi — DITERIMA 31 Desember 2026

Pengguna secara eksplisit memilih gambar terakhir yang dikirimnya (nama sumber upload: `15045.png`) sebagai latar statis resmi. File tersebut disimpan di Library sebagai:

`/PFP Printer - Aset APK Baru/PFP_Printer_Static_Background_With_Paper.png`

- Format PNG, 1536 × 1536 piksel.
- Memuat badan printer, meja, rel kiri-kanan, kertas, dan lengkungan kertas.
- Versi latar statis yang disetujui sebelumnya tidak lagi dipakai.
- Jangan mengganti atau membuat ulang gambar ini tanpa permintaan pengguna.
- File saat ini berada di Library, belum di-commit ke branch aplikasi.

## T. Empat komponen dinamis dan hubungan mekanis — DITERIMA 31 Desember 2026

Pengguna menyetujui empat PNG terpisah yang disimpan di Library folder `/PFP Printer - Aset APK Baru`:

1. `01_crossbar.png` — batang crossbar tipis.
2. `02_slider_left.png` — slider/bearing kiri.
3. `03_slider_right.png` — slider/bearing kanan.
4. `04_print_head.png` — print head yang menghadap ke bawah, sedikit ke arah dalam.

Paket lengkap: `PFP_Printer_Dynamic_Transparent_v4.zip`.

Aturan mekanik:
- Rel kiri-kanan bukan aset bergerak; keduanya sudah menjadi bagian gambar latar statis.
- Tidak boleh membuat rel kiri-kanan baru dalam aset dinamis.
- Slider kiri dan kanan adalah dudukan/bantalan yang mengitari dan meluncur pada rel statis. Slider bukan penjepit crossbar.
- Crossbar terhubung ke kedua slider dan bergerak bersama sebagai satu rakitan sepanjang rel statis.
- Print head terpasang pada crossbar dan bergerak kiri-kanan secara terpisah.
- Secara visual ada empat aset PNG terpisah; secara gerak crossbar+dua slider bergerak bersama, sedangkan print head bergerak sendiri.
- PNG dinamis v4 sudah diperiksa memakai RGBA dengan area transparan alpha 0. Ini membuktikan transparansi file, bukan kecocokan mekanis atau kelancaran animasi.
- Ukuran/anchor/batas gerak belum dikalibrasi terhadap latar dan belum diuji dalam APK. Lakukan kalibrasi di M2 tanpa membuat ulang aset kecuali pengguna meminta.



## U. Sumber aset visual dan persetujuan layout V3 — 1 Januari 2027

### DITERIMA — Library adalah sumber kerja aset yang tersedia

Folder Library ChatGPT `/PFP Printer - Aset APK Baru` telah diperiksa dan memuat:
- `PFP_Printer_Static_Background_With_Paper.png` sebagai latar statis resmi dengan kertas/curl menyatu.
- `01_crossbar.png`, `02_slider_left.png`, `03_slider_right.png`, dan `04_print_head.png` sebagai empat komponen mekanisme dinamis.
- `PFP_Printer_Dynamic_Transparent_v4.zip` sebagai paket komponen mekanisme.
- Artwork dan pemetaan Free/Small T1–T6 revisi V3, termasuk enam PNG individual, preview, GIF, JSON, dan bundle.
- Layout Large+ V2, Dedication V2, preview, dan `README_Pemetaan_Layout_Disetujui.txt`.

Tidak ada kebutuhan mencari, mengunduh, atau meminta ulang paket artwork dari sumber lain untuk memulai M2. Aset yang dipakai aplikasi harus diperiksa lalu dimasukkan ke repository/APK; Library bukan dependency runtime.

### DITERIMA — seluruh template Free/Small V3

Pengguna mengonfirmasi pada 1 Januari 2027 bahwa seluruh template tata letak Free/Small V3 T1–T6 telah disetujui. Pemetaan JSON V3 boleh digunakan sebagai dasar implementasi M2. Posisi, ukuran, gap, dan geometri yang telah disetujui wajib dipertahankan. Verifikasi melalui APK hanya memeriksa ketepatan implementasi, bukan membuka ulang persetujuan desain.

Status teks generik pada metadata JSON tidak boleh dipakai untuk meminta persetujuan ulang atas layout Free/Small V3 yang sudah diterima pengguna. Persetujuan ini tidak otomatis mengubah status persetujuan profil layout lain yang tidak disebutkan.

## V. Proporsi area visual printer — DITERIMA 31 Desember 2026

Pengguna mengonfirmasi bahwa area visual printer harus menempati 50% dari tinggi keseluruhan area konten APK (di bawah status bar Android). Lebarnya tetap hampir memenuhi layar dan mengikuti screenshot referensi. Angka 50% tidak boleh ditafsirkan sebagai lebar panel. Implementasikan sebagai proporsi responsif, bukan ukuran pixel tetap.


## W. Sumber event TikTok LIVE dan paket koneksi Dart — DITERIMA 31 Desember 2026

Pengguna mengonfirmasi platform sumber event adalah **TikTok LIVE** dan mengingat integrasi APK sebelumnya memakai PirateTok Dart versi 0.2.1. Nama package pub.dev yang tepat adalah `piratetok_live`; dependency untuk proyek baru dipin ke versi tepat `0.2.1` (bukan mengambang ke versi lain).

Catatan verifikasi dokumentasi pub.dev:
- Mendukung Android dan memerlukan Dart SDK >= 3.0.0.
- `TikTokLiveClient` menerima username dan menyediakan listener berdasarkan `EventType`.
- `TikTokEvent` memiliki `type`, `data` nullable map, dan `roomId`.
- Gift data memperlihatkan `gift.name`, `gift.type`, `gift.diamondCount`, serta `repeatCount`, `repeatEnd`, dan `groupId` pada pemrosesan streak.
- Untuk gift combo, `repeatCount` berisi total berjalan. `GiftStreakTracker` menghasilkan delta per event dan total streak sehingga mencegah penghitungan kumulatif berulang. Helper ini bukan pengganti deduplikasi transport/event duplikat; deduplikasi event sumber tetap memerlukan ID/identitas stabil yang diverifikasi dari payload.
- Package menyatakan tidak memiliki dependency eksternal dan menggunakan koneksi WSS langsung; ini bukan jaminan layanan TikTok tidak berubah atau selalu tersambung.

Batas implementasi:
- Package hanya berada di adapter koneksi TikTok. Queue, PrintJob, dan renderer tidak memakai tipe package secara langsung.
- Verifikasi payload nyata, reconnect, disconnect, dan kompatibilitas APK Android sebelum menganggap koneksi teruji.
- `TikTokEvent` hanya memuat `type`, `data`, dan `roomId`, tetapi audit source exact v0.2.1 menemukan identitas pesan pada payload protobuf: `WebcastGiftMessage.common` field 1 (`CommonMessageData.msgId` field 2), `logId` field 16, dan `orderId` field 28. Decoder PirateTok saat ini tidak meneruskan field-field tersebut ke event, sehingga adapter perlu mengeksposnya sebelum deduplikasi. `common.msgId` adalah kandidat kunci pesan utama dan wajib divalidasi pada LIVE nyata.
- `groupId` digunakan untuk mengelompokkan satu streak combo, bukan ID unik untuk setiap pesan. Manifest rekaman publik PirateTok memperlihatkan `groupId = 0` pada sejumlah gift non-combo yang berbeda. Jangan memakai groupId sendirian untuk deduplikasi.
- `diamondCount` adalah jumlah diamonds dari data gift. Jangan samakan dengan harga coin tanpa keputusan pengguna atau bukti mapping yang sah.
- Publisher pub.dev diberi status belum terverifikasi; periksa source dan lisensi paket sebelum rilis publik.

Rujukan: https://pub.dev/packages/piratetok_live/versions/0.2.1 dan https://pub.dev/documentation/piratetok_live/latest/piratetok_live/TikTokEvent-class.html


## X. Aturan pemulihan bisnis gift dari APK lama — 31 Desember 2026

### DITETAPKAN — pengguna tidak diminta menafsirkan istilah internal PirateTok

Pengguna mengingat bahwa integrasi aplikasi sebelumnya memakai PirateTok Dart 0.2.1. ChatGPT yang mengerjakan proyek bertanggung jawab memeriksa dan memulihkan aturan teknis yang pernah diterapkan; jangan meminta pengguna membedakan `diamondCount` dan coin atau mengingat nama field internal.

### STATUS AUDIT AWAL — APK belum tersedia sebelum unggahan pengguna

Pada audit sebelum pengguna mengunggah `app-release.apk`, repository resmi baru `yogaadiari-sys/Printer-Live` belum memiliki source aplikasi dan APK lama belum ada di Library yang dapat diakses. Dua alamat repository lama yang tercatat saat itu juga tidak dapat dibaca melalui koneksi GitHub (NOT_FOUND). Temuan historis ini diperbarui oleh hasil pemeriksaan APK pada bagian Y di bawah.

Pada saat audit awal tersebut, angka ambang coin, mapping gift ke jenis kartu, serta hubungan nilai PirateTok dengan aturan bisnis lama belum dapat dinyatakan terverifikasi. Jangan mengarang nilai, menyamakan `diamondCount` dengan coin, atau meminta pengguna memutuskan istilah teknis.

## Y. Audit APK aplikasi lama — 31 Desember 2026

### DITEMUKAN — APK lama tersedia dan dapat diperiksa

Pengguna menyerahkan `app-release.apk`. SHA-256: `17f8bdea5fac9dfddd92849ca5849f32b3596c6efff5129acc540befe7a603d6`; ukuran sekitar 20 MB. APK merupakan build Flutter release ARM64 dengan kode Dart AOT dan fingerprint snapshot Dart 3.14.0.

APK ini dipakai sebagai sumber untuk memulihkan semantik/aturan produk, bukan sebagai source code yang disalin untuk pembangunan baru. APK mengemas 12 layout JSON dan 12 artwork WebP kartu/dedication. Background `14095.jpg` dan komponen motion lama yang ada di APK tidak menggantikan aset visual yang sekarang sudah disetujui.

### DITEMUKAN — model gift dan tier lama

Snapshot kode memuat `NormalizedGiftEvent`, `GiftStreakDelta`, `GiftPrintRuleEngine`, `GiftTierThresholds`, `GiftTierOverrides`, dan `GiftTierResolution`. Nama field yang ditemukan meliputi `giftId`, `giftName`, `individualCoinPrice`, `streakId`, `repeatCount`, `senderUserId`, `senderUsername`, `senderDisplayName`, dan `liveSessionId`.

Pesan validasi lama menyebut harga koin individual serta batas tier. Ini membuktikan implementasi lama mengenal konsep harga koin individual untuk menentukan tier. Namun, belum membuktikan pemetaan `individualCoinPrice` dari field PirateTok tertentu. Jangan menganggapnya sama dengan `diamondCount` tanpa menelusuri adapter.

### DITEMUKAN — streak, antrean, dan lembar Free/Small

- Tabel `gift_streaks` menyimpan `streak_id`, `last_repeat_count`, dan `updated_at_ms` untuk melacak kemajuan combo/streak.
- Tabel `print_jobs` menyimpan nomor urut otomatis, prioritas, status `pending/active/completed`, dan payload. Indeks dispatch menggunakan `priority ASC, sequence ASC`; urutan nomor job menjadi pemecah ketika prioritas sama pada jalur database.
- Tabel `print_segments` hanya mengizinkan kapasitas 4, 5, atau 6. Kode validasi menyatakan gift Small dan job Free/Like dapat masuk lembar gabungan; hanya gift Large+ yang boleh diproses sebagai job mandiri.
- Job Large+ memuat profil dan konten dedication; profil harus dicetak sebelum FEED dedication.
- Preferensi Free mengenal Join, Follow, Like, dan Share. Klaim Join/Follow/Share dibatasi oleh kombinasi sesi LIVE, jenis event, dan ID pengguna. Like memakai penghitung jumlah tertinggi per sesi/milestone agregat.

### BELUM DITEMUKAN — konfigurasi override dan pemetaan katalog gift lama

File APK tidak menyertakan database SQLite, katalog/config gift JSON terpisah, atau pubspec.yaml. Nilai konfigurasi override dan tabel gift-ke-tier yang benar-benar dipakai aplikasi lama belum berhasil dipulihkan dari kode AOT. Pengguna kemudian menetapkan threshold default untuk pembangunan ulang: Kecil 1–49, Besar 50–299, Sangat Besar 300–499, Super Besar 500+. Nilai tersebut adalah keputusan pengguna, bukan hasil ekstraksi APK, dan harus bisa diedit melalui Pengaturan. Masih perlu ditelusuri bagaimana gift tertentu dipetakan ke tier/template, serta bagaimana adapter mengisi individualCoinPrice.

**Status keputusan:** struktur antrean dan kelompok cetak di atas menjadi bukti rekonstruksi. Threshold default ditetapkan pengguna; pemetaan katalog/override lama dan semantik kuantitas tetap terbuka.

## Z. Template acak ringan dan konektor LIVE yang dapat diganti — DITERIMA 31 Desember 2026

### DITERIMA — pilihan acak dari dua template pada setiap tingkatan

Pengguna menetapkan bahwa masing-masing tingkatan gift berbayar hanya mempunyai dua template. Aplikasi memilih satu dari dua template itu secara acak sederhana dengan peluang seimbang (sekitar 50:50) untuk setiap pekerjaan/kartu yang memerlukan template pada tingkatan tersebut.

Batas implementasi:
- Pilih ID template sekali ketika pekerjaan dibentuk dan simpan di pekerjaan; jangan mengacak ulang selama animasi atau setiap frame.
- Pengulangan template yang sama secara berurutan diperbolehkan. Jangan menambah riwayat, sistem anti-pengulangan, shuffle bag, atau mekanisme rumit lain.
- Pengacakan hanya memilih salah satu ID aset yang sudah tersedia. Tidak boleh membuat gambar baru atau memproses ulang artwork dan tidak boleh menambah beban render per-frame.
- Pasangan ID template utama sudah dipetakan dan diverifikasi; lihat bagian AA. Implementasi hanya perlu memilih salah satu ID yang sesuai secara acak per kartu.

### DITERIMA — konektor LIVE dapat diganti tanpa membangun ulang inti aplikasi

Pengguna ingin konektor LIVE dapat diganti pada masa mendatang bila PirateTok tidak lagi dapat diandalkan.

Keputusan arsitektur:
- Gunakan satu kontrak internal `LiveConnector` dan satu model event PFP Printer yang sudah dinormalkan.
- `piratetok_live 0.2.1` hanya menjadi implementasi adapter pertama (`TikTokLiveConnector`). Jangan biarkan tipe atau struktur data PirateTok masuk ke queue, PrintJob, pengatur prioritas, mesin cetak, renderer, atau UI inti.
- Konektor pengganti harus mengimplementasikan kontrak yang sama dan memetakan event platform baru ke model internal. Dengan demikian perubahan dibatasi pada adapter, pemetaan, dan tes integrasi; inti cetak dan antrean tidak perlu ditulis ulang.
- Hanya satu konektor aktif. Jangan menambah plugin dinamis, beberapa koneksi bersamaan, atau paket konektor cadangan ke APK sejak awal tanpa kebutuhan nyata, karena dapat menambah ukuran dan titik kegagalan.
- Penggantian tetap membutuhkan pekerjaan adapter dan verifikasi; umumnya diperlukan build APK baru. Keputusan ini bukan janji bahwa pergantian bisa dilakukan tanpa kode sama sekali.

**Alasan:** pemisahan batas konektor memberi jalan keluar bila satu paket/platform berubah, tanpa membebani APK sekarang dengan sistem plugin yang lebih berat. Kontrak dan rincian implementasi ada di SPEC.md bagian 13.1.2.

## AA. Pemetaan pasangan template gift — DITERIMA/TERVERIFIKASI 31 Desember 2026

### DITERIMA — dua template acak sederhana untuk setiap tier berbayar

| Tier bisnis | Tier layout | Template utama A | Template utama B | Halaman dedication tetap |
|---|---|---|---|---|
| Gift Kecil | `small` | `02_small_rose` | `03_small_ribbon` | — |
| Gift Besar | `large` | `04_large_spotlight` | `05_large_comet` | `10_dedication_large` |
| Gift Sangat Besar | `very_large` | `06_very_large_emerald` | `07_very_large_diamond` | `11_dedication_very_large` |
| Gift Super Besar | `super` | `08_super_ruby_crown` | `09_super_ruby_flourish` | `12_dedication_super` |

- Free menggunakan `01_free_classic` sebagai template tetap tunggal.
- Dua template utama dipilih acak 50:50 per kartu individual. Pengulangan diperbolehkan; tidak perlu anti-repeat, shuffle bag, atau pemilihan ulang per frame.
- Dedication bukan variasi acak ketiga; ini halaman tambahan tetap yang sesuai tier untuk Gift Besar ke atas. Urutan profil utama sebelum dedication tetap berlaku.

### DITEMUKAN — verifikasi aset

- Metadata `tier` pada 12 layout JSON paket v2 mengonfirmasi tepat dua template utama untuk setiap tier berbayar.
- Paket v2 berisi 9 artwork utama (1 Free + 8 gift berbayar) dan 3 artwork dedication.
- Seluruh 12 WebP runtime pada paket v2 cocok byte-per-byte dengan 12 WebP yang tertanam dalam APK lama (SHA-256 setiap file cocok).
- Dua belas JSON layout pada paket v2 tidak identik byte-per-byte dengan JSON di APK lama; beberapa font dan nilai layout berbeda. Gunakan paket v2 sebagai sumber metadata saat ini kecuali ada keputusan geometri yang lebih baru dan sudah disetujui.

### BATASAN — geometri khusus `04_large_spotlight` tetap dilindungi

Pengguna sebelumnya telah menyetujui artboard `04_large_spotlight` 1640 × 1500, footer 390 px, dan baseline Follow 1436 px. APK lama mengandung nilai tersebut. JSON `04_large_spotlight` pada paket ZIP v2 saat ini berbeda (1640 × 1390, footer 260 px, baseline Follow 1330 px). Pertahankan nilai geometri yang telah disetujui; jangan menyalin angka ZIP v2 yang berbeda ke runtime. Nilai template lain harus mengikuti layout masing-masing, bukan disamaratakan.

### BELUM DIVERIFIKASI — nilai coin dari event konektor

Audit string `libapp.so` APK lama menemukan `individualCoinPrice`/`individual_coin_price`, tetapi tidak menemukan key string `diamondCount`, `coinCount`, `TikTokLiveClient`, atau `roomId`. Karena APK adalah hasil kompilasi Dart AOT, ketiadaan string tertentu bukan bukti mutlak bahwa seluruh konektor tidak ada. Namun, APK tidak memberikan bukti yang cukup untuk memulihkan bagaimana nilai harga coin dipetakan dari PirateTok. Dokumentasi PirateTok 0.2.1 menampilkan `gift['diamondCount']` dan menyebutnya diamonds; kebijakan resmi TikTok membedakan Coins yang dipakai viewer untuk mengaktifkan Gifts dari Diamonds yang dipakai untuk mengukur popularitas LIVE. Karena itu, jangan langsung memasukkan `diamondCount` ke ambang coin sampai nilainya dibandingkan dengan harga coin yang benar-benar tampil di gift panel.

Rujukan: https://pub.dev/packages/piratetok_live/versions/0.2.1 ; https://in.tiktok.com/legal/page/row/virtual-items/en?lang=en . Catatan pihak ketiga tentang konversi atau estimasi coin tidak menggantikan verifikasi payload/katalog untuk akun dan wilayah penggunaan.

## AB. Audit metadata layout dan kebutuhan font v2 — DITEMUKAN 31 Desember 2026

### DITEMUKAN — artwork sama, metadata font berubah

- Seluruh 12 WebP runtime paket v2 cocok byte-per-byte dengan 12 WebP yang tertanam dalam APK lama. Perubahan yang ditemukan ada pada JSON layout.
- Sembilan layout utama mengubah keluarga font display name/Gratitude dari Roboto Serif ke Noto Serif Display. Follow berubah dari Roboto ke Noto Sans Display pada Free/Small, serta Noto Sans Display Condensed pada Large+.
- Tiga layout dedication mengubah headline, message, dan recipient ke Noto Serif Display dari Roboto Serif.
- Pada layout Large+ APK lama, font variations mencatat width 62.5 untuk Gratitude dan 75 untuk Follow. Nama keluarga condensed pada layout v2 perlu diimplementasikan dengan font variabel dan axis width yang sesuai, bukan menggandakan banyak font static.
- Paket artwork master/runtime tidak menyertakan font `.ttf` atau `.otf` yang dirujuk JSON. APK lama hanya menyertakan Roboto Serif Variable dan Roboto Variable. Jangan mengandalkan fallback perangkat karena hasil bisa berbeda antar-HP.

### DIGANTIKAN — usulan font Noto dari metadata v2 tidak dipakai

JSON v2 memang menyebut Noto Serif Display/Noto Sans Display, tetapi pengguna menjelaskan Noto pernah diganti karena terlalu tipis dan hasil cetaknya kurang jelas. Jangan bundel atau menerapkan Noto hanya karena nama keluarga font terdapat pada JSON.

### REKOMENDASI UNTUK KOREKSI PENGGUNA — Roboto Serif Variable + Roboto Variable

APK lama membundel Roboto Serif Variable (normal dan italic) serta Roboto Variable. Usulan awal: Roboto Serif bobot 700 (uji rentang 650–750) untuk nama/Gratitude, gunakan grade positif ringan jika perlu menambah ketebalan tanpa mengubah lebar; Roboto bobot 600–700 untuk Follow dan label. Hindari Thin/Light/Regular 400 untuk teks utama yang dicetak. Ini belum dikunci sebagai keputusan final sampai pengguna menilai hasil cetaknya. Ambil font dari sumber resmi dan sertakan lisensi; jangan mengandalkan font sistem.



### BATASAN — `04_large_spotlight`

Pertahankan geometri yang telah disetujui: artboard 1640 × 1500, footer 390 px, baseline Follow 1436 px. Pertahankan Gratitude minimum 96 px (sebelumnya sudah disetujui pengguna). JSON v2 saat ini mencantumkan `min_font_size_px: 96`, tetapi field `fit` masih menyebut min88; normalisasi harus mengikuti batas angka 96 dan menyelaraskan fit. Jangan menyalin height 1390, footer260, baseline1330, atau minimum88 ke hasil runtime.

## AC. Audit awal semantik `diamondCount` — diperbarui oleh metode pada bagian AD

- Dokumentasi PirateTok 0.2.1 membaca `gift['diamondCount']` dan menyebut nilainya sebagai diamonds.
- Kebijakan resmi TikTok menyatakan Coins digunakan untuk mengaktifkan Gifts dan jumlah Coins ditampilkan sebelum gift dipakai; TikTok mengukur popularitas LIVE dari Gifts menggunakan Diamonds. Dokumen resmi tidak menyatakan bahwa field `diamondCount` pada payload konektor adalah harga coin viewer.
- Dokumentasi pihak ketiga tentang TikTok web player mengklaim angka `diamond_count` pada katalog cocok dengan harga coin yang ditampilkan di gift panel. Ini petunjuk yang layak diuji, tetapi bukan dokumentasi resmi TikTok dan bukan bukti khusus untuk payload PirateTok 0.2.1 atau katalog akun Indonesia.
- Status audit awal ini telah dilengkapi dengan metode penyelesaian pada bagian AD: gunakan `giftId` untuk mencocokkan nilai katalog `diamond_count` dengan harga Coins gift yang sama, lalu map nilai per-unit jika cocok. Uji live masih wajib karena dokumentasi resmi TikTok membedakan Coins dan Diamonds sebagai konsep yang berbeda.

Rujukan: PirateTok 0.2.1 https://pub.dev/packages/piratetok_live/versions/0.2.1 ; TikTok Virtual Items Policy (diperbarui 22 Januari 2026) https://in.tiktok.com/legal/page/row/virtual-items/en?lang=en ; analisis pihak ketiga tentang katalog/player https://reelshift.app/blog/tiktok-gift-values .

## AD. Penyelesaian sumber harga coin dari PirateTok — METODE DITETAPKAN, UJI LIVE MASIH WAJIB

- Source PirateTok 0.2.1 menunjukkan `GiftStruct` membawa `id`, `name`, `type`, dan `diamondCount`; nilai `diamondCount` berasal dari GiftStruct protobuf field 12. `decodeGift` juga mengeluarkan `giftId` pada event. Helper menghitung total event dengan `diamondCount × repeatCount`, sehingga `diamondCount` adalah nilai per-unit dan `repeatCount` adalah kuantitas terpisah.
- Dokumentasi teknis katalog TikTok LIVE web player menyatakan field `diamond_count` menyimpan angka harga gift yang tampil di gift panel dalam Coins. Ini menjelaskan mengapa nama field protokol memakai kata diamond walau angka katalog dipakai sebagai harga gift. Kebijakan resmi TikTok tetap membedakan Coins yang digunakan untuk mengaktifkan gift dari Diamonds yang digunakan untuk mengukur popularitas/creator; jangan tertukar dengan saldo Diamonds payout creator.
- Jalur solusi: di `TikTokLiveConnector`, pertahankan `giftId`, `gift.name`, `gift.diamondCount` mentah, dan delta kuantitas. Cocokkan `giftId` dengan catalog row serta nilai Coins yang tampak untuk gift yang sama pada tes live; bila angka `diamondCount` sama dengan harga panel, map angka per-unit itu ke `individualCoinPrice` internal. Bila tidak sama, gunakan pemetaan katalog lokal `giftId → coinPrice`. Jangan menggunakan faktor konversi uang, payout Diamonds, `diamondTotal`, atau akumulasi combo sebagai tier harga individual.
- Tier dibandingkan dengan harga satu gift: 1–49, 50–299, 300–499, dan 500+. `repeatCount` dipakai untuk menentukan jumlah unit baru melalui `GiftStreakTracker`; total combo tidak menaikkan tier unit. Total event hanya dihitung terpisah bila diperlukan oleh aturan antrean yang kelak disetujui.
- Tes otomatis: batas 1, 49, 50, 299, 300, 499, 500; unknown/zero gift value; giftId yang sama; `repeatCount` kumulatif; delta streak; event final/duplikat. Tes live harus mencocokkan beberapa gift berbeda dan menyimpan sampel non-pribadi (`giftId`, `giftName`, `diamondCount`, harga coin panel) tanpa username/token.

Rujukan: PirateTok source (GiftStruct and decoder) https://github.com/PirateTok/live-dart ; TikTok Virtual Items Policy https://in.tiktok.com/legal/page/row/virtual-items/en?lang=en ; dokumentasi teknis katalog/player pihak ketiga yang menjelaskan `diamond_count` sebagai harga coin panel https://reelshift.app/blog/tiktok-gift-values . Pengamatan katalog webplayer adalah bukti teknis yang kuat untuk arah implementasi, tetapi tes live dengan `giftId` aktual tetap wajib sebelum produksi.
## AE. Prioritas gift berbayar dan giliran kartu Free — DITERIMA 31 Desember 2026

Pengguna menegaskan kembali aturan antrean:
- Dasar urutan adalah harga coin untuk satu gift individual (`individualCoinPrice`), bukan total combo/event.
- Seluruh gift berbayar yang masih menunggu diurutkan dari harga satuan tertinggi ke terendah. Gift dengan nilai lebih tinggi selalu dipilih lebih dahulu daripada gift bernilai lebih rendah yang masih menunggu.
- Kartu Free berada di bawah semua job gift berbayar yang sedang menunggu. Free baru dipilih ketika tidak ada job gift berbayar yang tersisa menunggu.
- Jika gift berbayar baru masuk ketika job Free masih menunggu tetapi belum mulai dicetak, gift berbayar itu harus didahulukan.
- Kuantitas/combo tetap terpisah dari harga satu gift: delta repeat menentukan jumlah unit baru, bukan kenaikan tier/prioritas per unit.
- Tetap satu queue dan satu consumer; jangan membuat jalur atau consumer paralel demi prioritas.

Konsekuensi yang diterima dari aturan ini: jika gift berbayar terus datang dan antrean gift tidak pernah kosong, kartu Free dapat tertunda. Free mendapat giliran ketika antrean gift berbayar kosong.

## Konfirmasi lanjutan — DITERIMA 31 Desember 2026
- FIFO untuk harga satuan sama: gift yang diterima lebih dahulu dicetak lebih dahulu di antara gift dengan harga sama.
- Job aktif tidak dipotong: selesaikan kartu yang sedang dicetak sampai tuntas. Gift berprioritas lebih tinggi yang masuk selama proses cetak akan dipilih setelah job aktif selesai, dengan tetap mengikuti urutan prioritas antrean.

Aturan antrean M3 kini terkunci: harga satu gift individual tertinggi lebih dahulu; FIFO untuk harga sama; job aktif selalu diselesaikan; Free paling akhir ketika tidak ada gift berbayar yang menunggu. `individualCoinPrice` tetap harus berasal dari pemetaan giftId/katalog yang diverifikasi; jangan mengurutkan berdasarkan `diamondCount` mentah sebelum kecocokan dengan harga coin panel terbukti. Spesifikasi dan tes wajib berada di SPEC.md bagian 13.4 dan 13.6; CURRENT_STATE.md mencatat status aktif.
## AF. Audit identitas pesan PirateTok, combo, dan aset — 31 Desember 2026

### DITEMUKAN — decoder PirateTok 0.2.1 membuang identitas pesan

Source package dipatok pada tag `v0.2.1`, commit `39249572ec211349020e5d7a2867f9af3ed71229`. Pemeriksaan `lib/src/proto/messages.dart`, `lib/src/events/types.dart`, `lib/src/helpers/gift_streak.dart`, dan `lib/src/http/api.dart` menemukan:
- `GiftStruct` mengeluarkan `id`, `name`, `type`, dan `diamondCount`; decoder gift mengeluarkan `giftId`, `repeatCount`, `repeatEnd`, `groupId`, object gift, `sendType`, serta `diamondTotal`.
- Protobuf WebcastGiftMessage memiliki `common` field 1, `logId` field 16, dan `orderId` field 28. CommonMessageData memiliki `msgId` field 2 dan `logId` field 12. PirateTok sudah memiliki parser Common yang membaca `msgId`, tetapi `decodeGift` tidak mengambil field `common`, `logId`, atau `orderId` untuk dimasukkan ke map event. `TikTokEvent` yang diterima listener hanya berisi `type`, `data`, dan `roomId`.

### PEMERIKSAAN ULANG SOURCE DAN PEMBUNGKUS EVENT — 31 Desember 2026

- Tag Git `v0.2.1` diverifikasi menunjuk ke commit `39249572ec211349020e5d7a2867f9af3ed71229`; `pubspec.yaml` pada commit itu menyatakan `piratetok_live` versi `0.2.1`. File `LICENSE` adalah 0BSD, yang mengizinkan penggunaan, penyalinan, perubahan, dan distribusi. Tag Git tidak memiliki tanda tangan terverifikasi dan halaman pub.dev menandai publisher belum terverifikasi; pin source dan pertahankan lisensi ketika melakukan fork/vendor.
- `Common.fromProto` hanya membaca field 1, 2, 3, 4, dan 7; ia tidak membaca `CommonMessageData.logId` field 12 dan tidak dipakai oleh `decodeGift`.
- `frames.dart` membaca `WebcastPushFrame.logId` field 2, lalu `wss.dart` memakainya untuk ACK. `parseResponse` membaca `WebcastResponse.messages[].msgId` field 3, tetapi `wss.dart` membuangnya sebelum memanggil router. Keduanya bukan pengganti `common.msgId` dan tidak boleh disatukan di satu properti bernama `logId`.
- `lib/src/http/api.dart` PirateTok hanya menyediakan pemeriksaan status LIVE dan metadata room; tidak ada pengambil katalog gift.
- Source `TikTok-Live-Connector` pada commit `a4acbbf0fbffec9bb794256aee8cc6a5e6647cb9` mencoba endpoint `webcast/gift/list/` tanpa tanda tangan terlebih dahulu, lalu beralih ke request bertanda tangan bila gagal/kosong. Namun dokumentasi terindeks yang ditemukan pada pemeriksaan 31 Desember 2026 menyatakan endpoint tersebut kini harus ditandatangani. Sumber publik ini tidak konsisten; keberhasilan request tanpa tanda tangan belum terbukti. PFP Printer hanya boleh mencoba request tanpa tanda tangan dengan `room_id` yang nyata; jangan memakai signed fallback atau layanan signing. Bila kosong/ditolak, gunakan mapping lokal `giftId → coinPrice` yang diverifikasi terhadap panel gift.
- Pemeriksaan ini hanya audit source. Belum ada payload WSS dari LIVE nyata, jadi kestabilan `roomId + common.msgId`, kestabilan semua varian `logId`, serta hubungan `orderId` terhadap update combo belum terbukti.
- Karena itu ID pesan belum dapat digunakan oleh adapter dari API package yang tidak dimodifikasi. Solusi yang disarankan adalah patch/vendor bagian decoder kecil di dalam adapter, bukan membuat ID sintetis dari nama pengguna, nilai gift, dan waktu.

### DITEMUKAN — groupId bukan identitas unik setiap gift

- Manifest rekaman testdata publik `calvinterest6` dan `happyhappygaltv` memperlihatkan `groupId = 0` pada beberapa gift non-combo yang berbeda. `groupId` harus dibatasi sebagai identitas combo/streak dan bukan kunci deduplikasi universal.
- `GiftStreakTracker` menyimpan total `repeatCount` hanya di memori, menghitung delta, dan menghapus state ketika `repeatEnd == 1`. Duplicate delivery atas pesan final setelah state dihapus dapat dibaca lagi sebagai total delta penuh. Helper tidak melakukan deduplikasi transport permanen, dan non-combo selalu menghasilkan delta satu.

### METODE YANG DIREKOMENDASIKAN — menambahkan deduplikasi sebelum hitung delta

1. Ekspos `common.msgId`, `common.logId`, gift-level `logId`, dan `orderId` dari decoder khusus adapter. Jangan biarkan struktur PirateTok bocor ke queue/PrintJob/renderer.
2. Uji pada LIVE nyata bahwa `common.msgId` terisi dan stabil untuk pesan yang sama, tetapi berbeda untuk tiap update combo sah. Jika terbukti, gunakan `roomId + common.msgId` sebagai kunci deduplikasi pesan; pertahankan `logId` sebagai metadata/fallback hanya jika stabilitasnya terbukti.
3. Perlakukan `orderId` sebagai kandidat penghubung transaksi/combo, bukan kunci untuk menolak semua pesan dari satu pengiriman. Beberapa pesan update combo dapat berbagi satu transaksi namun tetap membawa delta baru.
4. Lakukan deduplikasi sebelum `GiftStreakTracker` menghitung delta. Simpan event ID yang telah diterima dan `lastRepeatCount` streak secara lokal dengan cakupan room/session serta retensi terbatas, supaya reconnect tidak menghasilkan print job kedua atau menghitung ulang combo.
5. Jika identitas pesan pada LIVE sebenarnya kosong/tidak stabil, jangan menebak kunci alternatif. Tandai payload belum aman untuk auto-print sampai ada dasar yang dapat diuji.

Tes: dua gift non-combo berbeda dengan groupId 0 tetap diterima; duplicate message ID ditolak; combo 1→2→2-final memberi delta 1→1→0; pengiriman ulang final yang sama ditolak; update combo berbeda dengan orderId sama tetap dihitung menurut delta; reconnect melanjutkan state; pergantian room/session tidak mencampur state.

### DITEMUKAN — batas sumber katalog coin

- PirateTok v0.2.1 `lib/src/http/api.dart` hanya menyediakan pemeriksaan status LIVE dan pengambilan metadata room; tidak menyediakan pengambil katalog gift. Maka package tidak otomatis memberi daftar harga Coins untuk mencocokkan `giftId`.
- Ditemukan jalur tanpa layanan pihak ketiga: source TikTok-Live-Connector v2.7.0 (`zerodytrash/TikTok-Live-Connector`, commit `a4acbbf0fbffec9bb794256aee8cc6a5e6647cb9`) mengambil daftar gift room dari endpoint TikTok `webcast/gift/list/` dengan `room_id`, mencoba request unsigned terlebih dahulu, dan hanya mencoba request signed bila hasil unsigned gagal/kosong. Dokumentasi source menyatakan keberhasilan unsigned dapat bergantung pada reputasi IP. Signed fallback menggunakan sign-server/provider, sehingga bukan bagian dari rancangan PFP Printer tanpa keputusan dan biaya terpisah.
- Rancangan PFP Printer: coba endpoint TikTok langsung tanpa tanda tangan melalui adapter, cache katalog yang berhasil dengan masa berlaku terbatas, dan validasi baris berdasarkan `giftId`. Bila endpoint ditolak/kosong, gunakan mapping lokal `giftId → coinPrice` yang tervalidasi; jangan memakai API katalog pihak ketiga atau layanan signing berbayar.
- Field `diamond_count` pada katalog web player disebut oleh sumber teknis pihak ketiga cocok dengan harga Coins di gift panel, tetapi ini bukan definisi resmi TikTok dan bukan bukti untuk setiap payload PirateTok/region. Kebijakan resmi TikTok tetap membedakan Coins viewer dan Diamonds creator.
- Jangan menambahkan layanan katalog pihak ketiga/berbayar atau API key sebagai dependency. Verifikasi nilai `giftId` + `diamondCount` pada LIVE dan harga panel yang sesuai; bila tidak cocok, gunakan tabel lokal `giftId → coinPrice` yang dapat ditelusuri sumbernya. Tidak ada faktor konversi/payout yang boleh ditebak.

### DITEMUKAN — pemeriksaan file visual dan video

- Pada audit awal: background resmi PNG RGB 1536×1536; empat aset gerak v4 RGBA (crossbar 1490×54; slider kiri 252×265; slider kanan 253×265; printhead 476×309). README paket aset ketika dibuat memang menyatakan belum dikalibrasi mekanis. Setelah audit awal tersebut, pemasangan dan geometri visual sudah dipetakan pada peta v2 serta disetujui pengguna di bagian AL. Integrasi dan uji APK tetap belum dilakukan.
- Video LIVE acuan berukuran 720×1600, codec HEVC sekitar 23,96 fps, durasi 266,51 detik, dengan track AAC mono 44,1 kHz. Metadata dan beberapa cuplikan representatif telah diperiksa; sumber isi audio belum diidentifikasi dan seluruh video belum ditinjau.
- AUDIT PRA-PEMETAAN (HISTORIS): pemeriksaan cuplikan mengidentifikasi rol atas yang menyatu dengan background sebagai bagian diam dan crossbar lintang kedua sebagai komponen yang bergerak bersama slider pada rel samping. Pada saat audit awal ini koordinat, ukuran anchor, posisi standby, dan batas lintasan memang belum diukur. Ketidakpastian geometri tersebut kini telah ditindaklanjuti dan digantikan oleh peta mekanik v2 yang disetujui pengguna (bagian AL); gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.

### STATUS IMPLEMENTASI

Temuan di atas adalah hasil audit source/protokol dan aset, bukan uji live di akun pengguna. M1 tetap berjalan. Belum ada patch aplikasi, build, test APK, atau hasil visual baru. Lingkungan kerja yang diperiksa memiliki Java 21 tetapi tidak memiliki Flutter, Dart, atau ADB; resolusi DNS `pub.dev` juga gagal. Lakukan verifikasi payload LIVE dan keputusan media yang tersisa sebelum menyatakan M1 selesai.


## AG. Pemetaan proyeksi geometri kertas statis — 31 Desember 2026

### DITEMUKAN — batas 2D dari latar resmi
- Sumber: `PFP_Printer_Static_Background_With_Paper.png`, RGB 1536×1536, Library `/PFP Printer - Aset APK Baru`; file asli tidak diubah.
- Pada y220–1260, sisi kiri dapat didekati oleh `x_left(y)=338.8−0.22569y`; sisi kanan `x_right(y)=1196.1+0.22549y`. Cocok terhadap tepi gambar dengan sisa maksimum sekitar 2 piksel.
- Titik stasiun: y220 x289–1246; y500 x226–1309; y700 x181–1354; y900 x136–1399; y1100 x91–1444; y1220 x63–1472; y1260 x54–1480.
- Batas atas lembar tertutup rol horizontal. y≈220 adalah batas kertas yang tampak di bawah rol, bukan tepi asli lembar.
- Zona transisi lengkung diperkirakan bertahap pada y≈1220–1300. Muka curl terlihat kira-kira y1300–1436; batas bawah sebagian tertutup badan printer.
- Cuplikan video sekitar detik 100, 105, dan 180 menguatkan secara kualitatif bahwa bidang utama dan curl merupakan satu lembar berlanjut dan artwork dapat mengikuti bagian depan. Koordinat dari video tidak dipindahkan ke gambar baru.

### BATAS HASIL — belum menjadi geometri final untuk renderer
Pemetaan ini hanya proyeksi 2D dari gambar statis. Ia tidak menyediakan ukuran fisik, radius/kedalaman 3D, print-safe area, atau transformasi final artwork. Transformasi artwork di bidang utama dan curl harus dirancang serta diuji lewat preview APK sebelum dipakai. Tidak ada keputusan desain baru yang dikunci dari pengukuran ini.


## AG. Koreksi batas media cetak dan arah revisi peta template — 31 Desember 2026

### DIKONFIRMASI PENGGUNA
- Garis batas atas media cetak harus berada sejajar area label **BIDANG UTAMA** pada peta geometri, bukan pada batas paling atas kertas yang terlihat tepat di bawah roller. Bagian di atas garis batas tersebut bukan media cetak. Peta v2 saat ini menandai sekitar y250 sebagai posisi draft; angka pixel akhir tetap perlu dicocokkan pada gambar/peta yang ditinjau pengguna.
- Garis biru bawah pada y1100 adalah jangkauan maksimum media cetak/gambar dinamis, bukan target yang wajib dicapai semua susunan template.
- Batas kiri dan kanan harus ditentukan mengikuti bentuk sisi kertas, dengan margin aman ke dalam agar kartu tidak terlalu dekat ke tepi kertas.
- Kartu pertama yang sudah penuh tetap tampak sebagian ketika lembar yang sama masuk ke zona transisi curl oranye. Itu simulasi kelanjutan satu lembar, bukan kartu tambahan.

### ATURAN PEMETAAN TEMPLATE YANG DIKONFIRMASI
- Free/Small T1–T6 (susunan 4/5/6 kartu) memiliki tiga kelas ukuran: normal, agak besar, dan besar. Pertahankan ukuran relatif, jarak, serta posisi dari layout yang disetujui; sesuaikan skala secara proporsional ke media cetak baru. Lingkaran avatar/garis nama sebagai panduan boleh dipakai hanya di dalam bingkai kartu.
- Large+ dan Dedication satu lembar untuk satu kartu; rasio artwork asli tidak boleh direntang. Ukurannya harus terasa pantas sebagai reward, cukup besar tetapi seimbang dengan media dan tetap memiliki margin kiri/kanan.
- **Dikonfirmasi pengguna:** margin aman kiri/kanan adalah inset 5% dari lebar lokal kertas pada setiap posisi y. Nilai ini berlaku sebagai batas tata letak; bukan jarak pixel tetap. Garis hijau pada peta v2 mewakili margin yang disetujui.

Hasil kerja peta v2 adalah draft geometri, bukan persetujuan implementasi. Revisi selanjutnya harus memperlihatkan ukuran/jarak template nyata di dalam batas area yang benar sebelum koordinat disimpan sebagai layout final.


## AH. Pemetaan layout yang disetujui ke latar kertas baru — DRAFT v2, 31 Desember 2026

### DIKONFIRMASI PENGGUNA — batas dan aturan pemetaan
- Batas atas media cetak sejajar label BIDANG UTAMA (y≈250 pada gambar 1536×1536); area di atasnya bukan media cetak.
- Batas bawah biru y1100 adalah jangkauan maksimum, bukan target setiap template.
- Margin aman sisi kiri/kanan 5% dari lebar lokal kertas telah disetujui.
- Free/Small T1–T6 mempertahankan 3 kelas ukuran (normal/agak besar/besar), jumlah kartu 4/4/5/5/6/6, serta jarak, ukuran relatif dan susunan dari sheet tata letak yang disetujui. Panduan avatar/nama hanya berada di dalam bingkai.
- Large+ dan Dedication satu lembar per kartu. Pertahankan rasio artboard asli tanpa peregangan; ukuran proporsional dan cukup besar dalam batas area cetak.
- Kartu parsial di curl adalah bagian dari raster kartu sebelumnya yang sama ketika masuk zona transisi oranye, bukan kartu, template, atau job tambahan.

### HASIL PEMETAAN v2 — DRAFT UNTUK REVIEW, BUKAN APPROVAL RUNTIME
- Sumber layout: 12 layout JSON dan artwork pada paket `PFP_Printer_Visual_Motion_Assets_v2.zip` di Library root. Sumber background: `PFP_Printer_Static_Background_With_Paper.png` 1536×1536. File background tidak diubah.
- Free/Small: satu homography dari bidang kertas background lama pada sheet layout yang disetujui ke quadrilateral media aman baru. Tiap slot kartu diukur pada sheet sumber sehingga posisi, ukuran relatif, jarak dan stagger dipertahankan. Panduan avatar dan garis nama dipotong di dalam frame.
- Kelas ukuran per pola:
  - T1 (4): besar, agak besar, normal, normal.
  - T2 (4): agak besar, besar, normal, normal.
  - T3 (5): besar, agak besar, agak besar, normal, normal.
  - T4 (5): agak besar, besar, normal, agak besar, normal.
  - T5 (6): besar, agak besar, normal, normal, agak besar, besar.
  - T6 (6): besar, agak besar, normal, normal, besar, agak besar.
- `04_large_spotlight`: artboard asli 1640×1500, rasio dipertahankan; geometri khusus footer390 dan Follow baseline1436 tetap berlaku.
- `05_large_comet` sampai `09_super_ruby_flourish`: masing-masing memakai profil artboard asli 1640×1390; fit menjaga rasio, faktor lebar 0.959084 pada area media aman v2.
- `10_dedication_large` sampai `12_dedication_super`: artboard asli 1640×1390; fit menjaga rasio, faktor lebar 0.959084 pada area media aman v2.
- `04_large_spotlight` memakai faktor lebar 0.888751 karena rasio artboard khusus 1640×1500. Semua artboard dipetakan dalam batas atas y250 dan batas bawah y1100 dengan margin aman samping.
- Kelanjutan kartu di curl disimpan sebagai perilaku renderer: gunakan raster kartu sebelumnya dan clip pada zona transisi y1220–1300; tidak dijadikan artwork statis tambahan dalam preview layout.

### OUTPUT v2
- `PFP_FreeSmall_T1-T6_Layout_Revision_v2.png`
- `PFP_LargePlus_04-09_Layout_Revision_v2.png`
- `PFP_Dedication_10-12_Layout_Revision_v2.png`
- `PFP_FreeSmall_T1-T6_Layout_Revision_v2.gif` — GIF tayangan pergantian enam pola Free/Small, bukan animasi mekanisme.
- `PFP_LargePlus_Dedication_Layout_Revision_v2.gif` — GIF tayangan pergantian profil Large+/Dedication, bukan animasi mekanisme.
- `PFP_NewPaper_Layout_Mapping_Revision_v2.json` — koordinat lengkap, metadata artboard, batas, dan aturan partial curl.
- `PFP_Layout_Mapping_Revision_v2_Bundle.zip` — seluruh file keluaran di atas.

**Status historis pada saat pencatatan:** hasil v2 waktu itu masih DRAFT untuk tinjauan pengguna dan belum menjadi koordinat runtime. Status persetujuan visual kemudian berubah: Large+ 04–09 dan Dedication 10–12 v2 disetujui pada bagian AI, sedangkan Free/Small diganti ukuran serta disetujui pada revisi v3 di bagian AJ. Desain yang disetujui belum diterapkan pada source aplikasi.


## AI. Persetujuan Gift Besar+/Dedication v2 dan pembesaran Free/Small v3 — 31 Desember 2026

### DISETUJUI PENGGUNA
- Peta visual Gift Besar+ template 04–09 dan Dedication template 10–12 pada revisi v2 disetujui. Pertahankan rasio artboard, ukuran, proporsi dan posisinya; jangan diubah tanpa instruksi baru.
- Susunan Free/Small versi v2 sudah dianggap baik dari sisi tata letak, jarak dan ukuran relatif sumber, tetapi pengguna meminta kartu lebih besar.
- Pengguna menegaskan pembesaran berlaku untuk **semua** pola Free/Small: T1/T2 (4 kartu), T3/T4 (5 kartu), dan T5/T6 (6 kartu). Tidak ada pola yang dikecualikan.
- Pembesaran harus menjaga ukuran relatif tiga kelas kartu (normal, agak besar, besar), jarak antar-kartu dan susunan dari sheet yang disetujui. Terapkan satu skala seragam per pola terhadap pusat susunan; jangan memperbesar kartu satu per satu atau mengatur ulang jarak.
- Semua bingkai harus tetap di dalam zona aman: batas atas BIDANG UTAMA y≈250, batas bawah maksimum y1100, margin kiri/kanan 5% dari lebar lokal kertas.

### HASIL REVISI v3 — DISETUJUI PENGGUNA 31 Desember 2026
- Faktor skala dari v2: T1 1.169612× (+17.0%); T2 1.155403× (+15.5%); T3 1.133213× (+13.3%); T4 1.144840× (+14.5%); T5 1.116724× (+11.7%); T6 1.129403× (+12.9%).
- Setiap faktor dibatasi oleh sudut kartu paling dekat dengan tepi quadrilateral area aman, lalu diberi clearance 4% dari faktor maksimum geometris. Clearance minimum kartu terhadap batas area aman adalah 13.4 px; semua slot tervalidasi berada di dalam.
- Hasil: `PFP_FreeSmall_T1-T6_Layout_Revision_v3.png`, `PFP_FreeSmall_T1-T6_Layout_Revision_v3.gif`, `PFP_NewPaper_Layout_Mapping_Revision_v3.json`, serta `PFP_Layout_Mapping_Revision_v3_Bundle.zip`.
- GIF v3 adalah pergantian enam preview layout statis, bukan animasi mekanisme printer.
- Pengguna menyetujui T1–T6 v3 pada 31 Desember 2026. Bekukan faktor skala, posisi, susunan, dan jarak; jangan ubah tanpa instruksi baru. Persetujuan ini adalah persetujuan desain visual, bukan klaim bahwa layout telah diintegrasikan atau diuji dalam APK.


## AJ. Persetujuan Free/Small v3 dan penyimpanan seluruh hasil layout — 31 Desember 2026

### KEPUTUSAN PENGGUNA
- Pengguna menyatakan setuju terhadap hasil Free/Small T1–T6 revisi v3 setelah peninjauan. Semua enam pola (T1/T2 4 kartu, T3/T4 5 kartu, T5/T6 6 kartu) disetujui dengan pembesaran yang telah dihitung; jangan mengubah ukuran, susunan, rasio relatif, atau jaraknya tanpa instruksi baru.
- Persetujuan Large+ 04–09 v2 dan Dedication 10–12 v2 yang sudah tercatat tetap berlaku. Ketiga kelompok ini menjadi acuan visual layout yang disetujui pada latar kertas baru.
- Batas layout tetap: atas BIDANG UTAMA y≈250, batas bawah maksimum y1100, inset 5% dari lebar lokal kertas pada masing-masing sisi. Clearance minimum Free/Small terhadap batas area aman tercatat 13.4 px.
- Kartu parsial di curl adalah kelanjutan raster kartu yang sama, bukan kartu atau job baru.

### PENYIMPANAN LIBRARY — DIVERIFIKASI
- Semua hasil pemetaan disimpan di folder Library `/PFP Printer - Aset APK Baru/` dan diperiksa ulang melalui daftar folder.
- Paket lengkap: `PFP_Layout_Mapping_Revision_v3_Bundle.zip`.
- Preview dan data terpisah: Free/Small v3 PNG/GIF, JSON v3, Large+ v2 PNG, Dedication v2 PNG, GIF Large+/Dedication v2, enam PNG individual T1–T6, dan `README_Pemetaan_Layout_Disetujui.txt`.
- Latar resmi dan empat aset dinamis v4 sudah berada di folder Library tersebut sebelum penyimpanan hasil pemetaan; file sumber ini tidak ditimpa.

### BATAS PERSETUJUAN DAN LANGKAH BERIKUTNYA
- Persetujuan ini mengunci desain layout, bukan implementasi source aplikasi dan bukan validasi APK.
- Langkah berikutnya: petakan posisi awal, anchor/titik sambungan, urutan layer, dan batas gerak empat aset dinamis v4 terhadap latar resmi dan video referensi. Semua ukuran harus diukur; koordinat, lintasan, durasi, dan kecepatan tidak boleh ditebak.
- Preview gerak berikutnya harus menghasilkan GIF yang benar-benar menunjukkan gerakan mekanisme. GIF pergantian layout statis tidak boleh dinyatakan sebagai animasi printer.


## AK. Konfirmasi pose standby dan pemetaan awal v1 — 31 Desember 2026 (HISTORIS; posisi v1 digantikan oleh v2)

### KEPUTUSAN PENGGUNA
- Pengguna mengonfirmasi pose pada `05_preview_on_approved_background.jpg` sebagai pose standby: rakitan crossbar-slider berada di posisi parkir atas, printhead berada di tengah sepanjang batang crossbar, dan lampu di bawah printhead mati.
- Yang tetap berlaku dari konfirmasi ini adalah susunan/pose standby tersebut. Angka koordinat awal yang dahulu dicatat pada bagian AK telah dikoreksi setelah titik lubang slider dan kuping printhead diperiksa; **jangan gunakan koordinat v1 di bawah. Gunakan hanya peta mekanik v2 pada bagian AL.**
- Istilah crossbar merujuk pada batang lintang tipis `01_crossbar.png`, bukan rol horizontal paling atas yang menjadi bagian latar statis. Batang crossbar terpasang melintang pada/di area printhead; jangan menyebut printhead berada “di atas” batang karena dapat menimbulkan arti posisi vertikal terpisah.
- Lampu bawah printhead hanya menyala pada fase pencetakan aktif.

### HASIL PEMETAAN STANDBY v1 — SUPERSEDED, JANGAN DIGUNAKAN
Koordinat berikut adalah pemetaan awal berbasis batas gambar yang kemudian terbukti tidak menjaga sambungan mekanik. Angka ini dicatat hanya untuk riwayat; peta v2 pada bagian AL menggantikan seluruh koordinat, ukuran render, dan urutan sambungan yang relevan:
- Crossbar: x251, y205, 1058×38.
- Slider kiri: x107, y200, 113×119.
- Slider kanan: x1318, y202, 110×115.
- Printhead: x670, y200, 195×127.
- Urutan layer: background statis → crossbar → kedua slider → cahaya lampu aktif → printhead.
- Detail peta v1 awal tersimpan dalam riwayat Git; `MECHANISM_MAPPING_v1.json` kini hanya penanda SUPERSEDED. Acuan aktif adalah `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.

### BATAS HASIL
- `PFP_Mechanism_Standby_Composite.png` dan `PFP_Mechanism_Motion_Study.gif` adalah hasil studi v1 yang telah digantikan; jangan gunakan sebagai acuan mekanik. Keluaran v2 tercatat pada bagian AL. Aset asli dan background tidak diubah.
- Rentang kerja bawah, ujung sapuan printhead, durasi, dan kecepatan pada GIF adalah ilustrasi untuk menilai hubungan mekanik, bukan angka final runtime. Kalibrasi final dilakukan ketika aset diintegrasikan ke satu renderer Canvas 2D dalam M2.
- Pemetaan ini tidak berarti source aplikasi sudah dibuat, APK sudah dibangun, atau gerakan sudah diuji di perangkat. M1 tetap aktif sampai gerbang lain selesai.


## AL. Koreksi sambungan mekanik crossbar, slider, dan printhead — 31 Desember 2026

### ARAHAN MEKANIK PENGGUNA
- Batang crossbar harus benar-benar terpasang pada dua kuping hitam kecil di sisi printhead, bukan hanya melewati posisi yang berdekatan.
- Kedua ujung crossbar harus masuk ke lubang besar yang saling menghadap ke dalam pada slider kiri dan kanan.
- Ketika rakitan bergerak turun, crossbar dan kedua slider harus tetap tersambung. Karena jarak kedua rel pada gambar melebar ke arah bawah, panjang tampilan crossbar harus bertambah mengikuti jarak kedua lubang slider. Saat kembali naik, batang memendek kembali.
- GIF studi pertama dinilai terlalu lambat; gerak studi revisi harus dipercepat.

### HASIL KOREKSI VISUAL v2 — DISETUJUI PENGGUNA 31 DESEMBER 2026
- Sumbu crossbar sekarang melewati pusat lubang besar kedua slider dan titik tengah dua kuping hitam printhead.
- Titik sumber PNG: lubang slider kiri (221.5, 132.5), lubang slider kanan (31.5, 132.5), kuping printhead kiri (37, 87), kuping printhead kanan (438, 87).
- Posisi standby pada latar 1536×1536: crossbar (206, 215, 1125, 41); slider kiri (107, 176, 113, 119); slider kanan (1318, 178, 110, 115); printhead (670, 200, 195, 127).
- Panjang crossbar dihitung ulang dari pusat kedua lubang slider pada setiap frame. Panjang bertambah dari sekitar 1125 px saat standby menjadi sekitar 1267 px pada titik turun ilustratif; ujung batang tetap masuk ke lubang slider.
- GIF v2 tersimpan sebagai PFP_Mechanism_Motion_Study_v2.gif: 65 frame terenkode, total durasi 2130 ms. GIF v1 berlangsung 6000 ms; v2 sekitar 2,8 kali lebih cepat.
- File pemetaan rinci: MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json. File v1 ditandai SUPERSEDED dan tidak boleh digunakan.
- Output: PFP_Mechanism_Standby_Composite_v2.png, PFP_Mechanism_Working_Composite_v2.png, dan PFP_Mechanism_Motion_Study_v2.gif.

### BATAS HASIL
- Pengguna menyatakan GIF dan pemasangan mekanik v2 sudah sesuai pada 31 Desember 2026. Hubungan crossbar–kuping printhead, ujung crossbar–lubang slider, dan pemanjangan batang saat turun diterima. Tidak perlu meminta persetujuan ulang untuk hubungan mekanik tersebut.
- Titik turun dan tempo pada GIF bukan angka final runtime. Kecepatan, percepatan, batas scan, dan kelancaran perangkat diukur saat implementasi pada satu Canvas 2D renderer.
- Aset PNG asli dan latar statis resmi tidak diubah. Tidak ada APK atau source aplikasi yang dibangun pada pekerjaan ini.

## AM. Implementasi awal core Dart M1 — 31 Desember 2026 (snapshot awal; diperbarui oleh AN)

### PERUBAHAN SOURCE DI BRANCH MAIN
- Commit pertama: 0de9c6c241e982ca539853f6420a0334f786fb30.
- Commit tes adapter: 29d44b4f91bf4ca9a2d98553ecfc78f8192dca79.
- File yang ditambahkan: pubspec.yaml, README.md, lib/pfp_printer.dart, lib/src/live/normalized_gift_event.dart, lib/src/live/piratetok_gift_payload_adapter.dart, lib/src/live/live_connector.dart, lib/src/live/gift_event_processor.dart, serta dua file tes di test/live/.
- Ini adalah core Dart platform-independen untuk M1, bukan UI Flutter atau scaffold Android. Belum ada implementasi transport WSS yang dimodifikasi.

### PERILAKU YANG TELAH DITULIS
- Semua identitas protokol disimpan sebagai field berbeda; kunci deduplikasi awal hanya roomId + commonMsgId.
- Kode tidak mengganti commonMsgId yang hilang dengan commonLogId, giftLogId, orderId, responseMessageMsgId, atau pushFrameLogId.
- Gerbang commonMsgIdVerified harus tetap false sampai payload LIVE nyata membuktikan stabilitas ID tersebut.
- Pemeriksaan duplikasi terjadi sebelum delta combo. Gift non-combo berbeda dengan groupId = 0 tetap diterima. Combo membutuhkan groupId nonzero dan ID pengirim; update count yang mundur serta pesan untuk streak final ditahan.
- orderId tidak dipakai sebagai kunci deduplikasi pesan atau alasan menolak semua pembaruan combo.
- State pesan dan combo dapat diekspor/diimpor, tetapi belum ada penyimpanan database atomik dengan pembuatan PrintJob. Belum aman untuk auto-print.
- diamondCount tetap nilai mentah; tidak ada konversi ke Coins.

### PEMERIKSAAN DAN BATAS
- 14 kasus tes regresi ditulis, tetapi belum dijalankan. Lingkungan kerja sesi pada 31 Desember 2026 memiliki Java 21, tidak memiliki Flutter/Dart/ADB, tidak memiliki ANDROID_HOME/ANDROID_SDK_ROOT, serta gagal resolve DNS untuk pub.dev, github.com, dan storage.googleapis.com.
- Tidak ada formatter, analyzer, unit test, APK, atau uji LIVE yang berhasil dijalankan pada perubahan ini.
- Tidak ada GitHub Actions yang dijalankan.
- Keputusan penggunaan ulang groupId sesudah streak final, kelengkapan common.msgId, perilaku transport saat reconnect, harga Coins, dan hubungan katalog/payload tetap memerlukan pembuktian LIVE. Jangan anggap tes source yang belum dijalankan sebagai hasil lulus.

## AN. Vendor PirateTok dan konektor LIVE PFP — 31 Desember 2026

### PERUBAHAN DI REPO MAIN
- Upstream yang disematkan: `PirateTok/live-dart`, tag `v0.2.1`, commit `39249572ec211349020e5d7a2867f9af3ed71229`. Source dilisensikan 0BSD; file LICENSE asli ikut disalin.
- Salinan lokal ditempatkan di `packages/piratetok_live/`; tidak membuat repo GitHub baru atau bergantung pada versi paket upstream yang bergerak.
- Patch lokal: decoder gift meneruskan `commonMsgId`, `commonLogId`, gift `giftLogId`, dan `orderId`; router/WSS juga meneruskan `responseMessageMsgId` dan `pushFrameLogId`. Enam properti tidak dicampur.
- Event `connected` dipindahkan: sekarang dikirim sesudah handshake WSS berhasil, bukan setelah hanya menemukan room ID.
- `TikTokLiveConnector` menyambungkan client PirateTok ke adapter payload internal PFP dan mengirim stream `NormalizedGiftEvent`, state koneksi, serta error. Mesin cetak/queue tidak menerima tipe PirateTok.
- Kode pemroses tetap mengharuskan commonMsgIdVerified=true sebelum menghitung unit gift. Default aman adalah false sampai LIVE nyata membuktikan ID tersebut stabil.

### TES TERTULIS DAN BATAS YANG BELUM DIBUKTIKAN
- 15 kasus tes tertulis (11 pemroses, 3 adapter, 1 protobuf metadata). Belum dijalankan karena tidak ada Dart/Flutter dalam lingkungan kerja sesi.
- Tidak ada uji WSS di LIVE nyata. Keberhasilan handshake, kelengkapan common.msgId, konsistensi duplicate delivery, identitas ulang groupId, combo saat reconnect, dan harga Coins belum diverifikasi.
- Snapshot state saat ini masih serialisasi memori; belum ada database yang menulis ID pesan, kemajuan combo, dan PrintJob secara atomik. Jangan izinkan auto-print.
- Tidak ada formatter/analyzer/unit-test yang diklaim lulus, tidak ada APK dibangun, dan tidak ada GitHub Actions dijalankan.
- Commit source: `0de9c6c241e982ca539853f6420a0334f786fb30` (core), `29d44b4f91bf4ca9a2d98553ecfc78f8192dca79` (tes adapter), `21a9b5cc8514fa3cba1acd8b2f48a7b3540ca2bc` (vendor transport dan konektor), `6dd7a6694aacb26aa3b1e66b26088337bb447796` (status connected setelah WSS), dan `73e97c6003e9ea5ed55366cd235a3167b48b612d` (router convenience metadata). README dan UPSTREAM.md diselaraskan pada commit `b7621d51fe6ea7c3fddac0893d721d7553bcdaf5`.

## AO. GitHub Actions boleh digunakan setelah preflight ketat — 31 Desember 2026

### KOREKSI ARAHAN KERJA PENGGUNA
- GitHub Actions **tidak dilarang**. Bila tool build/test tidak tersedia secara lokal dan Actions merupakan jalur yang diperlukan atau satu-satunya cara praktis, gunakan Actions.
- Kesalahan yang harus dicegah bukan penggunaan Actions itu sendiri, melainkan menjalankan workflow secara serampangan saat kode belum siap—padahal kesalahan pada source, dependency, path, konfigurasi, atau perintah bisa diperiksa lebih awal.
- Jangan men-trigger workflow sebelum audit seluruh perubahan, struktur file/import, dependency dan SDK, script/perintah, konfigurasi workflow, trigger dan potensi run ganda, working directory, permission/secret, serta lokasi artifact selesai.
- Jalankan formatter, analyzer, dan tes lokal bila tool tersedia. Bila tool lokal tidak tersedia, lakukan audit statis dan catat tes runtime yang belum terbukti; Actions boleh dipakai untuk membuktikan bagian yang memang tidak dapat diuji lokal.
- Jika satu workflow sudah lolos preflight, jalankan satu kali pada SHA yang tepat. Jangan menjalankan job duplikat/paralel. Bila gagal, baca log job/step yang gagal, temukan penyebab, perbaiki seluruh masalah yang dapat diketahui dalam commit baru, lakukan preflight ulang, lalu ulangi hanya bila ada alasan teknis.
- Catat SHA, run URL/ID, hasil job, dan artifact yang benar-benar tersedia. Jangan menyatakan sukses dari status yang tidak diperiksa.
- Workflow tidak perlu dijalankan hanya untuk perubahan dokumentasi atau sekadar untuk mencari tahu apakah kode siap. Persiapan workflow sendiri harus diaudit seperti source lain.
- Pada kondisi repository saat keputusan ini dicatat: branch `main` belum memiliki file workflow dan 15 tes Dart tertulis belum dijalankan. Belum ada workflow yang ditambahkan atau dijalankan dalam penyelarasan ini.


### KONTEKS UJI KONEKSI DAN PENGGUNAAN ACTIONS TERDAHULU — DIKONFIRMASI PENGGUNA
- Pengguna menegaskan bahwa pada pengembangan sebelumnya pernah dibuat APK uji koneksi LIVE dan koneksinya berhasil. Uji tersebut berasal dari repo/akun yang berbeda dari repo resmi sekarang. Perlakukan itu sebagai bukti bahwa jalur koneksi dasar pernah berhasil pada build terdahulu; jangan memulai narasi seolah koneksi belum pernah berhasil atau meminta pengguna mengulangi informasi itu.
- Keberhasilan uji koneksi lama **tidak otomatis membuktikan** source saat ini sudah membawa metadata protobuf, memiliki ID pesan stabil, tahan duplikasi, memproses combo/reconnect dengan benar, atau aman untuk auto-print. Lanjutkan dari celah yang memang belum diuji tersebut.
- Menurut pengguna, penggunaan GitHub Actions yang berlebihan dan tidak terarah pada pengembangan lama berkontribusi pada suspend repo/akun tersebut. Pelajarannya adalah disiplin preflight dan menghindari run yang tidak perlu—bukan larangan memakai Actions. Jika Actions merupakan satu-satunya jalur praktis, tetap gunakan setelah source/config diaudit.

## AP. Audit statis lanjutan core LIVE M1 — 31 Desember 2026

**Cakupan:** pembacaan source pada HEAD `main` `b7621d51fe6ea7c3fddac0893d721d7553bcdaf5`, setelah pemeriksaan branch dan seluruh file Dart yang terdaftar pada tree. Ini adalah temuan dari source; belum menjadi bukti perilaku runtime atau LIVE.

### DITEMUKAN — pembatalan saat pencarian room

- Pada `packages/piratetok_live/lib/src/client.dart`, `TikTokLiveClient.connect()` menunggu `checkOnline()` sebelum membuat `_stop`. Karena `disconnect()` hanya menyelesaikan `_stop` yang sudah ada, permintaan disconnect ketika pencarian room belum selesai tidak membatalkan pekerjaan sambungan. Perlu patch dan tes regresi sebelum konektor dipakai dalam lifecycle aplikasi.

### DITEMUKAN — sinyal akhir sesi belum sampai ke core PFP

- Router PirateTok mengubah Control action 3 menjadi `EventType.liveEnded`, tetapi `TikTokLiveConnector` hanya meneruskan status connected/reconnecting/disconnected, error, dan gift. Kontrak `LiveConnector` belum memberikan sinyal bahwa room LIVE benar-benar berakhir. Tanpa sinyal ini, core tidak boleh menghapus deduplikasi atau state combo hanya karena socket reconnect/terputus.
- Sinyal `liveEnded` perlu diteruskan sebagai event internal yang tidak membawa tipe PirateTok melewati adapter. Semantik akhir sesi tetap harus dibedakan dari putus jaringan.

### DITEMUKAN — batas state deduplikasi dan combo

- `GiftEventProcessor` menyimpan semua kunci `roomId + commonMsgId` dalam Set dan combo-final dalam Map. Belum ada batas retensi atau mekanisme kompaksi; Set dapat terus membesar selama sesi panjang.
- Kunci combo saat ini terdiri dari room, pengirim, gift, dan `groupId`. Setelah sebuah combo ditandai final, combo baru dengan kombinasi yang sama akan tetap ditolak sampai `clearRoom()` dipanggil. Apakah TikTok dapat menggunakan ulang `groupId` dalam satu room belum dibuktikan. Jangan menambahkan aturan reset berdasarkan perkiraan; uji LIVE diperlukan.
- `process()` mengubah state memori sebelum ada penyimpanan permanen. Saat transaksi database/PrintJob dibuat, desain wajib memastikan kegagalan commit tidak meninggalkan state memori seolah-olah event sudah diterima. Transisi state perlu dapat dihitung dari snapshot lalu dipublikasikan ke memori hanya setelah penyimpanan atomik berhasil, atau memakai mekanisme rollback yang terbukti.

### Batas cakupan tes dan struktur repository

- Dari 15 tes tertulis, satu tes package lokal membuat protobuf lalu memeriksa hasil `router.decode`; itu bukan tes WebSocket end-to-end, reconnect, atau LIVE nyata. Tes root juga belum dijalankan.
- Pemeriksaan tree `main` menemukan 46 entri. Import/path lokal yang diperiksa merujuk ke file yang ada. Root `pubspec.yaml` memiliki constraint Dart `>=3.0.0 <4.0.0`, dependency package PirateTok lokal, dan `test: ^1.24.0`; root belum mempunyai `pubspec.lock`. Package vendored memakai SDK `^3.0.0` dan tidak mempunyai dependency runtime eksternal.
- Tree `main` belum mempunyai `android/`, UI Flutter, aset runtime, atau `.github/workflows/`. Tidak ada workflow yang dijalankan. Pemeriksaan lingkungan saat ini menemukan Java, tetapi tidak menemukan Dart, Flutter, atau ADB; tidak ada formatter, analyzer, tes, atau build yang dapat diklaim lulus.
- Tidak ada source aplikasi yang diubah selama audit ini. Semua temuan di atas harus diselesaikan/dibatasi sebelum auto-print; `commonMsgIdVerified` tetap false.



## AQ. Perbaikan lifecycle LIVE dan workflow validasi Dart — 31 Desember 2026

### PERUBAHAN SOURCE DI BRANCH MAIN

- Perbaikan source dibuat dalam satu commit pada parent yang telah diaudit: `01c92b4c14ec8d83d1a39b56eb54c7be5a865e11` (parent `b7621d51fe6ea7c3fddac0893d721d7553bcdaf5`).
- Pada `packages/piratetok_live/lib/src/client.dart`, sinyal pembatalan sekarang dibuat sebelum pencarian room. Jika `disconnect()` diminta saat lookup masih berjalan, hasil lookup yang datang kemudian tidak akan memulai WSS atau loop reconnect; client memancarkan status `disconnected` lalu mengakhiri proses. Guard mencegah pemanggilan connect kedua saat lifecycle pertama masih berjalan.
- Pada `lib/src/live/tiktok_live_connector.dart`, jalur disconnect sebelum event connected diperlakukan sebagai pemutusan yang disengaja, bukan kegagalan koneksi. Status disconnected tidak dipancarkan ganda. Factory client dapat diinjeksi untuk tes lifecycle tanpa mengubah client produksi.
- Batas yang masih ada: request HTTP pencarian room yang sedang berjalan belum dibatalkan paksa. Pemanggilan disconnect diingat dan mencegah tahap WSS/reconnect setelah lookup selesai atau timeout; ini bukan pembatalan socket HTTP langsung.
- Dua tes lifecycle ditambahkan: satu untuk client PirateTok saat room lookup tertunda, dan satu untuk connector PFP saat disconnect sebelum koneksi pertama selesai. Total tes tertulis bertambah dari 15 menjadi 17.

### WORKFLOW VALIDASI

- File `.github/workflows/dart-core-validation.yml` ditambahkan pada commit source yang sama. Workflow aktif dan menggunakan satu trigger `push` ke `main` dengan filter path relevan, satu job, satu runner, permission `contents: read`, concurrency group per branch, serta timeout 20 menit.
- Action checkout dan setup Dart dipatok ke commit SHA: checkout v7.0.1 dan setup-dart v1.9.0. SDK Dart dipatok ke 3.14.5; cache dinonaktifkan agar tidak menambah variasi hasil.
- Urutan job: resolve dependency root, cek formatter seluruh source/test, analyzer root, tes root, resolve dependency PirateTok lokal, analyzer vendor, dan tes vendor. Workflow tidak membuat APK atau mengunggah artifact.
- Preflight statis dilakukan terhadap commit `01c92b4...`: parent tepat, tree tidak terpotong, semua file yang berubah dibaca ulang, import/path package yang diperiksa tersedia, SDK constraint cocok dengan Dart 3.14.5, action metadata dan pin SHA diperiksa, serta YAML workflow diparse. Root `pubspec.lock` dan scaffold `android/` memang belum ada; workflow ini hanya memvalidasi core Dart, bukan build Android.
- Workflow terlihat aktif melalui GitHub Actions API, tetapi endpoint daftar run menunjukkan **0 run** untuk `main` dan commit lifecycle pada saat pencatatan. Karena itu formatter, analyzer, dan 17 tes masih berstatus belum dijalankan. Jangan mencatat keberhasilan CI.
- README di branch `main` diperbarui pada commit dokumentasi `f805453b6fe74ba663f45f256578936fb9e05fa5`, yang menjadi HEAD `main` saat catatan ini dibuat.

### BATAS DAN STATUS

- Tidak ada uji LIVE baru, tidak ada bukti stabilitas `common.msgId`, tidak ada pembuktian penggunaan ulang `groupId`, dan tidak ada verifikasi harga Coins. Keberhasilan koneksi pada APK dari repo/akun lama tetap merupakan bukti terpisah dan tidak diperluas menjadi klaim bahwa source baru telah diuji.
- `commonMsgIdVerified` tetap false. Belum ada database/penyimpanan atomik yang menggabungkan ID pesan, kemajuan combo, dan PrintJob; auto-print tetap dilarang.
- Sinyal `liveEnded` dari PirateTok masih belum diteruskan melalui kontrak internal PFP. Retensi/kompaksi ID pesan dan semantik penggunaan ulang identitas combo juga belum diselesaikan.
- Lingkungan kerja saat audit tidak memiliki Dart, Flutter, atau ADB. Tidak ada formatter, analyzer, tes, build APK, atau uji perangkat yang dapat dinyatakan lulus.
- M1 tetap IN PROGRESS. Tidak ada pekerjaan M2 yang dimulai oleh perubahan ini.



## AR. Hasil validasi Dart core pada commit 8597d61 — 31 Desember 2026

### Hasil yang terbukti

- GitHub Actions run #6, ID `53005943653`, URL `https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53005943653`, selesai dengan conclusion `success`.
- Source dan workflow yang diuji berada pada commit `8597d61dde57bf447264c655eda771b5a05c9eff`. Commit tersebut adalah source SHA yang menjadi dasar validasi. README kemudian diselaraskan pada commit dokumentasi `0e24098eef95476088349c4215d9e12f99c40d86`; tidak ada perubahan source setelah SHA yang diuji.
- Dart SDK 3.14.5 berhasil dipasang. `dart pub get` untuk root dan package vendor berhasil.
- Formatter: `Formatted 12 files (0 changed)`. Cakupan mencakup seluruh `lib/`, `test/`, file client PirateTok lokal yang dipatch (`packages/piratetok_live/lib/src/client.dart`), dan tes vendor. Library PirateTok upstream yang tidak diubah sengaja tidak diformat ulang massal untuk menjaga bentuk source vendor.
- Analyzer root: `No issues found!`. Analyzer package vendor: `No issues found!`.
- Tes root: **15 tests passed** (11 gift processor, 3 payload adapter, 1 TikTokLiveConnector lifecycle).
- Tes vendor: **2 tests passed** (1 protobuf/router metadata, 1 client lifecycle). Total **17 tes lulus**.

### Riwayat kegagalan preflight/CI yang diselesaikan

- Run #1 pada `01c92b4...`, run #2 pada `b12bf431...`, run #3 pada `e53a66d...`, run #4 pada `03c8043...`, dan run #5 pada `428eaa4...` berhenti pada langkah formatter. Karena urutan job, analyzer dan tes pada lima run tersebut berstatus skipped, bukan gagal.
- Run #1 menemukan sepuluh file tidak mengikuti format: file PFP dan file vendor upstream. Cakupan formatter kemudian diperbaiki agar tidak memodifikasi seluruh library vendor yang tidak terkait.
- Run #2–#4 menunjukkan bahwa konektor PFP masih perlu mengikuti format Dart secara tepat. Run #5 menambahkan langkah diagnostik sementara yang mengeluarkan diff formatter aktual; tiga baris yang ditunjuk diperbaiki pada commit final.
- Langkah diagnostik sementara dihapus sebelum run #6. Workflow final tetap memiliki satu trigger push terfilter path, satu job, izin `contents: read`, action dipatok SHA, dan tidak membuat APK/artifact. Jangan mengulang percobaan formatter yang sudah diselesaikan ini.

### Batas bukti — jangan dilebihkan

- Lulusnya formatter, analyzer, dan tes 17 kasus membuktikan core Dart sesuai cakupan itu. Tes tersebut **tidak** memverifikasi WebSocket TikTok LIVE nyata, payload aktual, kelengkapan/stabilitas `common.msgId`, retransmisi, update combo, penggunaan ulang `groupId`, atau reconnect jaringan.
- Koneksi TikTok LIVE pada APK uji dari repository/akun pengembangan sebelumnya memang pernah berhasil sebagaimana telah dinyatakan pengguna. Hasil itu tetap bukti historis untuk build tersebut, bukan bukti bahwa source baru ini telah diuji LIVE.
- Perbaikan disconnect menyimpan permintaan putus saat room lookup masih berjalan dan mencegah WSS/reconnect dimulai setelah lookup selesai. Request HTTP yang sudah berjalan tidak dibatalkan secara langsung; ia harus resolve atau timeout.
- `commonMsgIdVerified` tetap false. Penyimpanan permanen atomik antara dedupe ID, state combo, dan PrintJob belum ada; auto-print tetap nonaktif.
- `liveEnded` belum diteruskan sebagai sinyal internal PFP. Retensi/kompaksi ID dan identitas combo, termasuk penggunaan ulang `groupId`, belum dibuktikan pada LIVE. Harga Coins per `giftId`, kontrak PrintJob/profil kartu, media/audio, hak publikasi aset, serta scaffold Flutter/Android juga masih terbuka.
- Tidak ada build APK, pemasangan pada HP, atau uji perangkat dalam run ini. M1 tetap IN PROGRESS dan M2 belum dimulai.



## AS. Sinyal akhir sesi LIVE dipisahkan dari disconnect transport — 31 Desember 2026

### PERUBAHAN KONTRAK DAN ADAPTER

- Pada source commit `9d0b631ef6bbf52e64cb6a10387d442fae0eda77`, kontrak platform-netral `LiveConnector` mendapat stream `liveEnded` yang membawa `roomId`. Ini terpisah dari `connectionStates` agar penghentian sesi LIVE tidak disimpulkan dari koneksi jaringan yang putus.
- `TikTokLiveConnector` meneruskan `EventType.liveEnded` dari PirateTok ke stream tersebut. Setelah event akhir sesi diterima, adapter memanggil `client.disconnect()` untuk menghentikan loop reconnect. Event akhir sesi berulang diabaikan; room ID kosong dilaporkan melalui stream error.
- Putus jaringan biasa tetap hanya menghasilkan status transport seperti disconnected/reconnecting dan tidak mengirim `liveEnded`. Dengan kontrak ini, lapisan aplikasi dapat mengaitkan pembersihan state room dengan sinyal akhir sesi yang eksplisit, bukan dengan reconnect.
- Tes tambahan memverifikasi bahwa fake client yang diputus secara biasa tidak mengirim `liveEnded`, sedangkan event akhir sesi mengirim room ID dan menghentikan konektor. Total tes bertambah menjadi 18: 16 root dan 2 vendor.

### VALIDASI CI

- Source commit yang diuji: `7936c6da081a993e591157996f512c46c2906725`.
- GitHub Actions run #7, ID `53006721345`, selesai `success`.
- Dart SDK 3.14.5 dan resolusi dependency root/vendor berhasil.
- Formatter: `Formatted 12 files (0 changed)`.
- Analyzer root dan analyzer vendor masing-masing melaporkan `No issues found!`.
- Tes root: **16 tests passed**. Tes vendor: **2 tests passed**. Total **18 tes lulus**.
- Workflow tetap satu trigger push terfilter path, satu job, permission `contents: read`, dan action yang dipatok SHA. Tidak ada build APK atau artifact.
- README diperbarui pada commit `713080bd53913e769002915b44eee89df448fa55`, HEAD `main` sesudah pembaruan itu.

### BATAS BUKTI

- Ini membuktikan translasi event dan penghentian reconnect pada fake client; bukan bukti bahwa TikTok LIVE nyata selalu mengirim Control action 3 atau bahwa event itu selalu tiba sebelum koneksi jaringan putus.
- Jangan membersihkan deduplikasi/combo karena status disconnected saja. Hanya sinyal `liveEnded` yang boleh menjadi masukan untuk keputusan akhir sesi.
- Pengujian `common.msgId`, retransmisi, update combo, penggunaan ulang `groupId`, reconnect nyata, dan harga Coins masih belum dilakukan.
- `commonMsgIdVerified` tetap false. Belum ada penyimpanan atomik ID pesan + state combo + PrintJob; auto-print tetap nonaktif.
- M1 tetap IN PROGRESS. Scaffold Flutter/Android dan APK belum dibuat; M2 belum dimulai.



## AT. Checkpoint kesinambungan M1 — 1 Januari 2027 (HISTORIS; SUDAH DIGANTIKAN)

Bagian ini merekam kondisi sebelum transaksi SQLite dan kontrak PrintJob gift selesai. Jangan gunakan HEAD, jumlah tes, status persistensi, atau urutan pekerjaan pada bagian AT sebagai kondisi sekarang. Status source terbaru berada pada bagian AU dan disiplin Actions wajib berada pada bagian AV; ringkasan operasional ada di CURRENT_STATE.md. Entri AT dipertahankan hanya sebagai riwayat keputusan/lifecycle sebelum perubahan berikutnya.

### HEAD dan source of truth

- Repository tetap `yogaadiari-sys/Printer-Live`; `main` adalah source aplikasi, aset runtime, tes, dan konfigurasi build; `project-notes` adalah kesinambungan dokumentasi.
- HEAD `main` pada checkpoint ini: `713080bd53913e769002915b44eee89df448fa55`.
- Source dan workflow dengan kontrak `liveEnded` diuji pada `7936c6da081a993e591157996f512c46c2906725`. Setelah tes lulus, hanya README yang diperbarui pada `713080bd...`; tidak ada perubahan source setelah SHA pengujian.
- Repository tetap public. Jangan membuat repository/proyek baru.
- Baca `START_HERE.md`, `CURRENT_STATE.md`, bagian SPEC yang relevan, `DECISION_LOG.md` terbaru, dan bila pekerjaan menyentuh mekanisme baca `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`. Jangan membuka/menggunakan peta v1.

### Bukti validasi terbaru

- GitHub Actions run #7, ID `53006721345`, selesai `success`: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53006721345
- Source SHA yang diuji `7936c6da081a993e591157996f512c46c2906725`.
- Dart 3.14.5; dependency root/vendor berhasil; formatter 12 file `0 changed`; analyzer root dan vendor `No issues found!`.
- 16 tes root lulus (11 pemroses gift, 3 adapter payload, 2 lifecycle konektor); 2 tes package PirateTok lulus (decoder/router metadata dan lifecycle client). Total **18 tes lulus**.
- Run #1–#5 sebelumnya berhenti pada formatter dan melewati analyzer/tes. Semua itu sudah diperbaiki sebelum run #6/#7; jangan mengulang run yang sama hanya untuk menguji hasil yang sudah dibuktikan.
- Workflow aktif satu job, satu trigger push terfilter path pada `main`, permission baca saja, actions dipatok SHA. Workflow memvalidasi Dart, bukan build APK.

### Implementasi lifecycle yang sekarang berlaku

- `TikTokLiveClient.connect()` membuat stop signal sebelum room lookup. Disconnect yang diminta saat lookup tertunda diingat; setelah lookup resolve/timeout, proses tidak melanjutkan ke WSS/reconnect dan mengirim disconnected. Request HTTP yang sedang berjalan belum dibatalkan paksa.
- Kontrak platform-netral `LiveConnector` memiliki `liveEnded: Stream<String>` terpisah dari `connectionStates`.
- `TikTokLiveConnector` meneruskan event akhir room PirateTok menjadi room ID pada `liveEnded`, lalu meminta client menghentikan loop reconnect.
- Disconnect/reconnect jaringan biasa tidak mengirim `liveEnded`. Jangan membersihkan state dedupe/combo hanya karena koneksi terputus.
- Tes menggunakan fake client dan membuktikan jalur lifecycle di atas. Belum ada bukti bahwa Control action 3 selalu dikirim/diterima pada LIVE nyata atau datang sebelum socket putus.

### Batas bukti dan pengaman wajib

- Pengguna pernah berhasil menyambungkan APK uji LIVE pada pengembangan/repository sebelumnya. Jangan menyebut koneksi dasar belum pernah berhasil atau memulai uji koneksi dasar dari nol. Namun keberhasilan build lama tidak memverifikasi source baru, enam ID, deduplikasi, combo, atau reconnect.
- `commonMsgIdVerified` wajib tetap `false` sampai payload TikTok LIVE nyata membuktikan `common.msgId` selalu tersedia, berbeda pada update combo sah, dan stabil saat retransmisi.
- Belum dibuktikan: identitas `groupId` setelah streak final/dipakai ulang; duplikasi antar-update; pemulihan combo setelah reconnect/restart; kelengkapan semua ID pada payload LIVE; harga Coins per `giftId`.
- `diamondCount` tetap data mentah dan bukan otomatis harga Coins.
- `GiftEventProcessor` masih mengubah state memori saat `process()` dipanggil. Jangan menyimpan snapshot sesudahnya secara terpisah lalu menganggapnya atomik. Desain transaksi harus menghitung transisi dari snapshot, menyimpan dedupe ID + state combo + PrintJob secara atomik, dan baru menerbitkan state memori setelah commit berhasil.
- Tidak ada penyimpanan permanen atomik, kontrak PrintJob/profil kartu final, harga Coins tervalidasi, keputusan media/audio final, pemeriksaan izin publikasi aset, UI Flutter, folder `android/`, `pubspec.lock`, APK uji, atau APK final.
- M1 tetap IN PROGRESS; jangan mulai M2 sampai gerbang M1 terpenuhi atau semua penundaan disetujui secara eksplisit.

### Urutan kerja berikutnya

1. Lanjutkan audit source dan pembuktian identitas pesan LIVE nyata: `common.msgId`, retransmisi, setiap update combo, final event, `groupId` reuse, dan reconnect. Jangan mengambil kesimpulan dari fake tests.
2. Rancang batas transaksi persisten serta bentuk `PrintJob`/profil kartu supaya dedupe ID, state combo, dan PrintJob dibuat atomik. Tangani kegagalan commit tanpa mengubah state memori.
3. Verifikasi katalog gift tanpa signing dengan room LIVE nyata; cocokkan `giftId` dan harga pada panel. Bila unsigned gagal/kosong, gunakan mapping lokal yang diverifikasi. Jangan memakai signing service berbayar.
4. Selesaikan keputusan video/audio dan hak publikasi aset sebelum scaffold Android memasukkan aset runtime.
5. Siapkan Flutter/Android dan build dasar setelah konfigurasi/dependency diaudit. Gunakan Actions bila lokal tidak mampu; preflight ketat dan satu run per batch pada SHA yang diperiksa. Jangan membuat APK untuk perubahan yang belum siap.

Bila belum tersedia room LIVE sumber uji, jangan mengarang data atau mengklaim bukti LIVE. Lanjutkan bagian source/kontrak/persistensi yang bisa diselesaikan dengan bukti repository, dan minta hanya satu informasi uji ketika benar-benar diperlukan.


## AU. Transaksi SQLite dan kontrak PrintJob gift — 1 Januari 2027

**Source:** repository yogaadiari-sys/Printer-Live, branch main, commit tervalidasi eb27d89aa3c3c999f172ff916c730674424e5199.

### Keputusan implementasi

- Pemrosesan event dipisahkan menjadi perhitungan murni (GiftEventProcessor.prepare) dan penyimpanan. Transisi dihitung dari snapshot combo lama yang telah tersimpan; fungsi perhitungan tidak mengubah state memori.
- Penyimpanan memakai satu transaksi SQLite untuk tiga jenis data: ID pesan yang diproses (processed_messages), kemajuan combo (combo_progress), dan seluruh PrintJob yang lahir dari delta event (print_jobs). Jika insert job mana pun gagal, seluruh transaksi termasuk ID pesan dan kemajuan combo harus rollback.
- GiftEventCoordinator memproses event satu per satu dan baru menerbitkan snapshot memori sesudah transaksi sukses. Jangan kembali ke pola processor memutasi memori lalu menyimpan snapshot belakangan.
- commonMsgIdVerified tetap false sebagai default. Enam identitas transport tetap terpisah. Kunci kandidat roomId + commonMsgId belum boleh dianggap terbukti sebelum ada sampel LIVE nyata.
- Satu unit gift baru menjadi satu PrintJob dengan ID stabil dari kunci pesan dan nomor unit combo. Combo memakai delta hitungan kumulatif; pesan final tanpa delta menyimpan identitasnya tetapi tidak membuat PrintJob baru.
- Harga Coins nullable sampai giftId dan nilai per unit cocok dengan katalog/panel yang benar-benar diverifikasi. diamondCount tetap data mentah, bukan harga Coins otomatis. Default katalog kosong.
- Pemilihan template per kartu memakai dua template yang sudah disetujui dengan peluang seimbang satu kali saat job dibuat. Large+ menyertakan dedication tetap. Job tanpa harga terverifikasi tetap awaitingCoinPrice; belum ada cetak otomatis.
- Nomor urut SQLite AUTOINCREMENT disimpan pada PrintJob untuk menyediakan urutan FIFO yang stabil. Ini belum membuat queue scheduler atau consumer.

### Batas keselamatan yang dipertahankan

- Tidak ada fallback ID dari nama pengguna, waktu, harga, groupId, atau orderId.
- Network disconnect/reconnect tidak menghapus deduplikasi atau combo. Pembersihan hanya boleh setelah event liveEnded eksplisit.
- Combo yang sudah final dan lalu memakai kombinasi room + sender + gift + groupId sama masih ditahan secara fail-closed. Ini dapat menahan combo baru yang sah jika groupId dipakai ulang; keputusan menunggu bukti LIVE nyata, bukan tebakan.
- Tidak ada Free/Like PrintJob, antrean produksi, batas antrean, consumer, katalog Coins terverifikasi, plugin SQLite Android, Flutter scaffold, APK, atau auto-print dalam commit ini.

### Bukti

GitHub Actions run #15, ID 53011397459, pada SHA eb27d89aa3c3c999f172ff916c730674424e5199 lulus:
- Formatter Dart: 16 file, 0 berubah.
- Analyzer root: tanpa masalah.
- Tes root: 26 lulus.
- Analyzer PirateTok: tanpa masalah.
- Tes package PirateTok: 2 lulus.
- Tes transaksi FFI membuktikan restart/replay tidak membuat job kedua, combo 1 → 2 → 2-final memberi delta 1 → 1 → 0, transaksi yang gagal setelah state combo sebelumnya tersimpan mempertahankan snapshot memori lama serta memungkinkan event dicoba ulang, dan benturan insert job kedua me-rollback job pertama bersama pesan/combo/ID.

Semua kelompok validasi dijalankan dalam satu workflow Actions gabungan. Run #12–#14 berhenti pada pemeriksaan format sebelum analyzer/tes; run #15 adalah run penuh yang lulus. Langkah diagnostik formatter sementara telah dihapus dari workflow. Semua bukti di atas berasal dari tes lokal/fake dan SQLite FFI pada runner CI. Ini **tidak** membuktikan common.msgId, retransmisi, combo/groupId reuse, reconnect, atau harga Coins pada TikTok LIVE nyata. M1 tetap IN PROGRESS. Jangan mulai M2 atau menyebut core ini siap auto-print.


## AV. Efisiensi GitHub Actions sebagai syarat mutlak — 1 Januari 2027

Pengguna menetapkan efisiensi penggunaan GitHub Actions sebagai **syarat mutlak**, bukan preferensi. Tujuannya adalah mencegah pemakaian workflow yang berlebihan/tidak perlu dan mengurangi risiko pembatasan atau suspend akun GitHub. Jangan mengklaim bahwa run tertentu menyebabkan suspend; penyebab suspend terdahulu tidak dibuktikan di catatan.

### Aturan wajib

1. Sebelum Actions, buat daftar lengkap semua pengujian: sudah lulus, belum diuji, gagal, dan yang memerlukan LIVE nyata/perangkat. Tes yang sudah lulus pada source tidak berubah tidak perlu diulang.
2. Gabungkan seluruh tes otomatis baru yang relevan dan bisa dijalankan tanpa sumber LIVE/perangkat ke dalam satu batch yang koheren. Jangan membuat satu workflow/run untuk setiap tes kecil.
3. Audit dan selesaikan seluruh source, tes, format, import/path, dependency, konfigurasi, dan workflow sebelum run. Jangan menggunakan Actions sebagai formatter interaktif, debugger sintaks, atau alat coba-coba.
4. Satu batch yang siap hanya boleh menjalankan satu workflow validasi gabungan pada satu SHA yang sudah diperiksa. Workflow yang sama mencakup formatter, analyzer, seluruh tes root, dan tes/analyzer vendor.
5. Bila gagal, baca seluruh log, temukan akar masalah, kumpulkan seluruh perbaikan dan tes regresi yang relevan, audit ulang, lalu jalankan satu validasi gabungan berikutnya. Jangan kirim fix satu per satu sehingga tiap commit memicu run baru.
6. Tidak ada workflow/run khusus untuk perubahan dokumentasi, diagnostik sementara, atau satu tes kecil. Jangan membuat run duplikat/paralel.
7. Run tambahan hanya dibenarkan jika kegagalan nyata memerlukan perubahan source baru, atau terdapat gerbang teknis/perangkat terpisah yang secara material tidak dapat digabung. Alasan harus dicatat.
8. Sebelum membuka kembali Actions, periksa apakah ada tes belum diuji yang dapat ditambahkan ke batch. Jangan berhenti setelah satu tes baru lulus bila masih ada tes otomatis terkait yang belum dijalankan.

### Pelajaran dari sesi 1 Januari 2027

- Run #8–#10 dan #12–#14 dipicu berurutan karena perubahan format/analyzer dikoreksi sedikit demi sedikit; beberapa run berhenti sebelum analyzer dan seluruh tes berjalan. Ini pemborosan yang seharusnya dicegah dengan audit dan penggabungan perubahan sebelum Actions.
- Run #15 (`53011397459`) pada SHA `eb27d89aa3c3c999f172ff916c730674424e5199` memvalidasi satu batch lengkap: formatter 16 file tanpa perubahan, analyzer root dan vendor lulus, 26 tes root dan 2 tes vendor lulus.
- Workflow diagnostik sementara sudah dihapus. Konfigurasi final kembali menjadi satu job gabungan.
- Jangan menganggap keberhasilan run #15 sebagai alasan mengulang semua tes setiap kali. Untuk pekerjaan berikutnya, inventarisasikan celah tes terlebih dahulu, tambahkan tes relevan sekaligus, dan gunakan satu run setelah audit menyeluruh.


## AW. Audit cakupan source/test M1 dan validasi gabungan — 1 Januari 2027

Source commit: 177cf4a81ece7e255161ba2d263c913428d1f718 pada branch main. Commit README-only sesudahnya adalah 939be7dd27fe7327469deef90d753b8df0bf5475; source aplikasi tidak berubah setelah SHA yang diuji.

### Hasil audit sebelum Actions

- Baseline run #15 (28 tes) diperiksa ulang. Tes yang sudah ada dan source tidak berubah tidak ditulis ulang hanya untuk menambah angka.
- Cakupan yang telah ada termasuk penolakan ketika identitas pesan belum diverifikasi/tidak ada; deduplikasi dan pemisahan room pada pemroses; delta combo 1 → 2 → 2-final menjadi 1 → 1 → 0; penolakan count yang turun; rollback transaksi; restart/replay; threshold dasar; template Small/Large; dan enam ID terpisah pada objek PrintJob.
- Celah yang benar-benar ditutup dalam satu batch: pemrosesan beberapa event yang dipanggil berdekatan sesuai urutan enqueue; pembersihan liveEnded untuk satu room tanpa menghapus room lain; retry melalui coordinator yang sama setelah commit gagal; round-trip enam ID transport dan queueSequence melalui SQLite/restart; mapping template Very Large/Super beserta dedication; validasi identitas/combo malformed dan input harga yang tidak sah.
- Tes commonMsgIdVerified sekarang memanggil coordinator tanpa mengisi parameter tersebut, sehingga yang dibuktikan adalah default tetap false.
- Implementasi menambahkan validasi fail-closed: groupId combo harus positif; pengirim setelah trim harus ada dan bukan kosong/0; repeatCount harus positif; repeatEnd harus 0/1; snapshot combo malformed tidak dipulihkan; nilai sumber/harga tidak positif tidak dapat mengaktifkan tier. Harga fixture tes tetap bukan bukti harga Coins LIVE.

### Perubahan satu batch

Lima file berubah dalam satu commit:
- lib/src/live/gift_event_processor.dart
- lib/src/live/print_job.dart
- test/live/gift_event_processor_test.dart
- test/live/gift_event_store_test.dart
- test/live/print_job_test.dart

Tidak ada dependency, workflow, konfigurasi, ataupun file vendor PirateTok yang berubah. Workflow yang sudah ada mencakup semua file source/test tersebut; perubahan README-only berikutnya tidak termasuk path pemicu Actions.

### Validasi CI

GitHub Actions run #16, ID 53014387828, pada source SHA 177cf4a81ece7e255161ba2d263c913428d1f718, selesai success:
- Formatter: 16 file, 0 berubah.
- Analyzer root: tanpa masalah.
- Tes root: 34 lulus.
- Analyzer PirateTok: tanpa masalah.
- Tes vendor PirateTok: 2 lulus.
- Total: 36 tes lulus.

Semua tahap berada dalam satu workflow gabungan. Tidak ada run tambahan untuk satu tes kecil atau untuk dokumentasi.

### Batas bukti dan langkah berikutnya

- Tes konkurensi, transaksi, adapter, dan lifecycle memakai data lokal/fake. SQLite diuji lewat FFI di runner Linux.
- Belum ada payload TikTok LIVE nyata untuk membuktikan keberadaan/stabilitas common.msgId, retransmisi, update/final combo, penggunaan ulang groupId, reconnect, maupun kecocokan harga Coins per giftId.
- commonMsgIdVerified wajib tetap false; katalog harga default tetap kosong; diamondCount bukan otomatis harga Coins.
- Adapter SQLite Android belum dibuat/diuji. Flutter UI, scaffold Android, APK, queue produksi, consumer, dan auto-print belum ada. M1 tetap IN PROGRESS; M2 tidak dimulai.
- Langkah berikutnya adalah bukti LIVE nyata dan penyelesaian gerbang M1 lain yang masih terbuka. Jangan mengulang audit/test batch ini atau menjalankan ulang run #16 bila source terkait tidak berubah. Jika room LIVE belum tersedia, minta satu informasi sumber uji ketika benar-benar diperlukan; jangan mengarang payload atau harga.


## AX. Pengamat TikTok LIVE manual dan Free Event — 1 Januari 2027 (HISTORIS; status uji kemudian diperbarui pada AZ)

### Implementasi yang diminta pengguna
Pengguna meminta alat uji TikTok LIVE mandiri melalui Dart, tanpa APK, dengan username akun publik yang sedang LIVE sebagai input workflow manual. Cakupan awal gift kemudian diperluas untuk mencakup event gratis: Follow, Share, Like, Comment, dan Join. Repository tetap `yogaadiari-sys/Printer-Live`; tidak dibuat repo baru.

### Bentuk implementasi
- `LiveConnector` dan `TikTokLiveConnector` diperluas dengan stream internal `activityEvents` yang memakai koneksi PirateTok tunggal yang sama dengan `giftEvents`.
- `PirateTokLiveActivityPayloadAdapter` menormalkan Follow/Share/Like/Comment/Join menjadi `NormalizedLiveActivityEvent`. Follow/Share memakai convenience sub-event router, bukan parent Social, untuk menghindari penghitungan ganda.
- Komentar hanya disimpan sebagai penanda ada/tidak; teks komentar, ID pengirim, username, dan nama tampilan tidak diteruskan ke model observasi. Like mempertahankan count dan total yang dilaporkan sumber; angka itu bukan jumlah Like unik.
- `tool/live_observer.dart` mengobservasi koneksi, error/reconnect, gift, enam ID transport, kemajuan combo, fingerprint pesan berulang, kandidat reuse `groupId`, Free Event, dan kecocokan katalog. Kunci HMAC acak per sesi membuat sidik identitas konsisten selama satu sesi saja.
- Pembatasan memori/log: maksimal 500 baris detail event; maksimal 10.000 fingerprint unik yang disimpan; respons katalog dibatasi 2 MiB; ringkasan Actions hanya memuat agregat.
- `.github/workflows/tiktok-live-observer.yml` memakai `workflow_dispatch` saja, input username publik dan durasi 180/300/480 detik. Tidak ada trigger otomatis pada push/commit. Langkah observasi maksimal 11 menit dan job 12 menit.
- Katalog dicoba melalui endpoint unsigned tanpa cookie, token, signing, proxy, atau signed fallback. Pencocokan dilakukan per giftId dan membedakan nilai sumber event dari field katalog. Nilai Coins final tetap memerlukan bukti panel gift LIVE.

### Batas yang tidak berubah
- Alat adalah pengamat saja. Tidak ada PrintJob Free/Like, pemrosesan klaim Free produksi, antrean, consumer, SQLite, renderer, controller, atau auto-print baru.
- Tidak ada perubahan terhadap transaksi `SqliteGiftEventStore`, aturan combo produksi, atau validasi harga produksi.
- `commonMsgIdVerified` tetap false sampai ada bukti LIVE yang memadai.
- Kandidat penggunaan ulang `groupId` dari pengamat bukan bukti; jangan melonggarkan fail-closed production dari satu sampel.
- Tes adapter/observer dan parser katalog tetap memakai data lokal/fake, dan kini dilengkapi sesi LIVE nyata pertama pada akun publik `momskitchenponorogo`. Run #1 berhasil menerima keenam jenis event; endpoint unsigned pada sesi nyata mengembalikan respons malformed.

### Validasi Actions
- Run #17–#20 gagal sebelum analyzer/tes karena kesalahan path/format selama penyusunan perubahan; run #21 lolos format tetapi analyzer menemukan Future katalog yang nullable. Seluruh temuan diperbaiki sebelum validasi gabungan berikutnya.
- GitHub Actions run #22, ID `53020594224`, pada SHA `b9c110c43afdc87deb7d5eeaf6152511fac778d7`, selesai **success**: formatter 22 file tanpa perubahan, analyzer root tanpa masalah, 46 tes root lulus, analyzer PirateTok tanpa masalah, 2 tes vendor lulus; total 48.
- Workflow LIVE manual run #1, ID `53022745889`, pada SHA `e016df25dd5f848beeef967762ec5d1de5911711`, selesai **success**. Handshake berhasil; observasi 300 detik; 109 Gift, Follow 5, Share 5, Like 121, Comment 30, Join 510. Tidak ada error koneksi. Tidak ada APK yang dibangun.

### Kelanjutan
Username publik `momskitchenponorogo` sudah diuji pada run #1. Jangan mengulang sesi yang sama tanpa alasan yang jelas. Klasifikasikan temuan sesuai bukti; pertahankan `commonMsgIdVerified=false`, jangan mengarang harga Coins, dan jangan mengubah aturan produksi tanpa bukti yang cukup.


## AY. Default username pengamat LIVE — 1 Januari 2027 (HISTORIS; hasil sesi diperbarui pada AZ)

- Pengguna memberikan username akun TikTok publik `momskitchenponorogo` sebagai sumber uji.
- File `.github/workflows/tiktok-live-observer.yml` diperbarui pada branch `main` agar input `username` memiliki default `momskitchenponorogo`. Input durasi tetap menawarkan 180/300/480 detik dan default 300 detik.
- Workflow tetap `workflow_dispatch` saja. Tidak ada run LIVE yang dimulai oleh commit konfigurasi ini; pengguna memulai sesi dengan membuka Actions dan menekan `Run workflow`. Username sudah terisi, jadi tidak perlu mengetik ulang.
- Commit konfigurasi: `e016df25dd5f848beeef967762ec5d1de5911711`. File dibaca ulang setelah commit dan nilai default terverifikasi.
- Workflow validasi inti tidak terpanggil oleh perubahan ini karena filter path-nya tidak mencakup file observer. Tidak ada alasan mengulang Run #22; bukti 48 tes tetap berlaku untuk source Dart pada SHA `b9c110c43afdc87deb7d5eeaf6152511fac778d7`.
- Repository bersifat public; nilai default username tercantum pada file workflow yang dapat dibaca publik. Pada saat catatan AY ini dibuat belum ada sesi LIVE nyata; sesi pertama kemudian dijalankan dan hasilnya dicatat pada bagian AZ. Tidak ada APK yang dibuat.


## AZ. Hasil sesi TikTok LIVE nyata pertama — 1 Januari 2027

### Sumber dan durasi
- Akun sumber uji publik: `momskitchenponorogo`.
- GitHub Actions: run #1, ID `53022745889`, status **completed / success**.
- Commit yang dipakai: `e016df25dd5f848beeef967762ec5d1de5911711`.
- Link: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53022745889
- Handshake berhasil pada 31 Desember 2026 19:09:18 UTC; ringkasan pengamatan dibuat 19:14:18 UTC. Durasi observasi setelah handshake 300 detik.
- Status koneksi: connecting 1, connected 1; error 0; reconnect 0; disconnected 0 saat ringkasan; sinyal LIVE berakhir tidak teramati.

### Event yang benar-benar diterima
| Event | Jumlah |
|---|---:|
| Gift | 109 |
| Follow | 5 |
| Share | 5 |
| Like | 121 |
| Comment | 30 |
| Join | 510 |

Semua enam jenis event diterima melalui satu koneksi. Like count sumber yang dilaporkan selama sesi berjumlah 1.421 (bukan jumlah Like unik); total Like terakhir yang dilaporkan 61.871. Dari 30 komentar, teks ada pada payload, tetapi tidak disimpan atau dicetak. Tidak ada PrintJob/SQLite/queue/auto-print.

### Bukti dan batas identitas
- `commonMsgId`: tersedia 109/109, 109 fingerprint unik, tidak ada pengulangan dalam sampel.
- `responseMessageMsgId`: tersedia 109/109 dan 109 fingerprint unik.
- `pushFrameLogId`: tersedia 109/109; 108 fingerprint unik; satu pengulangan.
- `commonLogId`, `giftLogId`, dan `orderId`: tidak tersedia pada 109/109 event.
- `commonMsgId` yang tersedia dan unik dalam satu sesi tidak membuktikan semantik ID, retransmisi, ataupun jaminan stabilitas. Tidak ada retransmisi yang teramati; `commonMsgIdVerified` tetap **false**.

### Bukti combo
- Ringkasan mencatat 108 event combo: satu event pertama yang terlihat telah berada pada repeatCount 101; 107 pembaruan delta; final 0; payload tidak valid 0; count turun 0; kandidat reuse groupId 0; ID final sama muncul lagi 0.
- Sesi dimulai ketika combo sudah berjalan, sehingga awal combo tidak diamati. Tidak ada final event, retransmisi, atau reuse groupId yang cukup untuk mengambil kesimpulan. Reuse groupId belum terbukti ataupun tersangkal.
- Jangan mengubah validasi produksi yang tetap fail-closed.

### Katalog dan batas harga
- Permintaan katalog publik unsigned mengembalikan data malformed.
- GiftId yang terlihat pada sampel (`5655` dan `7934`) tidak berhasil dicocokkan ke katalog.
- Nilai `diamondCount=1` pada event bukan bukti harga Coins. Harga Coins per gift belum terverifikasi; katalog produksi harus tetap kosong sampai ada pencocokan yang sah dengan panel/harga gift.
- Tidak ada signing service, cookie login, atau token pribadi yang digunakan.

### Kesimpulan operasional
- Transport LIVE untuk Gift, Follow, Share, Like, Comment, dan Join **terbukti menerima event** pada satu sesi akun publik selama 300 detik.
- Retransmisi, identitas ID permanen, final combo, reuse groupId, reconnect, akhir LIVE, dan harga Coins **belum teruji atau tidak dapat disimpulkan**.
- Tidak ada perubahan pada pemrosesan produksi, transaksi SQLite, PrintJob, queue, renderer, controller, atau auto-print; tidak ada APK dibangun.
- Jangan ulangi run otomatis atau menjalankan Actions lagi tanpa satu hipotesis uji baru yang jelas. Lanjutkan gerbang M1 lainnya dan selesaikan kegagalan katalog unsigned tanpa signing service.

## BA. Sesi TikTok LIVE nyata kedua dan validasi tambahan — 1 Januari 2027

### Validasi source dan tes
- Actions run #23, ID `53026115199`, pada commit `41212d9293e6f027bdf79850d054a91d8945ab06`, selesai success: 55 tes root dan 2 tes PirateTok lulus (57 total), analyzer root/vendor lulus. Batch ini memperkuat diagnostik katalog unsigned dan tes lifecycle konektor.
- Actions run #24, ID `53026738174`, pada commit `1dbb3854c234aaead9faf87a83dbb67b3c0b9cbd`, selesai success: 55 tes root dan 8 tes PirateTok lulus (63 total), analyzer root/vendor lulus. Perubahan commit ini berupa tes vendor untuk final combo, routing sinyal LIVE berakhir, dan reconnect loop; tidak mengubah kode produksi.
- Commit `1effafeb1d3a5d90e8cf22aa9c231d3250b88e69` pada `main` hanya memperbarui default workflow manual ke username publik `eripras3_` dan durasi 480 detik. Run LIVE #2 berjalan pada commit tersebut.
- Pada run #23/#24 formatter mengubah lima file di worktree sementara Actions, tetapi perubahan format itu tidak disalin kembali ke repository. Jangan menjalankan workflow hanya untuk format; sinkronkan saat batch source berikutnya yang memang dibutuhkan.

### Bukti LIVE nyata — Run #2
- Akun publik: `eripras3_`; GitHub Actions run #2 ID `53028585435`; status completed/success; handshake berhasil.
- Durasi input 480 detik. Observasi aktif sekitar 3 menit 31 detik dan berhenti karena penanda LIVE berakhir diterima, bukan karena error. Tidak ada error atau reconnect yang tercatat.
- Event: Gift 89; Follow 17; Share 8; Like 196; Comment 458; Join 208. Total 976 event. Like count yang dilaporkan 2.164 dan total Like terakhir 160.515; angka itu bukan jumlah Like unik. Isi komentar tidak disimpan atau dicetak.
- Gift memiliki 9 `giftId` berbeda. `commonMsgId` tersedia 89/89 dan 89 fingerprint unik; `responseMessageMsgId` tersedia 89/89 dan 89 unik; `pushFrameLogId` tersedia 89/89 dengan 84 unik/5 pengulangan. `commonLogId`, `giftLogId`, dan `orderId` tidak tersedia.
- `groupId` tersedia pada 85/89 gift, dengan 9 fingerprint unik dan 76 kemunculan berulang. Pengulangan tersebut sejalan dengan update combo yang sama; ini bukan bukti penggunaan ulang setelah combo final.
- Combo: 85 event; 9 event pertama yang terlihat; 76 pembaruan; 8 penanda final; payload tidak valid 0; count turun 0; kandidat reuse `groupId` 0; ID final yang sama muncul lagi 0.
- Sinyal `liveEnded` diterima. Ini membuktikan routing sinyal akhir LIVE pada sesi ini; reconnect nyata tidak teramati.
- Katalog unsigned: HTTP 200, Content-Type `application/json`, content-length 0, 0 byte diterima, parser menyatakan `invalid_json`. Sembilan giftId yang teramati tidak dapat dicocokkan. Penyebab respons kosong belum diketahui.
- Tidak ada payload mentah, identitas penonton, atau teks komentar yang disimpan. Tidak ada PrintJob, SQLite produksi, antrean, renderer, atau auto-print yang dijalankan.

### Kesimpulan dan batas bukti
- Run #2 cukup untuk melanjutkan implementasi penerimaan event, pemetaan final combo, dan alur akhir LIVE dengan tes integrasi; tidak perlu mengulang sesi LIVE yang sama.
- Dua sesi sama-sama menunjukkan `commonMsgId` hadir dan unik pada setiap gift yang tertangkap. Namun retransmisi tidak teramati, sehingga `commonMsgIdVerified` tetap false.
- Delapan final combo teramati pada run #2, tetapi `groupId` setelah final belum digunakan ulang dalam sampel. Pemakaian ulang groupId belum terbukti maupun tersangkal.
- Harga Coins belum terverifikasi. `diamondCount` tidak otomatis menjadi harga Coins; katalog produksi tetap `EmptyGiftCoinPriceCatalog`.
- Reconnect nyata belum teramati. Tes reconnect pada run #24 adalah tes tiruan, bukan sesi TikTok LIVE.
- Perubahan hasil pengamatan tidak mengaktifkan PrintJob/auto-print dan tidak memindahkan milestone ke M2.

## BB. Keputusan pengguna: optimasi performa tanpa mengorbankan kualitas — 1 Januari 2027

### DITERIMA — mutu visual maksimal dengan metode paling ringan dan sederhana
- Sasaran aplikasi adalah kombinasi terbaik antara pemakaian RAM/CPU rendah, gerakan halus, kualitas artwork utuh, kejernihan, sinkronisasi, dan hasil cetak realistis.
- Jangan menurunkan resolusi yang diperlukan, detail artwork, ketepatan gerakan, atau kualitas hasil hanya untuk mengejar angka RAM/CPU yang lebih kecil.
- Pilih metode paling sederhana, ringan, stabil, dan mudah dipelihara yang memenuhi hasil visual maksimal. Hilangkan pekerjaan berulang; gunakan ulang aset yang sudah disiapkan; batasi cache/resource; hentikan ticker saat idle; satu pemutar video dan satu renderer/ticker/controller sesuai arsitektur yang sudah disetujui.
- Jangan menambah renderer, queue, consumer, controller, ticker, worker, shader, simulasi fisika, atau package berat tambahan tanpa kebutuhan terukur.
- Kualitas dan performa harus dinilai bersama. Penyesuaian ukuran raster/cache hanya dilakukan setelah memeriksa artwork dan mengukur hasil pada perangkat sasaran; tidak boleh diperkecil secara membabi buta.
- Source yang tampak efisien atau tes Linux yang lulus bukan bukti APK sudah ringan. Klaim performa menunggu APK terpasang dan diukur pada HP sasaran, termasuk kelancaran, frame drop, CPU, RAM, serta panas/beban berkelanjutan bila alat pengukuran tersedia.

### CATATAN AUDIT — potensi kerja berulang di jalur SQLite LIVE
- Source `SqliteGiftEventStore.commitEvent()` saat ini memuat seluruh `combo_progress` melalui `_loadSnapshot()` di dalam setiap transaksi event. Ini merupakan potensi kerja berulang ketika jumlah combo aktif bertambah, bukan bottleneck yang sudah terbukti pada HP.
- Langkah LIVE M1 berikutnya perlu mengaudit cara paling sederhana untuk membaca hanya state combo yang relevan atau memakai snapshot satu coordinator yang sudah committed, sambil mempertahankan transaksi atomik dan satu alur pemrosesan. Tidak boleh menambah cache/worker/queue paralel sebagai jalan pintas.
- Pastikan event stream dari satu `LiveConnector` benar-benar disambungkan ke satu pengelola sesi, satu `GiftEventCoordinator`, dan satu store. `commonMsgIdVerified=false` tetap menahan pembentukan PrintJob sampai identitas pesan memiliki bukti yang cukup.
- Seluruh tes integrasi dan optimasi terkait harus digabung dalam satu batch source/test, diaudit statis, diformat sebelum CI, lalu satu validasi gabungan pada satu SHA. Jangan memicu Actions untuk dokumentasi atau formatter-only.
- README di branch `main` kemudian diselaraskan melalui commit dokumentasi `b4e9a4cedcaaad3639f9f5fd8dbe95a3fc3d0c69`; file ini tidak termasuk path pemicu validasi core.


## BC. Integrasi LIVE M1: pengelola sesi tunggal dan pemakaian ulang snapshot SQLite — 1 Januari 2027

### IMPLEMENTASI DI MAIN
- Commit implementasi: `c81e66e245055b3c5ae3065672d0cf996293c6e9`; commit pemulihan analyzer/komentar kontrak: `0e5be017f370280827b9ddc7917ef1c8ef9b54c7`.
- `LiveSessionManager` menerima satu `LiveConnector`, membuka satu `SqliteGiftEventStore`, dan membuat satu `GiftEventCoordinator`. Manager berlangganan stream gift, `liveEnded`, dan error. Status koneksi serta activity stream diteruskan tanpa membuat konektor lain.
- Manager memulai koneksi hanya setelah `connect(username:)` dipanggil dan menolak upaya connect kedua. `disconnect()` tidak membersihkan state.
- `commonMsgIdVerified` ditetapkan eksplisit `false` saat coordinator dibuka dan tidak disediakan sebagai parameter yang dapat diaktifkan dari manager. Event gift tetap menghasilkan status pemrosesan, tetapi tidak membuka transaksi SQLite, tidak menyimpan ID/combo, dan tidak membuat PrintJob. Tidak ada auto-print.
- `GiftEventCoordinator.open()` memuat snapshot combo dari SQLite satu kali. Saat event masuk, coordinator memprosesnya berurutan dan meneruskan snapshot committed terakhir ke `commitEvent()`. Untuk event yang boleh disimpan, transaksi hanya melakukan pemeriksaan ID pesan berdasarkan primary key dan menulis data yang berubah; tidak lagi memuat seluruh `combo_progress` di setiap event.
- Saat `liveEnded`, manager segera mengunci room dari event berikutnya, lalu mengantrekan pembersihan sesudah seluruh event sebelumnya yang sudah diterima. Transaksi menghapus ID pesan dan progress combo hanya untuk room itu; snapshot memori diubah tanpa pemindaian tabel baru. Riwayat PrintJob tetap dipertahankan.
- Rancangan mengandalkan satu coordinator sebagai satu-satunya pemilik store selama sesi. Jangan membuka beberapa coordinator yang menulis ke database sesi yang sama secara paralel.

### TES DAN VALIDASI
- Tiga tes baru pada `test/live/live_session_manager_test.dart`:
  1. Burst 30 event gift melewati satu manager; hasil menunjukkan identitas belum diverifikasi dan database tetap tanpa pesan, combo, maupun job.
  2. Status reconnect/disconnect dan pemutusan manual tidak membersihkan pesan/combo yang sudah tersimpan.
  3. `liveEnded` membersihkan hanya room yang dipilih dan mempertahankan row PrintJob historis.
- Tes combo 1 → 2 → 2-final, rollback transaksi, restart/replay, urutan event, dan pemisahan room yang sudah ada dipertahankan; tidak dibuat ulang.
- Actions run #25, ID `53033074747`, pada SHA `c81e66e245055b3c5ae3065672d0cf996293c6e9`, berhenti di analyzer karena import `gift_event_processor.dart` tidak dipakai. Formatter dan verifikasi format lulus; tes belum berjalan.
- Setelah import dihapus dan komentar lama yang menyebut pemuatan snapshot di dalam transaksi dibetulkan, Actions run #26, ID `53033220614`, pada SHA `0e5be017f370280827b9ddc7917ef1c8ef9b54c7`, selesai success: 58 tes root + 8 tes vendor = 66; analyzer root/vendor tanpa masalah.
- Formatter pada run #26 mengubah enam file di worktree sementara runner. Tidak ada commit format-only dan tidak perlu menjalankan workflow khusus format; sinkronkan hanya bersama batch source substantif berikutnya.

### BATAS BUKTI
- Dua pengamatan LIVE nyata sebelumnya tidak diulang. Run #26 menggunakan fake connector dan SQLite FFI pada runner Linux, bukan TikTok LIVE nyata dan bukan SQLite Android.
- `commonMsgIdVerified` tetap false; retransmisi natural dan semantik ID belum dibuktikan. Katalog harga Coins tetap kosong dan `diamondCount` bukan harga Coins otomatis.
- Reconnect nyata belum teramati; tes hanya membuktikan bahwa status reconnect/disconnect tidak membersihkan state. Adapter SQLite Android, penghentian paksa aplikasi, dan performa pada HP belum diuji.
- Pemindaian seluruh tabel SQLite per event telah dihilangkan, tetapi snapshot immutable masih disalin oleh `GiftEventProcessor.prepare` pada perubahan combo. Biaya salinan map ini bergantung pada jumlah combo aktif dan belum diukur; jangan menyebut jalur ini optimal sebelum pengukuran nyata.
- Ini menyelesaikan integrasi penerimaan LIVE M1 yang diminta, bukan seluruh M1. Tidak ada auto-print, antrean/consumer produksi, APK, UI, audio, aset, atau pekerjaan M2.


## BD. Pembuktian endpoint katalog gift Coins Indonesia — 1 Januari 2027

### DITEMUKAN — profil request browser tanpa signing berhasil
- Source TikTokLive Python v7 memiliki route `fetch_gift_list()` yang meminta `/gift/list/` tanpa tanda tangan. Dokumentasinya menyatakan katalog dapat diambil tanpa koneksi LIVE; parameter `room_id` yang diterima route tidak dipakai pada request katalog global.
- Probe awal dengan request sederhana mengembalikan HTTP 200 tetapi body 0 byte. Ini bukan bukti endpoint selalu kosong; request tersebut tidak menyertakan profil browser yang lengkap.
- Request berikutnya menggunakan 27 query parameters browser, header browser, region `ID`, bahasa aplikasi `id`, bahasa browser `id-ID`, serta routing cookie statis `tt-target-idc=useast1a`. Cookie ini bukan `sessionid`, bukan sesi login, dan bukan token akun. Probe tidak memakai username LIVE, login, signing service, API key, proxy, atau WebSocket.
- Respons berhasil: HTTP 200, `status_code=0`, JSON valid sebanyak 3.906.705 byte; 897 baris gift, 889 ID dengan satu harga positif yang tidak ambigu, dan 4 ID yang muncul duplikat sehingga harus dikecualikan.

### HASIL PEMBANDINGAN — tiga sampel event cocok
- `giftId=17359` Caterpillar Chaos: nilai mentah event lama 149, katalog `diamond_count=149`.
- `giftId=10716` Blow a kiss: nilai mentah event lama 1, katalog `diamond_count=1`.
- `giftId=1546655` Nusantara Coin: nilai mentah event lama 1, katalog `diamond_count=1`.
- Kecocokan 3/3 adalah bukti konsistensi nilai mentah per-unit event dengan field katalog untuk tiga ID tersebut. Ini belum membuktikan seluruh entri sama dengan harga Coins panel Indonesia; pembandingan visual/panel masih merupakan bukti terpisah.

### DITETAPKAN — arah implementasi selanjutnya
- Gunakan endpoint katalog global tanpa `room_id` dengan profil request browser yang terbukti, bukan profil minimal yang menghasilkan body kosong.
- Respons aktual sekitar 3,9 MB. Batas 2 MiB pada implementasi `main` tidak cukup; gunakan batas streaming keras 8 MiB, timeout, dan parsing gagal-aman.
- Pertahankan hanya ID tunggal dengan nilai `diamond_count` positif. Jika suatu `giftId` muncul lebih dari sekali, perlakukan sebagai ambigu dan jangan memilih salah satu harga.
- Katalog yang berhasil harus dipakai sebagai data sumber harga dengan pencocokan `giftId` dan nilai mentah per-unit. Jangan mengubah `commonMsgIdVerified=false`, jangan menghasilkan PrintJob/auto-print sebelum gerbang identitas dan bukti panel yang diperlukan diselesaikan.
- Jangan menambah API katalog pihak ketiga/berbayar atau signing service. Jangan mengulang probe jaringan atau sesi LIVE; gunakan hasil probe final dan log yang sudah ada sebagai bukti.

### STATUS KODE DAN VALIDASI
- `main` tetap di SHA `d4e99712bccef5257b2b8dcea0a40aab52abd565`; kode katalog di sana belum memakai profil request final dan belum dihubungkan ke `LiveSessionManager`.
- Validasi source `main`: Actions run #27, ID `53037163007`, success; 62 tes root + 8 tes vendor = 70.
- Probe jaringan final: Actions run #4, ID `53038597658`, success pada branch diagnostik, commit `8605bf396124d90351238e4ebce69ffa26c12053`. Tiga run probe sebelumnya gagal/terhambat karena profil request belum tepat atau batas pembacaan 2 MiB; jangan mengulang pendekatan tersebut.
- Referensi source: [TikTokLive fetch_gift_list](https://github.com/isaackogan/TikTokLive/blob/4158e6a0a55ee1dabb9a8495ae86ec9e4116c42e/TikTokLive/client/web/routes/fetch_gift_list.py), [panduan katalog gift](https://github.com/isaackogan/TikTokLive/blob/4158e6a0a55ee1dabb9a8495ae86ec9e4116c42e/docs/src/content/docs/guides/gifts.md), dan [hasil probe final](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53038597658).


## BE. Verifikasi semantik harga Coins dari katalog Indonesia — 1 Januari 2027

### DITEMUKAN — field katalog TikTok web player memuat harga viewer Coins untuk region Indonesia

- Dokumentasi teknis implementasi web-player ReelShift menjelaskan bahwa angka `diamond_count` pada endpoint gift list adalah biaya Coins viewer yang ditampilkan pada gift panel. Ini menjelaskan field protokol yang bernama diamond tanpa menyamakan harga viewer dengan Diamonds payout creator.
- Katalog harga TikTok Gifts Indonesia BeetGames (diperbarui 29 Desember 2026) menyediakan daftar harga viewer regional. Tiga gift yang sudah muncul di log LIVE lama memiliki harga yang sama: Caterpillar Chaos 149, Blow a kiss 1, Nusantara Coin 1.
- Ketiga nilai itu cocok 3/3 dengan `diamond_count` pada katalog resmi TikTok dan nilai sumber per-unit event lama untuk `giftId` yang sama. Bukti silang ini mengonfirmasi semantik pemetaan katalog pada region `ID`. Data pihak ketiga hanya bukti pembanding; aplikasi tetap mengambil katalog langsung dari TikTok.

### BATASAN BUKTI — harga panel langsung tetap dibedakan

- Tidak ditemukan tangkapan panel Coins dari dua sesi LIVE lama di Library maupun artefak workflow. Karena itu `panelPriceVerified` tetap false. Flag `coinPriceSemanticsVerified` hanya menandai bukti semantik field katalog Indonesia, bukan klaim bahwa panel akun pengguna direkam atau dilihat langsung.
- Implementasi hanya mengaktifkan semantik ini untuk region `ID`. Region lain tetap memerlukan bukti regionalnya sendiri.
- Factory tetap mencocokkan `giftId`, harga positif, dan nilai sumber event per-unit yang sama persis dengan katalog. Unknown, nilai tidak positif, duplikat, atau mismatch tetap menunggu harga.
- `commonMsgIdVerified=false` tidak berubah. Verifikasi harga tidak membuktikan deduplikasi pesan dan tidak mengaktifkan PrintJob runtime maupun auto-print.

### SUMBER PEMBANDING
- ReelShift, penjelasan field `diamond_count`: https://reelshift.app/blog/tiktok-gift-values
- BeetGames, katalog harga TikTok Gifts Indonesia (29 Desember 2026): https://beetgames.com/tiktok-gifts/id/
- TikTok Virtual Items Policy: https://t.tiktok.com/legal/page/row/virtual-items/en

## BF. Integrasi dan validasi sumber harga Coins Indonesia — 1 Januari 2027

### IMPLEMENTASI PADA MAIN
- Commit implementasi: `1aecfb5c21a58b03c155cd3b2edc62a850dc1def`. Commit sinkronisasi formatter untuk empat file M1: `3de4a08b3acac0869ac1de56f3d979c8d18184ab`.
- `TikTokGiftCoinPriceCatalog` dipakai oleh factory default melalui `LiveSessionManager.open()`. Request memakai endpoint global TikTok tanpa `room_id`, profil browser yang telah berhasil pada probe, batas streaming keras 8 MiB, timeout, parser fail-safe, dan cache 24 jam.
- `coinPriceSemanticsVerified` hanya diaktifkan untuk region `ID`; `panelPriceVerified` tetap false karena tidak ada tangkapan langsung panel akun pengguna. Factory tetap membutuhkan `giftId` yang sama, harga katalog positif, serta nilai event per-unit positif yang cocok persis. Region selain Indonesia tetap fail-closed.

### VALIDASI OTOMATIS
- GitHub Actions [run #29](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53043311271), ID `53043311271`, menguji commit implementasi `1aecfb5c21a58b03c155cd3b2edc62a850dc1def`: success, 71 tes root + 8 tes vendor = 79; format, analyzer root, dan analyzer vendor lulus.
- Empat file format M1 disinkronkan oleh step terakhir workflow ke commit `3de4a08`; lima file lain yang tidak terkait M1 tidak ikut berubah. Tidak ada workflow formatter-only atau Actions kedua setelah sinkronisasi.
- Tiga sampel katalog Indonesia yang telah dipilih cocok 3/3. Ini mendukung pemetaan semantik region Indonesia, bukan klaim bahwa setiap satu dari 889 ID diperiksa terhadap daftar regional independen atau bahwa panel akun pengguna direkam langsung.

### BATAS PRODUKSI DAN LANGKAH BERIKUTNYA
- `commonMsgIdVerified=false` tidak berubah. Katalog dan factory dapat menyelesaikan harga/tier, tetapi event LIVE tetap ditahan pada manager sampai identitas pesan terverifikasi. Tidak ada PrintJob produksi atau auto-print yang diaktifkan.
- Tidak ada observasi LIVE baru atau probe jaringan baru pada batch ini.
- Fokus kerja setelah sumber harga Coins selesai adalah mengaudit gerbang identitas LIVE: ketersediaan dan semantik `commonMsgId`, retransmisi/ID update combo, penggunaan ulang `groupId` setelah final, dan reconnect nyata. Pertahankan fail-closed; jangan mengaktifkan deduplikasi produksi hanya karena ID unik dalam sampel satu sesi.

 
## BG. Audit gerbang identitas LIVE dan koreksi tipe field decoder — 1 Januari 2027

### TEMUAN SOURCE
- Audit mencakup decoder PirateTok 0.2.1, ProtoMap, router/WSS, TikTokLiveConnector, adapter, model normalisasi, tool/live_observer.dart, processor, store, dan tes root/vendor pada main.
- commonMsgId berasal dari CommonMessageData.msgId field 2 (int64) dan diteruskan tanpa fallback. responseMessageMsgId berasal dari BaseProtoMessage envelope; pushFrameLogId berasal dari WebcastPushFrame.
- Bug ditemukan: CommonMessageData.logId field 12, WebcastGiftMessage.logId field 16, dan WebcastGiftMessage.orderId field 28 bertipe string, tetapi decoder lokal menggunakan getVarint. Getter mengeluarkan nol pada wire type length-delimited, sehingga ketiganya hilang sebelum callback. Tes vendor lama ikut membentuk field sebagai varint sehingga tidak mendeteksi bug.
- Commit main 7bdea2cf8783cfea76fba8875c4d3427f06571ef mengganti ketiga pembacaan menjadi getString dan memperbaiki fixture/assertion tes vendor. commonMsgId tidak berubah; enam ID tetap terpisah.
- Statistik lama 0/109 dan 0/89 untuk commonLogId/giftLogId/orderId adalah output decoder rusak, bukan bukti server tidak mengirimnya. Statistik lama ini tidak valid; ukur ulang. commonMsgId/responseMessageMsgId/pushFrameLogId tidak terdampak.

### BUKTI PROTOKOL DAN BATAS
- Schema independen mengonfirmasi CommonMessageData.msgId field 2 int64, CommonMessageData.logId field 12 string, WebcastGiftMessage.logId field 16 string, dan WebcastGiftMessage.orderId field 28 string. Referensi: https://github.com/maimemo/TikTokLiveJava/blob/master/API/src/main/proto/webcast.proto, https://ttlj.docs.isaackogan.com/schema/data/commonmessagedata/, https://ttlj.docs.isaackogan.com/schema/webcast/webcastgiftmessage/.
- Sumber independen menyebut msgId sebagai unique message ID, tetapi tidak menjamin server mempertahankan nilainya saat pesan yang sama dikirim ulang. Schema membuktikan bentuk field, bukan kontrak exactly-once/replay stability.
- Dua sesi lama menunjukkan commonMsgId hadir dan unik pada 109/109 serta 89/89 gift. Retransmisi tidak teramati. LIVE #2 menangkap 8 final combo; reuse groupId setelah final dan reconnect jaringan nyata belum teramati.

### OBSERVER DAN RETENSI SQLITE
- Observer memakai HMAC-SHA256 secret acak, tidak menulis ID mentah/teks komentar/identitas penonton, membatasi detail 500 baris dan map ID/shape/combo 10.000 entri. Set tag identifier tidak memiliki counter overflow khusus. Shape dibandingkan sebagai tuple ternormalisasi dengan shape pertama, bukan raw protobuf bytes.
- processed_messages memakai primary key message_key untuk room+commonMsgId, tanpa TTL/batas row per room. processed_at_ms belum dipakai untuk cleanup. Row dibersihkan hanya oleh liveEnded eksplisit; force-stop/sinyal akhir hilang dapat meninggalkan row. commonMsgIdVerified=false saat ini menghentikan event sebelum transaksi, jadi event LIVE belum menumbuhkan tabel.
- Jangan menambah TTL/purge berdasarkan umur tanpa replay window dan siklus room yang terbukti. TTL terlalu cepat dapat menyebabkan retransmisi menjadi job duplikat. Jangan VACUUM rutin; ukur pertumbuhan SQLite sebelum compaction.
- Tes yang sudah ada dan tidak perlu dibuat ulang: adapter enam ID/no fallback, vendor metadata/final combo, processor delta 1→1→0/replay final/orderId sama dengan ID pesan berbeda/isolasi room, store restart/replay/rollback/retensi reconnect/cleanup explicit end, manager single coordinator/gate false, connector liveEnded vs reconnect, dan observer HMAC/privacy/shape/combo candidate.

### BUKTI YANG MASIH DIBUTUHKAN
1. ID tiap update combo: satu streak scope room+sender+gift+groupId yang sama, repeatCount meningkat dan final, commonMsgId berbeda di setiap update.
2. Replay stability: pesan logis yang diketahui benar-benar dikirim ulang oleh server/transport atau replay packet dengan asal pengulangan terbukti; bandingkan ID sumber. Shape sama saja tidak cukup.
3. Reuse groupId: final lalu streak baru pada scope room+sender+gift+groupId sama, commonMsgId baru, dan pola awal baru.
4. Reconnect: gangguan jaringan nyata saat combo aktif, lalu periksa event/count setelah tersambung kembali.
- Satu observasi tidak dijamin menangkap retransmisi/reuse/reconnect. Jika tidak muncul, status tetap belum teramati.

### VALIDASI DAN STATUS
- Actions #30 ID 53045267975 pada SHA 7bdea2cf8783cfea76fba8875c4d3427f06571ef: success, 71 tes root + 8 tes vendor = 79; format/analyzer root/vendor serta tes kedua package lulus.
- commonMsgIdVerified=false dipertahankan. Tidak ada PrintJob produksi, auto-print, APK, UI/audio/aset, atau M2.
- Observasi LIVE baru belum dijalankan. Workflow manual tersedia: https://github.com/yogaadiari-sys/Printer-Live/actions/workflows/tiktok-live-observer.yml. Gunakan akun publik yang sedang LIVE dan relevan, bukan mengulang akun lama tanpa alasan.



## BH. Hasil LIVE Observer #4 dan penundaan uji identitas lanjutan sampai APK — 1 Januari 2027

### HASIL OBSERVASI SETELAH PERBAIKAN DECODER
- Actions [TikTok LIVE observer run #4](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53048668480), ID `53048668480`, success pada branch `main`, SHA `7bdea2cf8783cfea76fba8875c4d3427f06571ef`.
- Input username: `abukultsum116gmail.com`; handshake LIVE berhasil; durasi observasi 300 detik; gift diterima 123; disconnect 0; reconnect 0; error 0.
- `commonMsgId`: tersedia 123/123, fingerprint unik 123, pengulangan 0.
- `commonLogId`: tersedia 123/123, unik 90, pengulangan 33. `giftLogId`: tersedia 123/123, unik 90, pengulangan 33. `orderId`: tersedia 0/123.
- `responseMessageMsgId`: tersedia 123/123, unik 123. `pushFrameLogId`: tersedia 123/123, unik 92, pengulangan 31. `groupId`: tersedia 117/123, unik 38, pengulangan 79.
- Combo: 112 event, 33 pertama terlihat, 79 pembaruan, 33 final, payload invalid 0, count turun 0, kandidat reuse `groupId` 0, ID final sama muncul lagi 0.
- Penanda LIVE berakhir belum teramati sebelum durasi selesai. Retransmisi, reconnect nyata, dan pemakaian ulang `groupId` setelah final tidak teramati; hasil ini tidak membuktikan kondisi tersebut mustahil.

### KEPUTUSAN PENGGUNA — DITERIMA
- Pengguna memilih untuk **melewati observasi LIVE mandiri tambahan** demi mengejar retransmisi/reconnect/reuse. Verifikasi praktis tersebut ditunda sampai APK tersedia dan dapat diuji pada tahap integrasi/perangkat.
- Penundaan ini hanya mengubah urutan pekerjaan, bukan ambang keselamatan produksi. `commonMsgIdVerified=false` tetap dipertahankan sampai semantik identitas, replay, dan perilaku yang relevan benar-benar dibuktikan.
- Tidak boleh membuat PrintJob produksi, menulis event gift produksi ke SQLite, atau mengaktifkan auto-print hanya berdasarkan keberhasilan koneksi atau keunikan 123/123 dalam sesi #4.
- Jangan memakai `groupId`, `orderId`, timestamp, sender, username, atau harga sebagai fallback ID pesan. Jangan menyimpulkan tidak ada retransmisi/reuse karena tidak muncul pada satu sesi.

### ARAH PEKERJAAN BERIKUTNYA
- Kembalikan fokus ke sisa M1: pembentukan Free/Like dan integrasi unit delta ke lembar Free/Small 4/5/6; kapasitas maksimum antrean dan perilaku saat penuh; pemeriksaan aset video/audio dan keputusan pemetaan/pergantian video, perilaku job menunggu, suara video, sumber efek printer, kontrol volume/senyap; audit override gift yang mungkin diwarisi; serta fondasi Flutter/Android minimal dan verifikasi build dasar.
- Jangan mengulang pemeriksaan decoder, sesi LIVE #1/#2/#4, atau integrasi/probe katalog Coins tanpa temuan baru.
- Jangan mulai M2 sebelum kriteria M1 pada SPEC bagian 14 terpenuhi. APK untuk penilaian visual pengguna merupakan deliverable M2.




## BI. Hasil batch Free/Like dan segmentasi lembar — 1 Januari 2027

### KEPUTUSAN PENGGUNA YANG SUDAH DIKONFIRMASI
- Join, Follow, Share, dan Comment masing-masing memberi maksimal satu klaim cetak per penonton per kategori dalam satu LIVE. Penonton yang sama boleh memiliki klaim dari kategori lain.
- Like dihitung sebagai total Like sesi. Setiap 100 Like total menghasilkan satu milestone; contoh 100, 200, 300, dan seterusnya. Nilai total, bukan count per push, menjadi dasar.
- Untuk lembar Free/Small: kartu yang ada langsung ditempatkan dan tidak perlu menunggu penuh. Lembar 4-slot yang sudah berisi 3 kartu tetap terbuka agar permintaan berikutnya menempati slot keempat. Lembar penuh digulung.
- Jika Large/Very Large/Super datang saat lembar Free/Small masih parsial, lembar parsial diakhiri dan gift besar dicetak sendiri. LIVE berakhir menutup lembar parsial yang masih terbuka.
- Geometri layout Free/Small T1–T6 revisi v3 yang sudah disetujui tidak boleh direvisi sebagai bagian dari pekerjaan ini.

### IMPLEMENTASI DI MAIN
- Batch utama masuk melalui commit 03832fcc42c8402da809ec0c2a29c1653673af31, diikuti perbaikan analyzer, milestone Like, dan tes stream. Commit kode/tes terakhir yang diuji adalah c2a7e38cdc5ad3aa17c5e54f62239a03502c47e0.
- Workflow Actions run #35 memformat, menganalisis, dan menguji keseluruhan root serta vendor: 86 tes root + 8 tes PirateTok = 94 tes, seluruh langkah sukses. Link: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53056876702.
- Workflow menyinkronkan formatter ke commit af13b0462e5562a84228e46080f43799e838bbc9, HEAD main saat catatan ini ditulis. Empat file diformat oleh step akhir; commit formatter memakai [skip ci] dan tidak memicu run duplikat.
- SQLite schema naik ke versi 3 dan menambahkan free_event_settings, free_event_claims, dan like_session_progress.
- LiveSessionManager kini berlangganan activityEvents, memprosesnya secara berurutan, dan menerbitkan FreeActivityCommitResult.
- Join/Follow/Share/Comment menggunakan klaim unik room + kategori + viewerSessionHash. Like menyimpan total tertinggi dan menghasilkan semua milestone kelipatan 100 yang terlewati satu kali.
- Adapter menghitung viewerSessionHash sebagai SHA-256 atas roomId dan viewer ID; ID mentah tidak diteruskan keluar adapter. Hash deterministik ini adalah pseudonim, bukan anonimisasi kriptografis.
- FreePrintRequest dibentuk memakai ID stabil dan template 01_free_classic. Request belum dikonversi menjadi PrintJob, belum disimpan pada tabel print_jobs, dan belum masuk queue/consumer.
- FreeSmallSheetSegmenter menguji T1/T2 kapasitas 4, T3/T4 kapasitas 5, T5/T6 kapasitas 6; sheet parsial tetap terbuka; slot terakhir mengakhiri sheet; Large+ mengakhiri sheet parsial dan berdiri sendiri; endLive menutup sheet terbuka.

### PERILAKU KODE YANG BELUM DIKONFIRMASI SEBAGAI KEPUTUSAN PRODUK
- Setting Free yang dibuat saat ini adalah satu master toggle global, default OFF. UI Pengaturan belum ada. Belum dikonfirmasi apakah pengguna menginginkan satu master toggle atau toggle terpisah per kategori.
- Ketika master toggle OFF, kode tetap mencatat klaim penonton dan memperbarui total Like, tetapi tidak membuat permintaan cetak. Mengaktifkan kembali switch tidak mencetak ulang event/milestone yang terlewat. Jangan menganggap perilaku ini disetujui sampai pengguna mengonfirmasi.
- Hash SHA-256 per room mengurangi paparan ID mentah, tetapi bukan anonimisasi yang tahan terhadap tebakan ID. Jangan menulis/meneruskan ID mentah dan tinjau lagi kebutuhan perlindungan hash sebelum penggunaan produksi yang luas.
- Pemilihan antara T1/T2, T3/T4, atau T5/T6 masih diinjeksikan dari callback. Kebijakan pemilihan template perlu dipastikan dari data layout/aturan pengguna; jangan memilih acak atau berdasarkan urutan tanpa bukti.

### BATAS IMPLEMENTASI
- PrintJob saat ini tetap gift-only. Permintaan Free belum persisten. Jika aplikasi terhenti setelah klaim/progress disimpan tetapi sebelum hasil stream diproses, permintaan dapat hilang. Integrasi berikutnya perlu menyimpan klaim/progress dan Free PrintJob secara atomik.
- Segmenter belum terhubung ke PrintJob, penyimpanan, queue, consumer, renderer, atau penggulung kertas fisik.
- Queue scheduler/consumer produksi belum dibuat; tabel print_jobs dan sequence FIFO bukan bukti antrean prioritas sudah aktif.
- Kapasitas maksimum antrean dan kebijakan saat penuh belum ditentukan.
- commonMsgIdVerified=false tetap berlaku untuk jalur gift; tidak ada PrintJob gift produksi atau auto-print.
- Belum ada Flutter/Android scaffold, UI Pengaturan, APK, renderer, atau pengukuran perangkat.

### AUDIT GIFT TIER OVERRIDES
- APK lama memuat simbol bernama GiftTierThresholds, GiftTierOverrides, dan GiftTierResolution.
- Nilai konfigurasi, exception list, dan mapping override tidak dapat dipulihkan dari artefak APK yang tersedia. Tidak ada override yang boleh dibuat dari dugaan.
- Threshold bawaan tetap Small 1–49, Large 50–299, Very Large 300–499, Super 500+.

### LANGKAH BERIKUTNYA
- Lanjutkan M1 dengan satu model job persisten yang dapat mewakili gift dan Free, memakai tabel/queue yang sama, serta menyatukan segmentasi Free/Small dengan alur job tanpa membuat worker atau queue kedua.
- Sebelum mengunci implementasi, selesaikan pertanyaan granularitas setting Free, perilaku saat switch OFF, kapasitas dan penanganan queue penuh, serta pemilihan layout dalam pasangan T1/T2, T3/T4, T5/T6.
- Simpan klaim/progress dan job Free secara atomik agar event yang sudah diklaim tidak hilang saat proses aplikasi berhenti.
- Jangan mulai scheduler/consumer produksi sebelum batas M3 dan jangan mulai M2 sebelum sisa M1, kontrak job, aset/media, dan fondasi Flutter/Android cukup jelas.
- Jangan ulangi observer LIVE #1/#2/#4, audit decoder, atau probe katalog Coins tanpa kebutuhan/bukti baru. commonMsgIdVerified=false tidak berubah.


## BL. Integrasi PrintJob Free, kapasitas antrean, fondasi Flutter/Android, dan handoff media — 1 Januari 2027

### IMPLEMENTASI YANG TERSIMPAN DI MAIN
- PR #2 telah di-squash-merge. Commit integrasi: bbc654a9554a3b81b471c097cf1078c225d26b9.
- Commit sinkronisasi setelah validasi: 9a0324e7d5fd4f84fbb92a06e52444bad531fd3f. Commit ini menambahkan scaffold Android yang dihasilkan Flutter, app/.metadata, app/pubspec.lock, dan sinkronisasi formatting M1.
- README main kemudian diselaraskan dengan status M1 pada commit b1c22f7bf69519aee25e46bbf02f2e6a70c47692. Perubahan README tidak masuk path filter workflow aplikasi.
- Kontrak PrintJob mendukung PrintJobKind.gift dan PrintJobKind.freeActivity; keduanya memakai satu tabel print_jobs. SQLite schema version 4.
- Klaim viewer/progress Like dan Free PrintJob disimpan dalam satu transaksi SQLite. Lima switch Free independen (Join, Follow, Share, Comment, Like) tersedia pada UI Pengaturan dan default OFF.
- Perilaku OFF: klaim Join/Follow/Share/Comment tetap tersimpan dan progress Like tetap diperbarui, tetapi tidak membuat job. Event/milestone ketika OFF tidak dicetak retroaktif ketika switch dinyalakan.
- Kapasitas queue tersimpan: max total 1.000 job menunggu, max Free 800, cadangan Gift 200. Validasi mengharuskan max Free + cadangan Gift <= max total. Nilai dapat diubah lewat UI Pengaturan.
- Saat kapasitas tidak cukup, Free request/job ditolak dan tidak dibuat; claim/progress tetap dikonsumsi. Gift combo yang melewati kapasitas ditolak lengkap, bukan sebagian. Tidak ada retry otomatis.
- PrintJobSheetSegmenter sekarang menerima daftar PrintJob bersama yang sudah diurutkan caller. Free/Small memakai T1–T6; Large+ standalone. Saat membuka sheet, jumlah job Free/Small berurutan menentukan kapasitas: 1–4 -> 4; 5 -> 5; 6+ -> 6. Pilihan layout pada pasangan kapasitas adalah acak 50:50 sekali per sheet, lalu dikunci. Ini masih assignment logis, bukan consumer/dispatch produksi.
- Scheduler/dispatcher/consumer, prioritas runtime, penggerak fisik, dan auto-print tetap belum dibuat. commonMsgIdVerified=false tidak berubah.

### PERBAIKAN FLUTTER YANG MENUTUP RUN #40
- Actions #40 berhenti pada tes widget pertama dengan timeout 10 menit. Penyebabnya adalah widget test mencoba menunggu operasi SQLite melalui fake-async tester; pendekatan tester.runAsync sebelumnya juga tidak mengatasi akar ketergantungan tersebut.
- PR #2 memperkenalkan AppSettingsRepository dan SqliteAppSettingsRepository. QueueSettingsScreen menerima interface repository, tidak lagi terikat langsung pada store SQLite.
- Tiga widget tests memakai repository in-memory yang cepat. Tes adapter SQLite dipisah ke sqlite_settings_repository_test.dart, sebagai tes async biasa yang memakai sqflite_common_ffi dan menguji persistensi setelah database ditutup/dibuka ulang.
- Aplikasi Android tetap memakai SqliteAppSettingsRepository yang membungkus SqliteGiftEventStore asli; penyimpanan produksi tidak diganti menjadi memory.
- Ini memperbaiki penyebab timeout; jangan mengembalikan plugin SQLite ke dalam fake-async widget tests.

### VALIDASI OTOMATIS — RUN #41
- GitHub Actions run #41 (ID 53125584286): SUCCESS.
- Diuji pada commit bbc654a9554a3b81b471c097cf1078c225d26b9; setelah semua langkah berhasil, workflow menyinkronkan hasil formatting/scaffold ke 9a0324e7...
- Hasil: 96 tes root lulus; 8 tes PirateTok lulus; 4 tes Flutter lulus; format/verifikasi format dan analyzer root/vendor/Flutter lulus; flutter build apk --debug sukses.
- Log build mengonfirmasi Built build/app/outputs/flutter-apk/app-debug.apk.
- Run #41 tidak mengunggah artifact APK. Tidak ada tautan unduhan APK yang tersedia dari workflow. Build hanya bukti kompilasi; belum ada instalasi atau tes pada HP Android.
- Run #40 tetap tercatat cancelled, bukan success. Jangan menghapus sejarah kegagalannya; run #41 adalah validasi sukses setelah perbaikan.

### KEPUTUSAN PENGGUNA — MEDIA
- Pada 1 Januari 2027, pengguna menyetujui bahwa pemetaan utama video pendamping menggunakan tier gift: Small, Large, Very Large, dan Super.
- Persetujuan ini hanya memilih dasar pemetaan. File untuk tiap tier, file default, kapan video berganti (event masuk vs job mulai), perlakuan saat beberapa gift menunggu, audio asli video ON/OFF, file efek suara printer, suara yang boleh bersamaan, dan kontrol mute/volume belum disetujui.
- Pengguna meminta agar video/audio tidak dikerjakan saat menyelesaikan Flutter, lalu menetapkan media sebagai tugas pada chat berikutnya. Jadi status M1 tetap IN PROGRESS dan fokus chat berikutnya adalah audit aset/keputusan media, bukan M2.
- Rekaman Screenrecorder-2026-12-10-05-44-04-957.mp4 yang tersedia dari Library adalah screen recording TikTok LIVE vertikal sekitar 266 detik, 720×1600, dengan overlay/chat. Audio AAC mono merupakan track rekaman itu sendiri; belum ada bukti audio tersebut merupakan efek printer yang bersih. Tidak ada efek suara printer terpisah yang telah dikonfirmasi sebagai aset runtime. Periksa kembali daftar dan isi Library pada sesi media; jangan mengarang aset.
- Jangan membuat video/audio generik atau memilih efek suara pengganti tanpa persetujuan pengguna.

### BATAS STATUS DAN HANDOFF
- M1 masih IN PROGRESS karena pemeriksaan media/keputusan media belum diselesaikan. M2 belum dimulai.
- Fondasi Flutter/Android sudah selesai diverifikasi pada CI, tetapi UI yang ada masih fondasi Pengaturan; belum ada layar printer/LIVE, renderer, pemutar video, atau audio engine.
- SQLite FFI diuji pada runner Linux; plugin SQLite belum diuji pada HP. Belum ada pengukuran RAM/CPU/performa perangkat.
- commonMsgIdVerified=false tetap wajib. Pengujian replay/reconnect/reuse identitas ditunda ke tahap APK/perangkat; jangan membuka gate.
- Langkah berikutnya: inventarisasi aset video/audio aktual, evaluasi format/durasi/resolusi/audio track/hak penggunaan, lalu kunci file per tier, pergantian video, audio video, sumber suara printer, simultanitas, dan mute/volume. Perbarui CURRENT_STATE/SPEC/DECISION_LOG setelah hasil dan keputusan benar-benar tersedia.


## BM. Klarifikasi ketersediaan aset media dan tujuan konsultasi — 1 Januari 2027

### FAKTA YANG DIKONFIRMASI PENGGUNA
- Saat ini belum ada video pendamping untuk aplikasi.
- Saat ini belum ada file audio/efek suara printer untuk aplikasi.
- Pengguna sedang ingin berkonsultasi untuk menentukan kebutuhan dan solusi video pendamping serta audio printer. Ini belum merupakan instruksi untuk membuat/mencari/mengunduh aset atau mengimplementasikan media.
- Pemetaan video utama berdasarkan tier gift (Small, Large, Very Large, Super) sudah disetujui dan tidak perlu dibuka ulang.
- Rekaman screen recording TikTok LIVE yang pernah diperiksa hanya referensi visual mekanisme. Track audio AAC yang tertanam adalah audio insidental rekaman, bukan aset efek suara printer.

### ARAHAN UNTUK CHAT BERIKUTNYA
- Mulai dengan konsultasi: bahas konsep video default/per-tier, cara mendapatkan atau membuat sumber video, strategi efek suara natural, audio video pendamping, sinkronisasi, overlap, dan kontrol volume/mute.
- Sajikan opsi dengan pro-kontra, biaya/usaha, hak penggunaan, ukuran file, dan dampak performa; pisahkan fakta dari rekomendasi.
- Jangan memperlakukan screen recording sebagai stok video pendamping atau audio printer.
- Jangan melakukan pencarian, pembuatan, pengunduhan, pemetaan file, atau implementasi player/audio engine sebelum pengguna menyetujui arahnya.
- Ajukan satu pertanyaan penting pada satu waktu; keputusan selain pemetaan tier tetap milik pengguna.


## BN. Revisi alur milestone video/audio agar tidak saling memblokir — 1 Januari 2027

### KEPUTUSAN PENGGUNA
- Pengguna menegaskan video pendamping bukan konten tetap yang dibundel/dipilih developer; pengguna akan memasukkan dan mengelolanya sendiri melalui Pengaturan.
- Pengguna menyetujui pendekatan performa: satu pemutar video, decoding hardware Android bila tersedia, sumber video lokal, dan menjaga kejernihan/kelancaran tanpa mengejar RAM kecil dengan mengorbankan kualitas.
- Pengguna menyetujui suara mekanisme dikerjakan bersamaan dengan gerakan pada M2, karena fase/durasi/kecepatan gerakan belum tersedia sebelum animasi runtime dibuat.
- Suara harus natural dan berkualitas, bukan seperti mainan, serta mengikuti gerakan. SoundPool adalah kandidat untuk efek pendek; tidak dipaksakan untuk efek panjang/kontinu.
- Audio bawaan video pendamping dibisukan sebagai pengaturan default untuk mencegah tabrakan dengan efek printer.

### PEMBAGIAN TANGGUNG JAWAB YANG DIKUNCI
- M1: kebutuhan dan kontrak media; tidak memerlukan file video/audio final.
- M2: satu pemutar 16:9 dan kontrak katalog slot default + Small/Large/Very Large/Super; dites dengan fixture sementara yang bukan konten rilis. Membuat gerakan dan timeline; setelah fase terukur, memilih/menyiapkan efek suara natural yang hak penggunaannya jelas, lalu mengintegrasikan satu audio manager. Satu PrintJob contoh menguji mesin tanpa queue atau LIVE.
- M3: membangun satu queue/consumer di atas engine M2 dan wajib menyediakan lifecycle job yang stabil: queued, started/active, completed, failed; memuat kind dan tier bila Gift. Status cancelled hanya bila kebijakan pembatalan disetujui. M3 tidak mengelola pemutar/audio.
- M4: membuat UI impor/pengelolaan video, menyalin file kompatibel ke penyimpanan lokal, menyimpan pemetaan default/tier, dan menghubungkan lifecycle M3 ke player M2. Tidak membuat player/decoder kedua.
- M5: menguji video milik pengguna, suara, gerakan dan performa bersama di HP sasaran; menguji gate identitas sesuai persetujuan/bukti.
- M6: kemas APK final setelah hasil M5 diterima.

### ATURAN PLAYBACK YANG DISETUJUI
- Video default berulang ketika idle atau Free job aktif.
- Video tier berubah ketika Gift PrintJob benar-benar mulai diproses; event yang baru diterima dan job yang masih menunggu tidak boleh mengganti video.
- Bila gift berikutnya langsung aktif, pemutar beralih langsung ke tier job berikutnya tanpa flash default; default kembali ketika tidak ada Gift PrintJob aktif.
- Hanya satu player/decoder aktif; tidak memuat semua koleksi ke RAM. File pengguna diputar lokal; tidak ada transcode otomatis tanpa persetujuan.

### ALASAN PERUBAHAN ROADMAP
- M2 tidak boleh menunggu M3 untuk menguji mesin cetak: gunakan satu PrintJob contoh dan perintah uji.
- M2 tidak boleh menunggu M4 untuk menguji video: gunakan test catalog dan klip sementara yang dikeluarkan dari APK rilis.
- M3 wajib menyediakan lifecycle status agar M4 tidak menebak job aktif dari event/queue.
- M4 membuat persistent catalog/import UI pada kontrak M2, bukan membuat ulang player.
- Tidak ada file video pendamping atau efek suara printer yang saat ini tersedia. Ketiadaan file final tidak menghalangi M2 membangun runtime dan mengujinya dengan fixture; kualitas suara final baru diterima setelah sumber yang sah dan natural dipilih serta diuji.

### STATUS PENGAMAN
- commonMsgIdVerified=false tetap berlaku.
- Tidak ada PrintJob Gift LIVE produksi, auto-print, queue/consumer kedua, player kedua, atau audio manager kedua.
- Perubahan ini hanya dokumentasi pada branch project-notes; tidak ada source aplikasi yang berubah dan tidak perlu GitHub Actions.


## BO. Rekomendasi teknis awal untuk video impor — 1 Januari 2027 (menunggu konfirmasi)

### DASAR RESMI
- Android Developers mencantumkan H.264 AVC Baseline dengan decoder tersedia dan container MPEG-4/MP4; AAC-LC decoder tersedia. Panduan encoding Android memberi rekomendasi HD 720p: 1280×720, 30 fps, 2 Mbps, AAC-LC. Ini rekomendasi platform, bukan jaminan bahwa setiap perangkat/file/codec-level akan lancar.
- Flutter video_player mendukung file lokal; dokumentasi Flutter menyebut Android memakai ExoPlayer. Ini kandidat implementasi M2, bukan bukti performa perangkat PFP Printer.
- Android SoundPool mendecode sampel ke PCM 16-bit dan membatasi hasil decode tiap sampel sekitar 1 MB (sekitar 5,6 detik pada 44,1 kHz stereo); ini menguatkan batas pemakaian untuk efek pendek saja.

Referensi:
- https://developer.android.com/media/platform/supported-formats
- https://docs.flutter.dev/cookbook/plugins/play-video
- https://developer.android.com/reference/android/media/SoundPool

### REKOMENDASI YANG DIAJUKAN, BELUM MENJADI KEPUTUSAN FINAL
- Profil utama: MP4 + H.264 AVC Baseline, rasio 16:9, 1280×720, 30 fps, target bitrate sekitar 2 Mbps; AAC-LC boleh ada atau tidak karena audio video dibisukan.
- 1080p atau codec/profil lain hanya diterima setelah uji pemutaran halus di HP sasaran bersama animasi dan suara.
- M4 memeriksa codec/metadata file, tidak hanya ekstensi. File tak kompatibel ditolak dengan pesan mudah dipahami; tidak dikonversi otomatis.
- File non-16:9 direkomendasikan memakai contain/letterbox untuk menjaga seluruh gambar; jangan meregangkan atau crop otomatis.
- Pengguna belum mengonfirmasi profil ini atau perilaku contain/letterbox. Jangan mengunci sebagai keputusan produk sampai dikonfirmasi.

### TINDAK LANJUT
- Konfirmasi rekomendasi format dan perilaku rasio non-16:9.
- M2 membuktikan decoder dan kualitas pada perangkat; M4 menerapkan validasi impor. Tidak perlu mencari atau membuat video saat ini.


## BP. Persetujuan standar impor video dan penutupan M1 — 1 Januari 2027

### KEPUTUSAN PENGGUNA — DISETUJUI
- MP4 container dengan video H.264/AVC Baseline, rasio 16:9, 1280×720, 30 fps, target bitrate sekitar 2 Mbps.
- Audio AAC-LC opsional; audio bawaan video dibisukan secara default.
- Video non-16:9 ditampilkan dengan contain/letterbox agar seluruh gambar tetap terlihat; tidak diregangkan atau dipotong otomatis.
- File yang codec-nya tidak didukung ditolak dengan pesan yang jelas; tidak ada transcode/konversi otomatis.
- 1080p dan profil/codec lain hanya diterima setelah uji kompatibilitas serta performa pada HP sasaran.
- Profil ini adalah target yang disetujui, bukan jaminan semua file MP4 atau variasi codec-level akan kompatibel.

### DAMPAK MILESTONE
- Seluruh keputusan media M1 sekarang ditutup. Tidak ada video pendamping atau efek suara printer final yang tersedia; ketiadaan aset final tidak menghalangi M2 dan merupakan penundaan yang disetujui.
- M1 dinyatakan SELESAI pada 1 Januari 2027. M2 menjadi milestone aktif berikutnya dan belum dimulai sampai audit awal source/aset dilakukan.
- M2 wajib membangun gerakan/timeline, satu player dengan test fixture sementara, dan satu audio manager. Suara natural dipilih setelah gerakan nyata tersedia.
- M3 menyediakan satu queue/consumer dan job lifecycle status; M4 membuat importer/katalog lokal serta menghubungkan status aktif ke player M2. Pembagian ini tetap seperti keputusan BN.
- commonMsgIdVerified=false tetap wajib; pengujian replay/reconnect/reuse ditunda ke uji APK/perangkat. Tidak ada PrintJob Gift LIVE produksi dan tidak ada auto-print.
- Tidak ada source aplikasi yang berubah. Perubahan hanya dokumentasi pada project-notes; GitHub Actions tidak diperlukan.


## BQ. Audit awal M2 — source, aset, mekanisme dan arsitektur player — 1 Januari 2027

### STATUS AUDIT
- Audit awal selesai pada HEAD main `e1d17b13e83deee8a54da009a41387259de11713` dan project-notes `d2a5aab1ce22668a01fd283b3c35e53056b2607a`.
- Source app belum memiliki renderer Canvas, controller/timebase, ticker animasi, player video, audio manager, atau layar printer utama. Fondasi M1 tidak perlu dibangun ulang.
- Artwork master v1.2 berisi 12 template (9 profile + 3 dedication), 12 lossless WebP ornament, 12 layout JSON dan 12 SVG master. SHA-256: runtime archive 32/32 dan master archive 54/54 cocok.
- Kandidat runtime dalam ZIP juga menyertakan latar 720×800, komponen gerak PFP_Rebuilt_*_v0.x, dan tracking CSV lama. Itu sudah digantikan oleh latar 1536×1536 dan komponen PNG mekanisme v4 terpisah di Library. Gunakan hanya 12 WebP ornament + 12 JSON layout dari master artwork; jangan gunakan komponen printer lama dalam ZIP.
- Plate PNG Free/Small T1–T6 adalah panduan komposisi di atas latar kertas, bukan kartu artwork final. Gunakan master template untuk avatar, ornament, frame/ring, nama dan footer dinamis.
- Persetujuan seluruh T1–T6 V3 dan izin menggunakan koordinat JSON V3 telah diberikan eksplisit pengguna; jangan membuka ulang desain. Metadata status draft di JSON tidak diubah.

### GEOMETRI DAN MEKANISME
- Free/Small profile master: 1200×1200, frame source rect [70,70,1130,1130], avatar center [600,490], radius380, display-name baseline1040. Tempatkan setiap kartu memakai target quadrilateral V3 sesuai slot.
- Large+/Dedication memakai artboard1640×1390 kecuali 04_large_spotlight: override 1640×1500, footer390, Follow baseline1436, Gratitude minimum96.
- Font Noto dalam metadata arsip bukan font yang disetujui. Gunakan Roboto Serif Variable dan Roboto Variable dari sumber resmi dengan lisensi; bobot final menunggu pemeriksaan hasil di HP.
- Mekanisme aktif adalah MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json. Bore/ear anchors harus dipertahankan; crossbar endpoint dihitung dari bore centers setiap frame; lampu hanya aktif saat scan; kertas/curl/rel statis. Timing GIF mapping bukan timing APK. Seluruh lintasan dan parameter gerak runtime—kecepatan, akselerasi, durasi, travel, batas scan, jeda, serta return—dibangun dari nol dan dikalibrasi di aplikasi; hasil run eksperimen lama tidak menjadi acuan.

### TEMUAN TEKNIS PLAYER
- Flutter VideoPlayerController.dataSource saat ini bersifat final dan tidak menyediakan setter. Mengganti file melalui controller standar memerlukan controller/platform player baru.
- Karena kebutuhan produk adalah satu instance player yang tetap dipakai saat slot berubah, rekomendasi M2 adalah satu native AndroidX Media3 ExoPlayer dengan satu tampilan/platform view. Player.setMediaItem() mengganti media item pada instance player yang sama.
- Ini rekomendasi teknis hasil audit, bukan klaim performa atau hasil uji perangkat. Integrasi harus memverifikasi satu instance, satu decoder aktif, loop, mute, pergantian default/tier dan lifecycle.

Referensi:
- https://pub.dev/documentation/video_player/latest/video_player/VideoPlayerController-class.html
- https://developer.android.com/reference/androidx/media3/common/Player#setMediaItem(androidx.media3.common.MediaItem)
- https://developer.android.com/reference/androidx/media3/exoplayer/ExoPlayer

### BATAS DAN TINDAK LANJUT
- Tidak ada video pendamping maupun efek printer final. Klip M2 bersifat fixture debug-only dan tidak masuk APK rilis. Efek audio natural dipilih setelah timeline gerak tersedia.
- M2 menjalankan engine melalui satu PrintJob contoh sintetis tanpa queue/consumer; fixture rendering tambahan untuk pemeriksaan T1–T6 bukan transaksi produksi atau job LIVE.
- Sebelum workflow M2, rapikan workflow gabungan yang sama agar tes root/PirateTok hanya berjalan bila source terkait berubah. Perubahan app menjalankan analyzer/tes Flutter dan build debug APK dalam satu workflow. Jangan mengulang tes M1 yang source-nya tidak berubah.
- Implementasi M2 sebaiknya berada di app/ (renderer, Android bridge, assets dan tests) agar sinkronisasi workflow git add -- app menangkap source baru.
- Audit tidak mengubah source aplikasi, tidak membuat APK, dan tidak menjalankan GitHub Actions.


## BR. Verifikasi ulang checkpoint M2 dan koreksi klaim fixture — 1 Januari 2027

### FAKTA REPOSITORY SAAT HANDOFF
- HEAD `main` yang diverifikasi: `256440f724df4758ddd3da17d5566ea7cc86427a` (commit dokumentasi/README setelah audit awal; tidak mengubah source aplikasi).
- Branch `m2/engine-player-foundation-20270101` saat diverifikasi menunjuk ke SHA yang sama persis dengan `main`; belum ada commit atau perubahan implementasi M2 di branch tersebut.
- HEAD `project-notes` sebelum commit penyelarasan catatan ini: `63d5c50579dc622e8bbba121c88cd94d2b8dc119`.
- Pohon `app/` masih berupa fondasi Pengaturan. `app/pubspec.yaml` belum memiliki dependency video/audio; `MainActivity.kt` masih hanya mewarisi `FlutterActivity`; belum ada renderer, ticker, player, bridge Media3, audio manager, atau aset runtime printer dalam `app/`.
- Workflow `.github/workflows/dart-core-validation.yml` hanya trigger `push` branch `main`. Ia menjalankan tes root/vendor dan Flutter dalam satu job, dan langkah sinkronisasi mendorong `HEAD:main` secara hard-coded. Branch M2 tidak akan tervalidasi oleh workflow apa adanya; penyesuaian trigger dan target sinkronisasi harus diperiksa sebagai bagian batch sebelum run.
- Actions #41 (ID `53125584286`) tetap satu-satunya validasi otomatis M1 yang berhasil. Tidak ada Actions M2 atau APK M2 setelahnya.

### KOREKSI PENTING
- Tidak ada file MP4 fixture debug-only yang berhasil dibuat pada sesi sebelumnya. Pernyataan bahwa fixture sudah disiapkan adalah keliru; fixture belum ada, belum masuk tree, dan belum diuji.
- Draft kode yang pernah dibuat sebagai Git blob tetapi tidak pernah dimasukkan ke tree/commit/ref bukan implementasi repository. Jangan gunakan atau anggap draft tersebut sebagai source; implementasi M2 harus ditulis dan diaudit terhadap source/asset aktual.
- Tidak ada perubahan source aplikasi dalam sesi setelah audit. M2 tetap berstatus **AUDIT SELESAI, IMPLEMENTASI BELUM DIMULAI**.

### LANGKAH BERIKUTNYA
- Lanjutkan implementasi M2 dalam satu batch koheren pada branch kerja yang telah disiapkan setelah verifikasi ulang HEAD.
- Gunakan aset Library yang sudah tersedia; pertahankan geometri/layout yang telah disetujui; jangan mengulang audit M1 atau meminta persetujuan yang sudah diberikan.
- Sebelum satu workflow, audit seluruh batch dan selaraskan trigger/target push workflow agar tidak memicu run ganda atau mendorong hasil ke branch yang salah.
- Tidak ada perubahan pada `commonMsgIdVerified=false`, gate Gift LIVE, batas M3/M4, atau keputusan visual/media yang telah diterima.


---

## BS. Verifikasi aktual branch M2, Actions #44, dan prasyarat artwork renderer — 1 Januari 2027

### KONDISI GITHUB YANG DIVERIFIKASI
- Repository dan akun yang terhubung benar: `yogaadiari-sys/Printer-Live`, akun `yogaadiari-sys`, akses admin.
- Branch aplikasi: `main` pada `256440f724df4758ddd3da17d5566ea7cc86427a`; branch kerja M2: `m2/engine-player-foundation-20270101` pada `2103b0eda844b32bba4566479717205686d5ebd9`; branch dokumentasi: `project-notes`.
- Branch M2 benar-benar enam commit di depan `main` dan tidak tertinggal. Perbandingan tree menunjukkan source M2 tersimpan, bukan draft. Jangan membuat branch duplikat atau mengulang implementasi fondasi.
- Branch lain yang diperiksa: branch diagnostik Coins tetap terpisah; `fix/flutter-widget-tests-20270101` dan `work/m1-sheet-capacity-policy` sudah memiliki PR merge; `work/m1-unified-free-jobs` tertinggal dari main.
- Pull request #1 dan #2 telah ditutup dengan status merged. Belum ada PR M2; M2 memang belum digabung ke main.

### SOURCE DAN BATAS IMPLEMENTASI M2
- Source yang sudah ada di branch M2: `printer_stage.dart`, `print_timeline.dart`, `runtime_asset_archive.dart`, `synthetic_print_job.dart`, `printer_companion_video.dart`, `printer_video_surface.dart`, `printer_audio_manager.dart`, dan bridge Kotlin `PfpPrinterMediaBridge.kt`.
- Stage Canvas saat ini baru menggambar latar dan komponen mekanisme pada posisi standby. Timeline dan satu Ticker sudah ada, tetapi belum menggerakkan pose renderer yang sama. Tidak ada compositor kartu dinamis/reveal, layar printer terhubung, atau alur satu SyntheticPrintJob end-to-end. `main.dart` masih membuka `QueueSettingsScreen`.
- Bridge Android memiliki satu ExoPlayer dan satu SoundPool. Tes Flutter membuktikan kontrak MethodChannel melalui mock; itu belum membuktikan lifecycle decoder/surface/pergantian file pada perangkat.
- Profil timing pada test timeline adalah fixture pengujian, bukan parameter gerakan produk. Belum ada lintasan, urutan, kecepatan, akselerasi, durasi, jeda, atau batas gerak runtime yang disetujui.

### VALIDASI TERBARU
- Actions #42 dan #43 gagal saat perbaikan workflow/analyzer; Actions #44 (ID `53148382064`) berhasil pada commit pemicu `e425293f33db0d4b51f88174e750466ab15a47ee`.
- Run #44 menjalankan formatter, Flutter analyzer, Flutter tests, dan build APK debug sampai sukses. Tes root dan PirateTok dilewati karena tidak ada perubahan source terkait pada branch M2.
- Workflow menjalankan format sebelum analyzer/tes/build, membuat fixture H.264 hanya di jalur debug, kemudian menyinkronkan hasil format/build input ke HEAD `2103b0e`. Commit sinkronisasi berisi format source Flutter, lockfile hasil dependency resolution, dan fixture debug; tidak ada workflow kedua karena commit memakai `[skip ci]`.
- Actions #44 tidak mengunggah artifact. Tidak ada APK yang bisa diunduh dari run tersebut. Belum ada uji HP, pengukuran frame drop/CPU/RAM, atau penerimaan visual.

### AUDIT BUNDLE ARTWORK DAN FONT
- Bundle `app/assets/pfp_m2_runtime_assets_bundle.zip` memiliki 32 entri: 12 WebP ornament, 12 layout JSON, mapping Free/Small V3, latar resmi 1536×1536, empat PNG mekanisme v4, README, dan checksum.
- Paket sumber Library mengonfirmasi 12 master artwork dan layout; paket runtime lama yang membawa background 720×800, komponen mekanisme lama, dan tracking lama tidak boleh dipakai untuk menggantikan aset resmi M2.
- Tidak ditemukan file font pada bundle runtime M2 atau Library yang diperiksa. Metadata layout masih mencantumkan Noto, tetapi keputusan proyek mewajibkan Roboto Serif Variable dan Roboto Variable dari sumber resmi dengan lisensi. Tambahkan aset font dan lisensinya sebelum implementasi komposisi teks; jangan memakai Noto atau font sistem sebagai fallback diam-diam.

### TITIK LANJUT DAN ATURAN PERSETUJUAN
- M1 tetap selesai. M2 tetap aktif dan fondasi awalnya sudah tersimpan; statusnya belum menjadi engine cetak terpadu.
- Langkah berikutnya adalah menuntaskan satu engine Canvas 2D yang menghubungkan controller/timebase, satu Ticker, dan satu renderer yang sama. Pertahankan komponen/ticker/player/audio manager yang ada; jangan membuat implementasi paralel.
- Langkah desain gerakan setelah fondasi terhubung tetap memerlukan koordinasi dan persetujuan eksplisit pengguna sebelum menentukan lintasan, urutan, kecepatan, akselerasi, durasi, jeda, travel, atau batas gerak. Jangan menurunkan parameter itu dari GIF mapping, run eksperimen lama, atau hasil akun lain.
- Jangan masuk M3 (queue/consumer produksi), M4 (UI importer/katalog video), Gift LIVE produksi, atau auto-print. `commonMsgIdVerified=false` tetap wajib.
- Bagian BR di atas adalah snapshot historis sebelum enam commit M2. Fakta di bagian BS ini menggantikannya untuk status terkini; jangan menggunakan klaim BR bahwa M2 belum dimulai sebagai dasar kelanjutan.


## BT. Font runtime dan koreksi proses build — 1 Januari 2027

### DITERIMA — sumber keluarga font runtime
- Keluarga font yang diputuskan pengguna tetap Roboto Variable dan Roboto Serif Variable; Noto pada metadata layout tidak digunakan sebagai font runtime.
- Branch M2 kini membundel Roboto + Roboto Serif, masing-masing normal dan italic, beserta lisensi SIL Open Font License 1.1. Sumber dipatok pada Google Fonts revision `d50d12f162efc7bde4ce60f64b03949c56c9f317`; file diverifikasi dengan hash Git blob di workflow.
- Pendaftaran keluarga di `app/pubspec.yaml` dan keberadaan file sudah diuji. Ini **belum** mengunci bobot final, nilai axis variable, atau style per elemen kartu.

### KOREKSI PROSES — build APK tidak boleh ikut otomatis
- Actions #45 (ID `53155384221`) berhasil menjalankan formatter, analyzer, tes Flutter, dan build debug. Pengambilan font serta tes lulus, tetapi APK tidak diunggah sebagai artifact dan tidak diuji pada HP.
- Build APK tersebut tidak diperlukan untuk mengambil atau mendaftarkan font. Langkah build berjalan karena workflow M2 masih menjalankan build tanpa kondisi pada setiap push aplikasi. Ini adalah kesalahan proses dan tidak boleh diulang.
- Aturan SPEC tetap berlaku: build hanya saat dibutuhkan untuk evaluasi perangkat, diminta pengguna, atau menjadi deliverable tahap tersebut. Sebelum push source app berikutnya, ubah workflow agar pemeriksaan format/analyzer/tes tetap berjalan tetapi build APK bersifat opt-in. Saat build benar-benar dibutuhkan, sediakan artifact yang bisa diunduh.
- Run #45 tidak berarti M2 selesai. Engine cetak terpadu, komposisi kartu/reveal, profil gerakan yang disetujui, dan satu alur PrintJob masih menjadi pekerjaan M2.


## BU. Koreksi akhir: sakelar build APK pada workflow push — 1 Januari 2027

### DITERIMA — push normal tetap berjalan, build APK bisa dilewati atau diaktifkan
- Pengguna mengoreksi pendekatan `workflow_dispatch`: tidak boleh mengharuskan pengguna membuka Actions dan memulai workflow manual untuk membuat APK.
- Workflow `.github/workflows/dart-core-validation.yml` di `main` dan branch M2 tetap memakai pemicu `push` yang sudah ada.
- Sakelar ada di bagian atas file: `BUILD_APK: 'false'`. Dengan nilai ini, push menjalankan formatter/analyzer/tes yang sesuai dan melewati langkah build serta upload APK.
- Bila sebuah push memang harus menghasilkan APK, ubah `BUILD_APK` menjadi `'true'` di branch target lalu push. Workflow push yang sama akan membangun APK debug dan mengunggah artifact `pfp-printer-debug-<run_number>` (retensi 7 hari).
- Kembalikan sakelar ke `'false'` setelah APK selesai dibuat agar push biasa berikutnya tidak menjalankan build lagi. Selama nilainya `'true'`, setiap push yang cocok dengan filter workflow akan ikut membangun APK.
- Tidak ada `workflow_dispatch` untuk build APK. Pemicu manual yang sebelumnya ditambahkan telah dihapus; keputusan pengguna tentang perilaku produk/milestone lainnya tidak diubah.
- Workflow `main` diperbarui pada commit `8340a80ea2d97c31bcc5342314c7f9aed529d583`; workflow M2 pada commit `7807c6854c9d2569f7149b5f052efcdb5f3c0149`. README kedua branch diselaraskan dan branch M2 disinkronkan dengan main melalui merge commit `106e79796ea267ccd3dd7877b30cc379bff8b9af`.
- Action upload-artifact dipatok pada SHA `cf430e030ddbb5b0abf93d22962f4752f3646cd9` (v7.0.2).
- Semua commit workflow/README menggunakan `[skip ci]`; tidak ada Actions run atau APK build baru yang terpicu. Konfigurasi dibaca ulang pada kedua branch dan diperiksa secara statis; belum ada workflow run baru yang membuktikan perilaku runtime.

### BATAS
- Perubahan ini hanya memperbaiki cara mengaktifkan build dalam workflow; tidak mengubah source engine, persetujuan visual, atau aturan milestone.
- Build tetap hanya untuk evaluasi perangkat, permintaan pengguna, atau deliverable yang jelas.

## BV. Sambungan satu controller/timebase/Ticker ke satu Canvas stage — 1 Januari 2027

### DIIMPLEMENTASIKAN — jalur engine M2 tunggal
- Branch kerja: `m2/engine-player-foundation-20270101`.
- Source disimpan pada commit `2d0a6d418edc0258127384cc48f3b272b7a47c32`; koreksi analyzer `be0ef1dd9534289fb57f5aac53f45d9a450ef887`; sinkronisasi formatter workflow `4e194975da19f0121ee57caecc2101a1d86c20e6`.
- `PrinterEngineCanvas` menghubungkan `SingleTickerPrintController` yang sudah ada dengan `PrinterStage` Canvas yang sudah ada. Satu controller/Ticker dipakai kembali saat SyntheticPrintJob/profile diganti. Tidak dibuat engine, renderer, controller, ticker, player atau audio manager kedua.
- Controller mendapat `stop()` untuk menghentikan job sintetis dan mengosongkan referensi timeline/job sambil mempertahankan Ticker yang sama.
- `PrinterStageFrame` menjadi kontrak masukan renderer tunggal: pose empat mekanisme, satu raster artwork transparan siap gambar 1536×1536, clip reveal opsional, dan glow yang sudah disiapkan. Pengolahan/decode artwork tidak dilakukan dalam paint setiap frame.
- `PrinterStageFrameResolver` sengaja disuntikkan dari luar dan belum diberi profil produksi. Tidak ada lintasan, urutan gerak, kecepatan, akselerasi, durasi, jeda, travel, atau batas gerak yang ditebak atau ditetapkan.
- Tes `printer_engine_canvas_test.dart` menguji satu alur Canvas/Ticker yang sama untuk dua SyntheticPrintJob berurutan (Free dan Gift Large).

### VALIDASI
- Run #46 (ID `53161069050`) menemukan dua kesalahan analyzer pada assert konstruktor const yang membaca dimensi gambar runtime. Kesalahan diperbaiki dengan menjadikan konstruktor umum non-const sambil mempertahankan konstruktor standby const.
- Run #47 (ID `53161288988`) **SUCCESS** pada SHA pemicu `be0ef1dd9534289fb57f5aac53f45d9a450ef887`: formatter, Flutter analyzer, dan Flutter tests lulus. Root/PirateTok dilewati karena source M1 tersebut tidak berubah pada branch M2.
- Workflow menyinkronkan formatting ke commit `4e194975da19f0121ee57caecc2101a1d86c20e6`; hanya format file `printer_engine_canvas.dart` yang berubah pada commit sinkronisasi.
- `BUILD_APK=false`; langkah build dan upload APK dilewati. Run #47 melaporkan 0 artifact. Tidak ada APK atau uji perangkat/visual pada HP.

### BATAS DAN LANGKAH BERIKUTNYA
- Integrasi jalur waktu ke Canvas sudah ada dan lolos tes otomatis, tetapi komposisi artwork/avatar/frame/teks, reveal yang terhubung pada job nyata, mapping pose, profil gerak, player/audio terhubung ke fase, layar cetak, serta uji perangkat belum selesai.
- Gunakan aset dan layout yang sudah disetujui; pertahankan mapping mekanisme v2. Jangan menetapkan bobot/axis font final tanpa keputusan. Jangan menggunakan mapping v1, Noto, aset lama yang sudah digantikan, atau GIF studi sebagai sumber parameter gerak.
- Langkah source berikutnya adalah komposisi raster kartu per job sebelum animasi, tanpa membuat renderer kedua dan tanpa parsing/decode setiap frame.
- Setelah itu, rancangan gerak harus dibuat dari nol dan dibawa kepada pengguna untuk persetujuan eksplisit sebelum implementasi resolver/profil gerak.
- Batas M2 tetap: satu SyntheticPrintJob; tidak ada queue/consumer produksi M3, UI importer video M4, Gift LIVE produksi, atau auto-print. `commonMsgIdVerified=false` tetap wajib.



### Sinkronisasi README dan branch dokumentasi — 1 Januari 2027
- README root diperbarui pada `main` commit `953b2aeb3d39ddf4deb386b5b65958fe7594072d` lalu disinkronkan ke branch M2 melalui merge commit `6c3c2f872421dda21eb498ad464b53ae2f5d0321`. Kedua branch menggunakan blob README yang sama.
- README sekarang memuat hasil Run #47 dan status engine M2 aktual; referensi HEAD statis di README dihapus agar tidak cepat kedaluwarsa. README meminta setiap sesi memeriksa HEAD langsung.
- `CURRENT_STATE.md`, `SPEC.md`, `START_HERE.md`, dan `DECISION_LOG.md` telah diselaraskan dengan status terbaru. Dokumentasi saja tidak memicu workflow aplikasi.

## BW. Keputusan teks dinamis maksimal dua baris dan komposisi raster M2 — 1 Januari 2027

### DITERIMA — Opsi A untuk semua teks dinamis
- Pengguna menyetujui bahwa nama, Gratitude, Follow, headline, pesan Dedication, dan nama penerima dapat ditampilkan maksimal dua baris.
- Jarak antarbari dan antarblok harus dihitung secara proporsional dari metrik huruf aktual, bukan memakai satu angka jarak secara serampangan.
- Teks tidak boleh dempet atau tumpang tindih. Ukuran boleh diperkecil hanya sampai batas minimum yang sudah ditetapkan pada JSON layout. Jika tetap tidak muat, komposer harus gagal secara jelas; jangan menimpa elemen lain, memotong dengan elipsis, atau mengubah batas minimum/layout tanpa persetujuan.
- Pesan Dedication dua baris mengikuti dua baseline sumber pada layout; jika hanya satu baris, letakkan di tengah kedua baseline sumber.

### DIIMPLEMENTASIKAN — komposer artwork pada jalur renderer tunggal
- Branch kerja: m2/engine-player-foundation-20270101; source komposer terakhir ccf5c3f6137c189b0d9a7c51916e37564ef6b243 (verifikasi HEAD aktual setelah workflow).
- File baru app/lib/engine/printer_artwork_composer.dart menyiapkan komposisi sebelum animasi untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Masukan avatar dipisahkan dari kontrak/persistensi PrintJob M1.
- Komposer memakai arsip WebP/JSON yang telah dibundel, posisi slot dari quad V3/V2 yang disetujui, serta geometri master asli untuk frame, ring, dan separator. Hasil diproyeksikan menjadi satu raster transparan 1536×1536 yang sesuai dengan PrinterStageFrame.preparedArtworkLayer.
- Untuk sheet multi-kartu, tiap kartu dikomposisikan dan digabung berurutan; raster sementara dilepas setelah digabung. Decode, JSON parsing, pengaturan teks, dan proyeksi tidak dilakukan per frame.
- Tidak ada engine/renderer/controller/Ticker kedua dan tidak ada parameter gerak yang ditetapkan. Tidak mengubah M1, queue, produksi LIVE, atau importer video M4.

### VALIDASI DAN BATAS
- Actions Run #48 dan #49 gagal di analyzer pada draft sebelum koreksi; tes tidak dijalankan pada kedua run tersebut.
- Actions Run #50 (ID 53167372074) pada SHA ccf5c3f6137c189b0d9a7c51916e37564ef6b243: formatter dan Flutter analyzer PASS; Flutter tests masih berjalan pada saat entry ini dicatat. Hasil tes belum boleh dianggap lulus sampai status akhir diperiksa.
- BUILD_APK=false; build APK dan upload artifact dilewati. Belum ada APK, penilaian visual atau uji perangkat.
- Bobot/axis font final tetap belum terkunci. Implementasi ini tidak menetapkan ulang pilihan tipografi secara final.


## BX. Deliverable wajib untuk setiap jenis penilaian — keputusan pengguna 1 Januari 2027

### DITETAPKAN — preview visual dan APK perangkat tidak boleh dihilangkan
Keputusan eksplisit pengguna: untuk semua chat dan semua pekerjaan PFP Printer Android, setiap run yang membutuhkan penilaian visual harus menghasilkan preview yang dapat dinilai pengguna; setiap run yang membutuhkan penilaian gerakan atau audio harus menghasilkan APK yang dapat dipasang untuk diuji pengguna. Ini adalah aturan repository lintas-sesi, bukan preferensi sementara.

1. **Penilaian visual → preview wajib pada run yang sama.** Preview minimal PNG hasil render aktual dari source, aset, layout, dan geometri yang sedang diuji. Bila yang dinilai penempatan artwork di kertas printer, PNG harus memperlihatkan adegan printer/kertas lengkap dengan artwork pada posisi nyata. Raster transparan, screenshot kode/log, tabel koordinat, atau placeholder saja tidak memenuhi aturan.
2. Preview menggunakan aset resmi dan geometri yang telah disetujui. Data contoh/fixture boleh digunakan bila input produksi belum tersedia, tetapi harus ditandai dan tetap realistis. Sertakan semua variasi relevan dari batch; jangan mengambil satu template sebagai bukti untuk semua template yang berubah.
3. **Penilaian gerakan atau audio perangkat → APK wajib pada run yang sama.** APK debug harus benar-benar dapat dipasang, memuat jalur uji untuk gerakan/audio yang dinilai, dan tidak mengandalkan Gift LIVE produksi atau auto-print. GIF/MP4 rekaman gerakan boleh menjadi bukti tambahan, bukan pengganti APK.
4. Bila visual dan gerakan/audio sama-sama membutuhkan penilaian, run yang sama wajib menghasilkan **preview PNG dan APK**. Tidak boleh memilih salah satunya.
5. Semua deliverable wajib berasal dari SHA source yang divalidasi run itu, benar-benar dihasilkan, diunggah sebagai artifact, diperiksa keberadaan/jenis/kelayakan unduhnya, dan dibagikan langsung kepada pengguna. Tautan halaman Actions saja tidak cukup.
6. Formatter/analyzer/tes otomatis lulus hanya membuktikan pengujian otomatis. Hasil tersebut tidak menggantikan preview/APK dan tidak berarti pengguna sudah menerima kualitas visual, gerakan, atau audio.
7. Jenis output harus diputuskan sebelum run melalui preflight. Workflow harus sudah mampu menghasilkan preview dan/atau APK yang dibutuhkan. Jika belum, perbaiki serta audit workflow sebelum run; jangan memulai run test-only lalu menunda deliverable yang sudah diketahui diperlukan.
8. Efisiensi Actions tetap wajib: gabungkan perubahan dan evaluasi terkait dalam satu batch. Ketentuan ini bukan alasan untuk membangun APK pada setiap edit kecil atau menjalankan run duplikat yang tidak perlu.
9. Status pekerjaan tidak boleh disebut siap dinilai bila preview/APK yang wajib tidak dihasilkan atau tidak dapat diunduh. Jangan mengganti bukti yang hilang dengan klaim bahwa tes otomatis lulus.

### PENERAPAN LANGSUNG PADA M2
- Run #50 (ID 53167372074) dibuat sebelum aturan deliverable ini dicatat; run tersebut tidak menghasilkan preview maupun APK sehingga tidak memenuhi gate penerimaan visual.
- Ketentuan preview statis tersebut kemudian dipenuhi oleh Run #53 (ID 53171363760), yang menghasilkan 15 PNG full-scene dan contact sheet pada artifact `pfp-m2-visual-previews-53` (ID 18413843545). Artifact tersedia untuk penilaian, tetapi **belum diterima secara visual oleh pengguna**.
- Saat gerakan atau audio M2 perlu dinilai pada perangkat, run yang sama harus menghasilkan APK debug installable dengan jalur uji gerak/audio tersebut. Bila visual dan gerak/audio dinilai bersama, hasilkan PNG preview dan APK dari SHA yang sama.
- Aturan ini tidak mengubah batas keamanan proyek: tidak ada Gift LIVE produksi/auto-print; commonMsgIdVerified=false tetap berlaku.


## BY. Hasil akhir Actions Run #50 — 1 Januari 2027

### STATUS TERVERIFIKASI
- Run #50: ID `53167372074`; SHA pemicu `ccf5c3f6137c189b0d9a7c51916e37564ef6b243`; job ID `164641388045`.
- Formatter PASS dan Flutter analyzer PASS.
- Flutter tests FAILED: **19 passed, 3 failed**.
- Dua test komposer gagal karena data uji `displayName` yang dipilih memang tidak muat dalam maksimal dua baris pada batas minimum layout (66 px untuk Free/Small dan 68 px untuk Large+). Komposer melempar StateError seperti kebijakan fail-closed; ini bukan alasan untuk menurunkan minimum font atau memperlonggar batas layout. Ganti fixture lulus dengan teks representatif yang muat, sambil mempertahankan tes negatif untuk teks yang mustahil dimuat.
- Tes `one SyntheticPrintJob hands its prepared raster to the existing Canvas stage` timeout setelah 10 menit. Penyebabnya belum diketahui; periksa lifecycle widget/Ticker, await komposisi, dan log/test harness secara spesifik. Jangan langsung menganggapnya bug gerakan atau mengulang run tanpa diagnosis.
- `BUILD_APK=false`; build dan upload APK dilewati. Run tidak menghasilkan preview PNG maupun APK, dan tidak memiliki artifact. Karena itu, komposisi belum diterima secara visual.
- Keputusan deliverable BX sudah berlaku: run berikutnya yang ditujukan untuk penilaian komposisi harus menggabungkan validasi yang telah diperbaiki dengan render/unggah PNG preview adegan printer+kertas. Jangan menurunkan batas font, jangan menyebut hasil visual diterima, dan jangan memecah preview menjadi run tambahan yang sebenarnya bisa disiapkan bersamaan.


## BZ. Sinkronisasi catatan dan template handoff — 1 Januari 2027
- Snapshot repository saat handoff: main `953b2aeb3d39ddf4deb386b5b65958fe7594072d`; M2 `ccf5c3f6137c189b0d9a7c51916e37564ef6b243`; project-notes sebelum sinkronisasi ini `b2f734a1e8057d3c18a5b51cb2e6e07601ec2355`. Selalu periksa ulang HEAD sebelum bekerja.
- README pada main dan M2 diselaraskan dengan komposer artwork, hasil Run #50, dan aturan preview PNG/APK.
- START_HERE mengganti template chat baru yang usang dengan prompt handoff M2 saat ini. CURRENT_STATE memperjelas langkah berikutnya dan menghapus instruksi lama yang mengarahkan penilaian statis melalui APK sebagai pengganti preview. SPEC menyamakan deliverable hasil M2: preview PNG untuk visual, APK untuk gerakan/audio, atau keduanya pada satu run bila kedua jenis penilaian diperlukan.
- Run #50 tetap FAILURE: formatter/analyzer PASS, 19 tes PASS dan 3 FAIL, build/APK/preview tidak ada. Sinkronisasi dokumentasi tidak mengubah source aplikasi dan tidak memicu Actions.


## CA. Hasil Actions Run #51–#53, preview statis, dan handoff M2 — 2 Januari 2027

### STATUS VALIDASI TERBARU
- Run #51 (ID `53171047002`, SHA `98ea104de455373ca30f640d7ead643b37e7d00e`) gagal di analyzer karena file tes preview memakai helper/API yang belum benar.
- Run #52 (ID `53171246494`, SHA `5a80b3b5ac99e0d220541abeab5bce54fdaf50a0`) kembali gagal di analyzer; koreksi sebelumnya belum menyelesaikan seluruh rujukan helper font dan penggunaan `File.listSync`.
- Run #53 (ID `53171363760`, SHA pemicu `1c76e81c3cde6fbad6103f2888f7cfb4f9922516`) SUCCESS. Formatter PASS; Flutter analyzer PASS (`No issues found`); seluruh 23 tes Flutter PASS.
- Workflow menjalankan formatter sebelum analyzer/test, kemudian menyimpan hasil format ke commit `2b2c87e4eb12b31543f365f11bbec9661e2f3532` memakai pesan `[skip ci]`. Tidak ada run tambahan dari sinkronisasi itu.
- `BUILD_APK=false`; build APK dilewati. Tidak ada APK, pengujian perangkat, atau pengukuran performa dari Run #53.

### ARTIFACT VISUAL
- Artifact `pfp-m2-visual-previews-53`, ID `18413843545`, ukuran 18.637.772 byte.
- Isi 17 file: 15 PNG full-scene 1536×1624 (T1–T6, 04–09, 10–12), satu contact sheet 1536×2707, dan README. Seluruh preview memakai renderer/stage dan komposer aktual pada latar resmi dengan komponen mekanisme statis; avatar/nama contoh ditandai bukan data LIVE.
- [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).
- **Snapshot historis saat CA dicatat:** preview tersedia dan status penerimaan pengguna belum tercatat. Status tersebut kemudian diperbarui oleh keputusan CB di bagian paling akhir file, setelah pengguna menyatakan komposisi Run #53 diterima pada 2 Januari 2027.

### PELAJARAN PROSES
- Run #51 dan #52 seharusnya dicegah dengan audit penuh file tes, helper font, API Flutter, dan tipe file sebelum push pertama.
- Jangan melakukan push/run satu demi satu untuk memperbaiki temuan yang dapat dibaca dari seluruh source terlebih dahulu. Kumpulkan semua masalah, perbaiki dalam satu batch, audit ulang, lalu satu workflow gabungan.
- Dokumentasi dan README disinkronkan tanpa menjalankan workflow aplikasi; perubahan tersebut tidak mengubah source M1 atau M2.

### LANGKAH DAN BATAS
- Gerbang terdekat adalah penilaian statis preview Run #53 oleh pengguna. Jangan menjalankan ulang Actions atau generator hanya untuk menyajikan file yang sudah tersedia.
- Bila komposisi diterima, siapkan konsultasi rancangan gerakan runtime dari nol. Jangan mengimplementasikan gerakan, resolver, atau profil sebelum pengguna menyetujui rancangan.
- Semua lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas, dan reveal runtime harus dibuat dari nol. Run #63/#64 dan eksperimen lama lainnya, APK lama, serta angka pada `motion_study_only` tidak boleh digunakan sebagai acuan parameter.
- Geometri/anchor/sambungan mekanik yang sudah disetujui tetap dipertahankan. Jangan mengubahnya ketika merancang gerakan.
- Untuk gerakan/audio yang perlu dinilai pada perangkat kelak, workflow yang sama harus menghasilkan APK debug installable; sertakan PNG preview juga bila visual ikut dinilai. M3/M4 belum dimulai; `commonMsgIdVerified=false` tetap berlaku.



## CB. Komposisi statis Run #53 diterima pengguna — 2 Januari 2027

### DITERIMA — persetujuan visual statis
- Pengguna menyatakan secara eksplisit pada 2 Januari 2027 bahwa preview visual Run #53 telah diterima dan disetujui.
- Penerimaan mencakup komposisi statis pada 15 PNG full-scene dan contact sheet yang dihasilkan oleh Run #53; tidak membuka ulang persetujuan layout, artwork, geometri, atau mekanisme yang sudah disetujui sebelumnya.
- Penerimaan ini **tidak** mencakup lintasan/urutan gerakan, kecepatan, akselerasi, durasi, jeda, batas gerak, reveal, lampu, suara, performa, atau perilaku pada perangkat. Semua unsur gerak runtime tetap harus dirancang dari nol dan disetujui eksplisit sebelum coding atau penetapan angka.
- Langkah berikutnya adalah konsultasi rancangan gerak M2 untuk Free/Small, Large+, dan Dedication dengan satu timebase/renderer/controller/Ticker yang sudah tersedia. Jangan mengulang M1 atau membangun ulang fondasi M2.
- Run #53 tetap SUCCESS untuk formatter, analyzer, dan 23 tes Flutter; artifact pfp-m2-visual-previews-53 tetap merupakan hasil statis. `BUILD_APK=false`; run tersebut tidak menghasilkan APK atau menguji gerakan/audio di HP.


## CC. Arahan awal tiga task gerak M2 dan standby diterima — 2 Januari 2027

### DITERIMA / DICATAT DARI PENGGUNA
- Pengguna kembali menyetujui posisi standby yang sudah dipetakan pada mekanisme v2. Koordinat/anchor/sambungan standby tidak dibuka ulang.
- Pekerjaan gerak dibagi menjadi tiga task berdasarkan tipe kartu: (1) Free/Gift Small, (2) Gift Large+, (3) Dedication. Pembagian ini adalah tiga profil perilaku, bukan izin membuat tiga engine atau renderer.
- Task 1: foto profil dicetak dengan lima sapuan dari atas ke bawah dan reveal foto bersama ornamen harus mengikuti printhead; berikutnya nama/username ditulis kiri-ke-kanan dengan karakter sedikit tersendat; terakhir bingkai ditelusuri dari pojok kiri atas ke kanan atas, turun ke kanan bawah, ke kiri bawah, lalu naik kembali ke titik awal, cepat dan tanpa jeda pada sudut.
- Task 2: urutan dasar sama dengan Task 1; gerakan menulis nama/username juga diterapkan pada tulisan tambahan di bawah bingkai dan disesuaikan dengan lebar tulisan yang lebih besar; bingkai tetap terakhir.
- Task 3: Dedication memakai profil tersendiri, kurang lebih mengikuti bagian video referensi yang menampilkan satu lembar didominasi tulisan.
- Sasaran rasa gerak cepat, mendekati video referensi. Hasil cetak harus tersinkron dengan printhead; foto profil/ornamen reveal searah sapuan dari atas ke bawah, nama mengikuti gerak menulis, dan bingkai muncul terakhir.
- Video referensi `/Screenrecorder-2026-12-10-05-44-04-957.mp4` di Library root diperiksa. Halaman text-only yang dimaksud memperlihatkan tulisan muncul berurutan dari area atas ke baris lebih bawah sementara printhead/rakitan mengikuti proses tersebut.

### BATAS PERSETUJUAN
- Ini adalah penerimaan posisi standby dan pencatatan kebutuhan/karakter gerak. Pengguna belum menyetujui rancangan gerak lengkap, angka speed/acceleration/duration/delay/travel, urutan mikro, mask/reveal final, jumlah putaran bingkai, atau parameter runtime. Tidak boleh coding/menetapkan angka sebelum diskusi dan persetujuan eksplisit.
- Kecepatan video hanya rujukan kualitatif; jangan menyalin timestamp, frame rate, durasi, lintasan, atau angka apa pun dari video/GIF/motion study.
- Ada satu klarifikasi: lima sapuan foto kemungkinan berarti lima sapuan horizontal kiri-ke-kanan dengan posisi tiap lintasan turun bertahap; wajib dikonfirmasi pengguna sebelum dianggap keputusan.
- Seluruh tiga task tetap memakai satu engine, satu controller/timebase/Ticker, satu Canvas renderer, satu player/decoder, satu audio manager. Kertas, curl, latar, dan rel statis tetap diam. Lampu mengikuti fase cetak yang sesuai. `commonMsgIdVerified=false`; M3/M4 belum dimulai.
- Rincian lengkap dan hal yang belum diputuskan dicatat dalam `M2_MOTION_DESIGN.md` pada branch `project-notes`.


## DD. Lima sapuan foto dikonfirmasi; return printhead dan feed kertas/kartu ke curl — 2 Januari 2027

### ARAHAN/PERSYARATAN PENGGUNA
- Lima sapuan foto Task 1 adalah lintasan horizontal dari kiri ke kanan, dengan setiap lintasan berikutnya bergeser ke jalur yang lebih bawah.
- Printhead/rakitan harus kembali ke posisi standby setelah tahap cetak mengikuti video referensi.
- Kertas bergerak/feed mengikuti video referensi. Kartu yang sudah tercetak tetap menyatu dengan lembar dan bergerak bersama kertas sampai zona curl; jangan membuat kartu berhenti di bidang datar, terlepas, atau menghilang mendadak di batas curl.
- Metode untuk tiga task, return, dan feed kertas wajib ringan pada APK. Kualitas artwork, detail, kejernihan, perspektif, dan kelancaran gerak tidak boleh dikorbankan untuk menghemat sumber daya.

### KONSEKUENSI TERHADAP KEPUTUSAN LAMA
- Arahan terbaru mengganti ketentuan SPEC sebelumnya yang menyatakan kertas/curl selalu diam. Bentuk awal tetap bersumber dari gambar latar resmi; lingkungan printer, meja, dan rel tetap diam, sedangkan kertas serta artwork di atasnya bergerak selama fase feed.
- Tetap satu timeline/controller/Ticker/renderer. Tidak boleh dibuat ticker atau renderer khusus kertas.

### FAKTA KODE DAN RISIKO TEKNIS
- Pada source M2 saat checkpoint ini, background yang digunakan `PrinterStage` masih satu bitmap gabungan printer dan kertas. `PrinterStageFrame` belum menerima transform feed kertas, transform artwork terkait, atau occlusion curl. `PrinterStageFrameResolver` belum memiliki profil gerak produksi.
- Fitur feed kertas/kartu menuju curl belum diimplementasikan, tetapi secara teknis dapat dibuat pada Canvas renderer yang sama. Perlu persiapan layer dari background resmi serta geometri/clip agar komposit awal tetap sama dan kartu tampak melekat pada lembar.
- Metode yang disarankan untuk dievaluasi: raster/mask/geometri disiapkan sebelum animasi, kertas dan artwork memakai transform yang selaras pada timeline tunggal, deformasi dibatasi pada zona curl, dan cache/clip digunakan ulang. Perpindahan datar saja lebih ringan tetapi berisiko terlihat terlepas atau menembus curl; tidak diterima bila hasil visualnya gagal.
- Tidak ada APK/uji perangkat/pengukuran performa pada checkpoint ini. Tidak ada source aplikasi yang diubah; pembaruan ini hanya dokumentasi.

### STATUS PERSETUJUAN
- Jumlah dan arah lima scan sudah dikonfirmasi.
- Perilaku return printhead mengikuti video dan kebutuhan feed kertas/kartu sampai curl diterima sebagai persyaratan.
- Detail lintasan return/feed, deformasi/occlusion curl, parameter runtime, teknik teknis final, serta bukti performa APK belum disetujui atau diuji. Jangan mulai coding motion sebelum rancangan lengkap disetujui.


## DE. Batas akhir kartu di curl dan kewajiban APK setiap run Task 1 — 2 Januari 2027

### ARAHAN WAJIB PENGGUNA
- Peta geometri pengguna berukuran 1536×1536 menandai zona transisi lengkung sekitar Y=1220–1300 dan kotak oranye `MUKA CURL / LENGKUNG DEPAN` sekitar Y=1300–1436.
- Kartu yang tergulung harus diam pada posisi akhir di dalam kotak oranye muka curl. Kartu tidak boleh melewati garis oranye paling atas kotak tersebut (sekitar Y=1300) ke arah atas.
- Kartu wajib mengikuti kontur dan perspektif permukaan curl secara realistis; dilarang tampak seperti tempelan/stiker datar, melayang, menembus kertas, terpotong aneh, atau berubah bentuk secara tidak wajar.
- Gerakan return printhead ke posisi standby adalah bagian Task 1 dan harus dikerjakan serta diuji dalam Task 1.
- Setiap Actions run yang mengerjakan implementasi/perbaikan/validasi gerak Task 1 wajib menghasilkan APK debug installable untuk diuji langsung di HP. APK harus mencakup scan foto, penulisan nama, tracing bingkai, return printhead, feed kertas/kartu, serta hasil akhir diam di curl. Tidak boleh ada Task 1 motion run test-only tanpa APK. Bila visual turut dinilai, PNG preview juga wajib dari run/SHA yang sama.

### BATAS TEKNIS DAN PERSETUJUAN
- Lingkungan printer, meja, dan rel tetap statis. Latar resmi tetap sumber komposit awal; saat feed, lembar kertas dan artwork kartu bergerak bersama menuju curl.
- Satu timeline/controller/Ticker/renderer tetap dipakai. Tidak boleh ada sistem animasi atau renderer kertas terpisah.
- Teknik deformasi, mask/occlusion, pemisahan layer, timing, dan urutan/overlap return terhadap feed belum disetujui. Metode harus ringan namun tetap realistis; pembuktian melalui APK di HP diperlukan.
- Perubahan ini mengganti arahan terdahulu yang mewajibkan kertas/curl tetap statis. Geometri standby mekanisme tetap seperti mapping v2 yang disetujui.
- Catatan ini hanya dokumentasi; source aplikasi tidak berubah dan tidak ada Actions dijalankan.

## DF. Alur operasional Task 1 Free/Small — zig-zag, slot acak, dan feed sekali per lembar — 2 Januari 2027

### KEPUTUSAN PENGGUNA DIKUNCI
- Lima sapuan foto profil/ornamen bergerak zig-zag turun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Setiap sapuan mencetak, termasuk gerakan kanan→kiri; tidak ada gerakan balik kosong. Keputusan ini menggantikan catatan lebih lama yang menyebut semua sapuan kiri→kanan.
- Satu event cetakan langsung mencetak satu kartu sampai seluruh tahapnya selesai: foto profil+ornamen → nama/username → bingkai. Dilarang pindah ke kartu lain di tengah tahapan sebuah kartu.
- Urutan slot kartu diacak satu kali untuk setiap lembar template 4/5/6 kartu. Setiap slot aktif digunakan tepat satu kali; contoh template empat kartu: 3→2→1→4. Posisi layout tidak berubah. Pemilihan template tetap terpisah dan mengikuti keputusan pasangan template terdahulu.
- Satu event kartu tidak menunggu event lain. Setelah kartu selesai, sistem menunggu event berikutnya dan memproses satu kartu penuh pada slot acak berikutnya.
- Kertas tidak bergerak antar-kartu. Feed hanya dilakukan setelah semua slot lembar terisi.
- Setelah lembar penuh, printhead kembali ke posisi standby terlebih dahulu; kemudian kertas bergerak tepat satu kali untuk membawa lembar/kartu menuju curl dan menyiapkan lembar kosong berikutnya. Return dan feed tidak overlap.
- Jika lembar belum penuh, tidak ada feed parsial/otomatis. Lembar tetap di tempat sambil menunggu cetakan berikutnya.

### BATAS DAN KONSEKUENSI
- Urutan acak dapat meningkatkan jarak perpindahan printhead. Jangan mengganti urutan yang dipilih menjadi urutan slot terdekat sebagai optimasi tersembunyi.
- Bila event tambahan tidak datang, lembar tetap belum lengkap dan tidak bergerak untuk mengeluarkan lembar baru. Ini konsekuensi langsung dari aturan feed yang hanya terjadi setelah semua slot terisi.
- Titik lintasan, parameter waktu/kecepatan, perpindahan antar-slot, teknik curl, dan detail teknis lain belum ditetapkan. Semuanya harus dirancang dari nol dan disetujui sebelum coding.
- Fokus kerja berikutnya hanya Task 1 Free/Small. Task 2 dan Task 3 tidak dibuka.
- Source code tidak berubah. Checkpoint ini hanya dokumentasi; tidak menjalankan GitHub Actions dan tidak menghasilkan APK.