# DECISION_LOG — PFP Printer Android

Dokumen ini hanya menyimpan keputusan yang masih berlaku dan penolakan penting. Detail kebutuhan produk ada di `SPEC.md`; detail gerak ada di `M2_MOTION_DESIGN.md`; geometri ada di `MECHANISM_MAPPING.md`. Riwayat commit, Actions, audit harian, dan checkpoint yang sudah digantikan tidak disimpan di sini.

## 1. Tujuan dan batas proyek
- Aplikasi dibangun ulang dari nol. Source lama bukan fondasi implementasi, tetapi tampilan, artwork, dan perilaku yang sudah disetujui tetap menjadi persyaratan.
- Urutan milestone: M1 kebutuhan/fondasi → M2 mesin dan gerak → M3 queue/consumer produksi → M4 integrasi LIVE dan pengelolaan video → M5 uji perangkat → M6 APK final.
- Satu milestone dikerjakan sebagai rangkaian koheren; jangan membuat micro-task buatan.
- M1 selesai. Fokus aktif adalah M2 Task 1 Free/Gift Small.

## 2. Arsitektur
- Satu queue dan satu consumer produksi saat M3/M4 diaktifkan.
- Satu mesin cetak, satu controller/timebase/Ticker, satu Canvas renderer, satu player/decoder video, dan satu audio manager.
- Semua profil kartu memakai mesin yang sama. Perbedaan perilaku disediakan oleh data/profil, bukan mesin paralel.
- Default implementasi adalah Canvas 2D dan raster siap gambar. Jangan decode, komposisi ulang artwork, atau membuat bitmap besar pada setiap frame.
- Optimasi harus menjaga kualitas gambar dan realisme gerak. Klaim performa memerlukan pengukuran APK di perangkat sasaran.

## 3. Tampilan, artwork, dan mekanisme
- Tampilan aplikasi mengikuti referensi aplikasi lama; jangan mengganti susunan layar atau kontrol tanpa alasan dan persetujuan.
- Latar resmi 1536×1536 tidak diubah pada posisi awal. Layout Free/Small T1–T6 V3 diterima.
- Pasangan template gift: Small `02_small_rose`/`03_small_ribbon`; Large `04_large_spotlight`/`05_large_comet`; Very Large `06_very_large_emerald`/`07_very_large_diamond`; Super `08_super_ruby_crown`/`09_super_ruby_flourish`. Free memakai `01_free_classic`.
- Untuk setiap kartu gift berbayar, pilih salah satu dari dua template dengan peluang seimbang sekali saat kartu dibuat; simpan ID-nya. Pengulangan template sama diperbolehkan.
- `04_large_spotlight` memakai artboard 1640×1500, footer 390 px, baseline Follow 1436 px, serta Gratitude minimum 96 px. Jangan menimpa nilai ini dengan metadata arsip yang lama.
- Geometri mekanik, anchor, sambungan crossbar, slider, printhead, dan standby v2 sudah disetujui. Detail tunggal ada di peta mekanik v2; jangan mengubahnya.
- Lampu mati saat standby/perjalanan non-cetak dan menyala pada sapuan cetak.

## 4. Gerakan M2
- Pengguna meminta tiga profil gerak: Task 1 Free/Gift Small, Task 2 Gift Large+, dan Task 3 Dedication. Ketiganya berbagi mesin dan timeline.
- Task 1: satu event menyelesaikan satu kartu penuh (foto+ornamen → nama/username → bingkai). Foto/ornamen memakai lima sapuan zig-zag turun bergantian kiri-ke-kanan dan kanan-ke-kiri; semua lima sapuan mencetak.
- Nama bergerak kiri-ke-kanan dengan karakter sedikit tersendat seperti menulis. Bingkai ditelusuri berurutan dari kiri atas, kanan atas, kanan bawah, kiri bawah, kembali ke kiri atas; tanpa berhenti di sudut.
- Return ke standby dilakukan setelah satu lembar penuh, sebelum feed. Return dan feed berurutan, tidak overlap.
- Urutan slot kartu diacak sekali per lembar dan setiap slot aktif dipakai tepat satu kali. Jangan mengganti urutan ini dengan slot terdekat.
- Tidak ada feed di antara kartu. Setelah seluruh slot pada lembar penuh, feed tepat satu kali. Kertas dan kartu yang sudah dicetak bergerak bersama menuju curl. Kartu berhenti di dalam area oranye muka curl dan tidak melewati batas atas.
- Titik lintasan, bentuk gerak mikro, kurva sudut, profil return, teknik feed/curl, serta parameter waktu/kecepatan hanya ditetapkan melalui rancangan Task 1 yang disetujui. Jangan menyalin angka dari video atau GIF/studi mekanisme.
- Detail operasional lengkap dan status yang belum disepakati ada di `M2_MOTION_DESIGN.md`.

