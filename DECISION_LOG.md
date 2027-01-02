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

## 4. Gerakan M2 — keputusan Task 1 dari percakapan pengguna

- Tiga task gerak memakai mesin/timeline yang sama; fokus aktif sekarang hanya Task 1 Free/Gift Small.
- **Satu event menyelesaikan satu kartu penuh** dengan urutan foto profil+ornamen → nama/username → bingkai. Tidak boleh berpindah ke slot lain di tengah kartu. Jangan menunggu seluruh sheet terisi untuk mulai; setelah satu kartu selesai, tunggu event berikutnya.
- Foto profil dan ornamen dicetak melalui lima sapuan turun zig-zag: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. **Kelima arah aktif mencetak dan me-reveal**; tidak ada sapuan balik kosong. Ini mengoreksi catatan lebih lama yang hanya menyebut lima sapuan ke kanan.
- Nama dicetak sesudah foto/ornamen, dari kiri ke kanan, sedikit tersendat seperti menulis; reveal mengikuti printhead dan tidak bergerak mundur acak.
- Bingkai dicetak terakhir: kiri atas → kanan atas → kanan bawah → kiri bawah → kembali kiri atas; cepat dan berkesinambungan tanpa berhenti di sudut.
- Untuk sheet 4/5/6, urutan slot diacak satu kali sebelum mencetak sheet, setiap slot digunakan tepat sekali, dan posisi fisik template tidak berubah. Contoh: 4 slot 3→2→1→4; 5 slot 4→1→5→2→3; 6 slot 5→2→6→1→4→3. Jangan menyusun ulang slot menjadi urutan terdekat.
- Kertas tidak bergerak antar-kartu. Setelah semua slot sheet penuh, printhead/rakitan kembali ke posisi standby; baru setelah itu kertas feed sekali. Return dan feed tidak overlap. Satu feed membawa sheet penuh/kartu ke curl dan menyiapkan lembar kosong berikutnya.
- Kartu harus mengikuti kontur/perspektif curl, berhenti diam dalam kotak oranye muka curl, dan tidak melewati garis atas sekitar Y=1300. Zona transisi sekitar Y=1220–1300 dan muka curl sekitar Y=1300–1436.
- Performa ringan adalah syarat mutlak tanpa mengurangi kualitas visual/ketajaman/perspektif/kelancaran. Setiap Actions run yang mengubah atau memvalidasi gerakan Task 1 wajib membuat APK debug installable dari SHA yang sama; PNG juga wajib dalam run yang sama bila visual dinilai.
- Geometri dan standby tetap mengikuti mapping v2. Video menjadi referensi visual kualitatif; angka lintasan/timing/kecepatan runtime tidak disalin.
- Titik/koordinat rinci, jarak, timing, akselerasi, micro-stutter, kurva sudut, profil return, serta algoritme deformasi/occlusion belum diputuskan. Usulan 2D Canvas dengan deformasi lokal pernah dibahas, tetapi tidak boleh dianggap persetujuan pengguna atas implementasi spesifik.

## 5. Kertas dan curl
- Aturan lama bahwa kertas/curl selalu statis telah digantikan. Latar awal tetap sama, tetapi saat feed kertas dan seluruh kartu yang menempel harus bergerak bersama.
- Lingkungan printer, meja, dan rel tetap diam.
- Peta pengguna menandai transisi lengkung sekitar Y=1220–1300 dan muka curl sekitar Y=1300–1436 pada kanvas 1536×1536. Ini batas visual 2D, bukan ukuran fisik 3D.
- **Klarifikasi visual pengguna 2 Januari 2027:** bibir curl memang boleh menutupi sebagian kartu secara progresif ketika kartu ikut menggulung dan masuk ke belakang bibir. Itu bagian dari ilusi kertas menggulung/hilang dan tidak boleh salah dikategorikan sebagai clipping yang rusak. Proporsi kartu dan kesatuan kartu-kertas tetap harus terjaga; sambungan kertas yang tampak, distorsi/efek ceper yang tidak wajar, atau occlusion yang tidak mengikuti kontur curl tetap merupakan cacat.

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
- Tahap geometri-first sebelum uji perangkat memakai validasi PNG-only; tidak membangun APK. APK dan PNG wajib dibuat bersama dari satu SHA pada run yang disiapkan untuk menilai gerakan/audio aktual di perangkat. APK diaktifkan hanya oleh commit M2 yang pesan commit-nya memuat `[device-eval]`.
- Jangan menyebut hasil tes, APK, atau performa berhasil tanpa memeriksa hasil/artifact sebenarnya.

