# CURRENT_STATE — PFP Printer Android

> Snapshot kanonis per 31 Desember 2026. Jika status berubah, perbarui bagian ini; jangan menambahkan snapshot audit baru di bawah dokumen. Riwayat keputusan penting berada di DECISION_LOG.md.

## Status singkat

- Semua chat wajib menggunakan Bahasa Indonesia sederhana dan menganggap pengguna tidak memahami pemrograman. Jelaskan istilah teknis dengan bahasa sehari-hari.
- Proyek: pembangunan ulang PFP Printer Android dari nol.
- Repository: yogaadiari-sys/Printer-Live.
- Fokus aktif: **M1 — Fondasi proyek dan penguncian kebutuhan**.
- Status M1: **READY TO START — belum dimulai**. Pembuatan repository dan dokumentasi bukan penyelesaian M1.
- Aplikasi baru, source Flutter, aset runtime, tes, workflow build, GIF, dan APK belum dibuat.
- Tidak ada migrasi source code lama. Keputusan visual yang sudah diterima tetap menjadi persyaratan desain, bukan kode yang harus disalin.

## Repository dan branch

- main: khusus source aplikasi, aset runtime yang disetujui, tes, dan konfigurasi build.
- project-notes: khusus empat dokumen kesinambungan.
- HEAD main pada audit ini: 4f5b6a246493b884a39a4ebfafa0b1d965af026d.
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
| Dropbox | Artwork master/layer, video dan referensi visual yang diberikan pengguna |

Aplikasi tidak boleh bergantung pada Dropbox saat runtime. Aset yang telah diverifikasi dan diizinkan untuk dimasukkan ke repository dibundel sebagai aset aplikasi. Dropbox bukan tempat catatan kesinambungan.

## Status aset Dropbox

Listing folder /PFP Printer Project pernah berhasil dibaca pada audit 31 Desember 2026. Metadata yang ditemukan:

- PFP_Printer_Visual_Motion_Assets_v2.zip — 33,237,434 byte; kandidat paket yang harus diperiksa.
- PFP_Printer_Visual_Motion_Assets_v1_SUPERSEDED_DO_NOT_USE.zip — 33,121,751 byte; jangan digunakan.
- 14095.jpg, 13899.webp, dan 13470.mp4 — tercatat tersedia.
- Screenrecorder-2026-12-23-01-57-30-293.mp4 — tercatat tersedia.
- 11021.mp4 terdiri dari part00 sampai part04 dan 11021.mp4.parts-manifest.json.

**Batas verifikasi:** isi ZIP v2 belum dibuka/diinventarisasi. Master artwork, layer, dimensi, template mapping, dan file runtime belum terverifikasi. Listing nama/metadata bukan bukti isi arsip. Periksa ulang keberadaan file sebelum digunakan.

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
- Kertas harus tersambung ke mulut printer tanpa seam/gap/overlap/beda lebar; curl memakai metode Canvas ringan.
- Kecepatan sapuan SCAN Run #63/64 adalah acuan kalibrasi speed saja; lintasan/geometri lama tidak otomatis dipakai.
- Prinsip visual sambungan static-paper-to-mouth Run #179 diterima sebagai acuan perilaku, bukan kode.
- Gift Large+ memiliki sapuan tambahan untuk area bawah frame. Dedication memiliki urutan cetak teks tersendiri dengan renderer/timebase yang sama.
- Setiap preview untuk penilaian visual wajib menghasilkan GIF. Jika APK diminta atau dibutuhkan untuk tes perangkat, berikan file APK langsung setelah dibuat dan diverifikasi.
- Perangkat sasaran yang pernah tercatat: Redmi 13C, Android 15, RAM 6 GB. Verifikasi kembali sebelum menjadikan spesifikasi ini batas performa final.

Detail teknis dan kriteria penerimaan berada di SPEC.md; keputusan terdahulu berada di DECISION_LOG.md.

## Tampilan aplikasi yang harus dipertahankan

Pengguna telah menetapkan bahwa tampilan aplikasi baru harus mengikuti tampilan PFP Printer sebelumnya. Kode dibuat dari nol, tetapi desain dan pengalaman pengguna tidak boleh diganti sesuka hati.

### Screenshot referensi yang diberikan pengguna

- Screenshot portrait berukuran 691 × 1536 piksel.
- Urutan layout: header aplikasi → area printer utama yang paling dominan → area video pendamping 16:9 → area kontrol bawah.
- Header aplikasi memuat tulisan "PFP PRINTER" di kiri dan indikator koneksi di kanan.
- Area printer memperlihatkan mesin dari depan/atas, rel dan kepala cetak, alas meja, serta kertas lebar yang keluar dan melengkung ke arah bawah.
- Area video pendamping berada tepat di bawah visual printer dan berformat 16:9.
- Jam, notifikasi, baterai, sinyal, Wi-Fi, dan ikon sistem paling atas adalah milik Android, bukan bagian APK.
- Tombol "SIMULASIKAN GIFT LARGE" dan pesan kegagalan di sebelahnya adalah alat/teks pengujian sementara, bukan desain kontrol produksi yang wajib dipertahankan.

Ukuran screenshot hanya acuan perbandingan. Jangan menetapkan ukuran tetap berdasarkan 691 × 1536; tampilan harus menyesuaikan layar ponsel sambil mempertahankan proporsi dan urutan bagian.