## 5. Kertas dan curl
- Aturan lama bahwa kertas/curl selalu statis telah digantikan. Latar awal tetap sama, tetapi saat feed kertas dan seluruh kartu yang menempel harus bergerak bersama.
- Lingkungan printer, meja, dan rel tetap diam.
- Peta pengguna menandai transisi lengkung sekitar Y=1220–1300 dan muka curl sekitar Y=1300–1436 pada kanvas 1536×1536. Ini batas visual 2D, bukan ukuran fisik 3D.

## 6. Gift, coin, dan antrean
- Threshold bawaan berdasarkan harga satu Gift individual: Small 1–49; Large 50–299; Very Large 300–499; Super 500+ Coins. Pengguna dapat mengubah batas melalui Pengaturan.
- Harga satuan menentukan tier dan prioritas; jumlah combo tidak menaikkan harga satu gift.
- Harga Coins Indonesia hanya diterima jika giftId sama dan harga positif pada katalog regional cocok persis dengan nilai event per-unit. Region lain fail-closed; `panelPriceVerified=false`.
- Urutan antrean: Gift berbayar dengan harga satuan tertinggi lebih dahulu; FIFO untuk harga sama; Free setelah seluruh Gift berbayar yang menunggu. Job aktif harus selesai dan tidak boleh dipotong.
- Satu queue terbatas: kapasitas total 1.000, maksimal Free 800, cadangan Gift 200. Saat penuh, job baru ditolak; jangan retry otomatis atau menghilangkan job diam-diam.
- Join, Follow, Share, dan Comment: paling banyak satu klaim per viewer/kategori/sesi LIVE. Like: satu job setiap 100 total Like, termasuk semua milestone yang terlewati.
- Lima sakelar Free independen (Join, Follow, Share, Comment, Like), default OFF. Saat OFF, klaim/progres tetap dikonsumsi tetapi tidak membuat job dan tidak dicetak retroaktif ketika dinyalakan.
- Data identitas penonton mentah dan teks komentar tidak boleh keluar dari adapter; gunakan pseudonim yang telah ditetapkan, jangan menyebutnya anonimisasi.

## 7. Keselamatan LIVE
- Konektor aktif pertama adalah PirateTok 0.2.1 di dalam adapter. Mesin, queue, PrintJob, dan UI hanya memakai model internal.
- `commonMsgIdVerified=false` wajib dipertahankan sampai replay/stabilitas identitas pesan terbukti dan perubahan gate disetujui secara terpisah.
- Selama gate false, Gift LIVE produksi tidak membuat PrintJob dan auto-print tetap nonaktif. Keberhasilan koneksi LIVE saja tidak cukup untuk membuka gate.
- `groupId`, `orderId`, timestamp, pengirim, atau harga tidak boleh dijadikan fallback ID pesan tanpa bukti.

## 8. Video dan audio
- Video pendamping adalah file milik pengguna yang diimpor dan disimpan lokal melalui Pengaturan M4; bukan video permanen bawaan aplikasi.
- Satu player/decoder aktif. Video default berjalan saat idle/Free; video tier Gift berubah hanya ketika job Gift benar-benar aktif. Audio bawaan video dibisukan.
- Profil impor yang disetujui: MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, target sekitar 2 Mbps; AAC-LC opsional. File non-16:9 memakai contain/letterbox; tidak ada transcode otomatis.
- Suara printer harus natural dan sinkron dengan timeline. Belum ada aset efek suara final; rekaman LIVE bukan sumber efek suara. Satu audio manager tetap digunakan.

## 9. Validasi dan penggunaan Actions
- Periksa source, import, dependensi, tes, konfigurasi, dan workflow sebelum menjalankan Actions. Gabungkan tes yang saling terkait dalam satu batch dan satu run yang siap.
- Jangan gunakan Actions untuk perubahan dokumentasi-only, eksperimen kecil, atau menemukan kesalahan yang dapat dicegah lewat audit.
- Setiap run implementasi/perbaikan/validasi gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama. PNG juga wajib pada run yang sama bila visual ikut dinilai.
- Jangan menyebut hasil tes, APK, atau performa berhasil tanpa memeriksa hasil/artifact sebenarnya.

## 10. Keputusan ditolak atau digantikan
- Peta mekanik v1 salah pada titik sambungan crossbar-slider; gunakan v2 saja.
- Nilai dalam `motion_study_only`, GIF mekanisme, atau eksperimen gerak lama bukan parameter runtime.
- Asumsi bahwa kertas dan curl selalu menjadi gambar statis telah digantikan oleh feed kertas/kartu menuju curl.
- Jangan menghidupkan kembali Run #156 atau pendekatan yang telah ditolak; jangan mengulang eksperimen yang sama tanpa alasan teknis baru.
- Jangan memakai source, run, atau APK eksperimen dari akun/repository lama sebagai dasar lintasan gerak runtime.

## Cara memperbarui
Tambahkan entri hanya untuk keputusan baru yang dikonfirmasi pengguna, perubahan keputusan yang disetujui, atau penolakan yang perlu mencegah pengulangan. Jangan menyalin log Actions, audit source, atau checkpoint status ke sini; tempatkan status singkat di `CURRENT_STATE.md`.