- **Keputusan pengguna 2 Januari 2027 — urutan validasi geometri-first:** benahi lebih dahulu geometri permukaan kertas, sambungan kertas, perspektif artwork/kartu, curl, lalu mekanisme. Selama tahap ini cukup PNG diagnostik; jangan membangun APK karena belum ada gerakan yang diminta untuk dinilai. APK dibuat pada gate berikutnya ketika pengguna akan menguji gerakan aktual di perangkat.

## 10. Keputusan ditolak atau digantikan
- Peta mekanik v1 salah pada titik sambungan crossbar-slider; gunakan v2 saja.
- Nilai dalam `motion_study_only`, GIF mekanisme, atau eksperimen gerak lama bukan parameter runtime.
- Asumsi bahwa kertas dan curl selalu menjadi gambar statis telah digantikan oleh feed kertas/kartu menuju curl.
- Jangan mengulang pendekatan yang sudah ditolak atau eksperimen lama tanpa alasan teknis baru.
- Jangan memakai source, run, atau APK eksperimen dari akun/repository lama sebagai dasar lintasan gerak runtime.
- **Penolakan evaluasi Run #58 (2 Januari 2027):** pengguna melaporkan APK Run #58 gagal saat dicoba dan menolak preview PNG-nya sebagai hasil yang rusak/tidak layak. Jangan menganggap pipeline CI SUCCESS sebagai bukti APK berfungsi atau gerakan diterima; jangan menjadikan PNG Run #58 sebagai referensi visual yang disetujui. Tahap/gejala APK dan akar kerusakan visual belum diketahui, sehingga diagnosis harus menunggu penjelasan pengguna dan pemeriksaan source/artefak. Penolakan ini hanya mengenai hasil implementasi/artefak Run #58; tidak membatalkan persetujuan sebelumnya atas layout statis T1–T6, geometri mekanisme v2, anchor, atau posisi standby.

## Keputusan pengguna — prioritas Task 1 paper-first (2 Januari 2027)

- Task 1 dibagi menjadi Tahap A geometri kertas dan Tahap B gerakan mencetak.
- Tahap A wajib dikerjakan lebih dahulu: grid permukaan → pemisahan layer → mesh/koordinat material → artwork menempel pada mesh → transisi/underside curl → occlusion → PNG diagnostik → persetujuan pengguna.
- Gerakan mencetak Task 1 tidak boleh dikerjakan atau dikalibrasi sebelum seluruh Tahap A selesai dan hasil geometri benar-benar disetujui pengguna.
- Gambar grid yang diberikan pengguna dan disimpan sebagai /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp menjadi acuan visual utama. File WEBP RGB 1536×1536. Jangan menggantinya dengan model delapan penampang yang belum disetujui.
- Pengguna menduga bagian paling bawah curl mungkin perlu lebih menjorok ke dalam. Ini belum merupakan ukuran/kedalaman final; tampilkan hasil rekonstruksi dan minta penilaian visual.
- Artwork/komposisi statis Run #53 tetap dipertahankan. Jangan membuat ulang layout, foto, font, teks, ornament, frame, rasio, atau posisi kartu. Yang diperbaiki adalah pemetaan permukaan sehingga artwork Run #53 bergerak melekat pada kertas.
- Tahap A adalah PNG-only; APK tidak dibangun sampai tahap gerakan benar-benar siap dievaluasi di perangkat.
- Rincian operasional, dua tahap geometri dan kriteria penerimaan, batas teknis, dan langkah chat berikutnya menjadi isi TASK1_PAPER_GEOMETRY.md.

## Cara memperbarui
Tambahkan entri hanya untuk keputusan baru yang dikonfirmasi pengguna, perubahan keputusan yang disetujui, atau penolakan yang perlu mencegah pengulangan. Jangan menyalin log Actions, audit source, atau checkpoint status ke sini; tempatkan status singkat di `CURRENT_STATE.md`.


## Klarifikasi pengguna — geometri Task 1 diringkas menjadi dua tahap (2 Januari 2027)

- Pengguna meminta isi geometri yang sebelumnya dijabarkan sebagai A1–A7 diringkas menjadi dua tahap pengerjaan saja agar aman, tidak terlalu lama, dan tidak berlebihan.
- Tahap 1: rekonstruksi grid dan pembentukan seluruh permukaan kertas, termasuk perspektif, layer, mesh/koordinat material, sambungan, transisi, curl, dan underside.
- Tahap 2: integrasi artwork Run #53 tanpa membuat ulang, pemetaan artwork/kertas bersama, verifikasi sambungan/proporsi/curl/occlusion, dan PNG sampai pengguna menyetujui hasilnya.
- Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima pengguna.
- Rincian pemeriksaan adalah checklist internal, bukan subtask terpisah, commit kecil, atau rangkaian approval tambahan.