Detail fungsi area video pendamping dan kontrol produksi final yang menggantikan tombol tes masih harus dicocokkan dengan referensi/aset atau dikonfirmasi sebelum implementasi final.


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
| M1 — Kunci kebutuhan dan fondasi aplikasi | Periksa aset; pastikan sumber event; kunci aturan gift/coin/threshold/kuantitas/prioritas; tentukan bentuk data permintaan cetak; buat aplikasi dasar yang bisa dibangun. | READY TO START; belum dimulai |
| M2 — Mesin cetak dan hasil visual | Bangun satu mesin cetak untuk satu permintaan contoh; Canvas, artwork, printhead, reveal, kertas/curl dan semua profil kartu. Tidak membuat antrean produksi atau koneksi platform. | Menunggu M1 |
| M3 — Antrean gift dan prioritas | Bangun satu antrean dan satu consumer; terapkan aturan M1; panggil mesin cetak M2. Gunakan data contoh, belum menghubungkan platform live. | Menunggu M1 dan M2 |
| M4 — Hubungkan event dan satukan aplikasi | Hubungkan platform sebenarnya ke M3, mesin cetak M2, tampilan/status, dan penanganan gangguan. Tidak menulis ulang M2/M3. | Menunggu M1–M3 |
| M5 — Uji dan perbaiki seluruh aplikasi | Uji alur utuh, semua kartu, antrean, GIF, kelancaran, memori, dan perangkat sasaran. | Menunggu M4 |
| M6 — APK final | Siapkan rilis, tanda tangan aplikasi secara aman, buat dan uji APK, lalu serahkan file APK. | Menunggu M5 |

### Hubungan tahap dan cara mencegah blocker

- M1 mengunci masukan yang diperlukan M2, M3, dan M4. Pertanyaan tentang aturan gift, coin, dan sumber event jangan ditunda sampai M3/M4.
- M2 memakai data permintaan cetak contoh dari M1. Jadi M2 dapat menguji gambar dan gerakan tanpa menunggu platform gift tersambung.
- M3 memakai aturan gift yang sudah dikunci di M1 dan mesin cetak yang sudah selesai di M2. M3 menguji antrean menggunakan data contoh.
- M4 baru menyambungkan platform sebenarnya ke antrean dan mesin cetak. M4 tidak membuat ulang keduanya.
- M5 menguji aplikasi yang sudah tersambung. M6 membuat APK dari hasil yang sudah lolos pemeriksaan.

Jika salah satu masukan M1 belum jelas, tanyakan kepada pengguna atau sepakati secara tertulis bahwa fitur itu ditunda. Jangan membiarkannya menjadi kejutan yang menghentikan M3/M4.

Persiapan dokumentasi dan pembuatan repository tidak dihitung sebagai penyelesaian M1. Milestone hanya boleh dinyatakan selesai setelah hasilnya benar-benar ada dan diperiksa.



## Pekerjaan berikutnya yang paling berguna

Lanjutkan M1 sesuai roadmap yang sudah disetujui:

1. Periksa isi paket aset v2 secara terarah; jangan gunakan paket v1 yang sudah superseded.
2. Inventarisasi artwork dan video yang benar-benar diperlukan: dimensi, alpha, layer, layout/artboard, mapping template, dan sumber frame asli.
3. Pastikan aset yang akan dimasukkan ke repository public memang boleh dipublikasikan; jangan menanyakan ulang pilihan visibilitas repository yang sudah ditetapkan pengguna.
4. Periksa sumber/kontrak event dan aturan gift yang tersedia. Susun hanya fakta yang dapat dibuktikan; ajukan pertanyaan yang masih material kepada pengguna.
5. Buat fondasi Flutter/Android minimal dan kontrak data yang sudah dapat dipastikan. Jangan membuat implementasi visual/queue yang bergantung pada aturan yang belum dikunci.

Kerjakan pemeriksaan aset dan fondasi M1 sebagai satu rangkaian kerja yang koheren sejauh aman. Jangan mengunduh seluruh arsip jika inspeksi/ekstraksi file terpilih bisa menyelesaikan kebutuhan.

## Status pengujian dan deliverable

- Source aplikasi: belum ada.
- Formatter/analyzer/unit test: belum dapat dijalankan karena source belum ada.
- Workflow GitHub Actions aplikasi: belum dibuat dan tidak dijalankan untuk dokumentasi.
- GIF proyek baru: belum ada.
- APK proyek baru: belum ada.
- Tidak ada hasil visual proyek baru yang sudah diterima pengguna.

## Aturan pembaruan status

Saat ada kemajuan nyata, perbarui snapshot ini secara langsung:
- status milestone dan satu langkah berikutnya;
- branch/commit source yang berubah;
- aset yang benar-benar diperiksa/diimpor;
- tes dan hasil aktual;
- GIF/APK yang benar-benar tersedia;
- keputusan yang sudah diterima/ditolak dan blocker yang belum terjawab.

Jangan menambahkan snapshot audit baru di bawah dokumen. Ganti informasi lama agar file ini selalu menjadi satu gambaran terkini. Catat keputusan jangka panjang di DECISION_LOG.md, bukan dengan menyalin ulang seluruh riwayat chat.