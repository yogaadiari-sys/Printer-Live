# PFP Printer Android

Repository ini adalah sumber utama source aplikasi PFP Printer Android. Branch aplikasi adalah `main`; dokumentasi kesinambungan berada di branch `project-notes`. Tahap aktif adalah **M1 — IN PROGRESS**.

## Implementasi yang tersedia

Core Dart M1 saat ini mencakup:

- Model event gift internal milik PFP dan adapter tipis untuk PirateTok `0.2.1`.
- Salinan lokal PirateTok yang dipatch untuk meneruskan enam identitas transport secara terpisah: `commonMsgId`, `commonLogId`, `giftLogId`, `orderId`, `responseMessageMsgId`, dan `pushFrameLogId`.
- Kontrak `LiveConnector` yang dapat diganti, termasuk sinyal `liveEnded` terpisah dari disconnect/reconnect jaringan biasa.
- Perhitungan perubahan combo yang tidak mengubah state memori sebelum penyimpanan.
- Penyimpanan SQLite transaksional untuk pesan yang sudah diproses, kemajuan combo, dan seluruh PrintJob yang terbentuk. Jika satu penulisan job gagal, seluruh transaksi dibatalkan.
- `GiftEventCoordinator` yang memproses event secara berurutan dan hanya menerbitkan state baru setelah commit berhasil.
- Kontrak awal `PrintJob`: satu unit gift baru menghasilkan satu job dengan ID stabil; enam ID transport tetap terpisah; pilihan template tier berbayar dilakukan sekali per job dan disimpan.
- `queueSequence` SQLite untuk urutan masuk yang stabil. Ini belum menjadi antrean prioritas atau consumer produksi.
- Validasi fail-closed untuk data combo: identitas pengirim dan group harus sah, hitungan harus positif, dan penanda akhir hanya menerima nilai yang dikenal. Pencocokan harga juga menolak nilai sumber per unit nol/negatif.

PirateTok tetap hanya berada di batas adapter. Queue, mesin cetak, dan renderer kelak hanya boleh menerima model internal PFP.

## Validasi terbaru

GitHub Actions run [#16](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53014387828), pada source commit [`177cf4a81ece7e255161ba2d263c913428d1f718`](https://github.com/yogaadiari-sys/Printer-Live/commit/177cf4a81ece7e255161ba2d263c913428d1f718), selesai **success**:

- Formatter Dart: 16 file diperiksa, 0 berubah.
- Analyzer root: lulus tanpa masalah.
- Tes root: **34 lulus**.
- Analyzer package PirateTok: lulus tanpa masalah.
- Tes package PirateTok: **2 lulus**.
- Total: **36 tes lulus**.

Batch ini menambahkan delapan tes aman: pemrosesan event bersamaan menurut urutan masuk, isolasi data antar-room saat room berakhir, retry dengan coordinator yang sama, round-trip enam ID transport dan `queueSequence`, pemetaan Very Large/Super beserta dedication, serta input identitas/combo dan harga yang tidak valid. Tes lama yang sudah tercakup tidak dibuat ulang.

Tes tersebut menggunakan data lokal/fake dan SQLite FFI pada runner Linux. Hasilnya membuktikan logika serta transaksi pada lingkungan tes tersebut, bukan sesi TikTok LIVE nyata atau SQLite Android pada perangkat.

## Batas yang belum selesai

- `commonMsgIdVerified` harus tetap `false` sampai payload TikTok LIVE nyata membuktikan `common.msgId` tersedia, berbeda pada update combo sah, dan stabil saat retransmisi.
- Harga Coins belum diverifikasi per `giftId`. Katalog harga default masih kosong; `diamondCount` tidak otomatis dianggap harga Coins. Job tanpa harga yang terbukti berstatus `awaitingCoinPrice`.
- Perilaku reuse `groupId` setelah combo final masih ditahan secara fail-closed sampai bukti LIVE tersedia.
- Tes database saat ini memakai `sqflite_common_ffi`; adapter SQLite Android belum dibuat/diuji.
- Belum ada Flutter UI, scaffold Android, PrintJob Free/Like, antrean produksi berbasis prioritas, batas antrean, dispatch, consumer, APK baru, maupun auto-print.
- Keputusan video/audio, pemeriksaan hak publikasi aset, dan gerbang lain M1 masih perlu diselesaikan.

Jangan menganggap core ini siap auto-print dan jangan mulai M2 sebelum gerbang M1 terpenuhi atau penundaan disetujui secara eksplisit.

## Aturan kelanjutan dan GitHub Actions

Sebelum bekerja, baca langsung dari branch `project-notes`: `START_HERE.md`, `CURRENT_STATE.md`, bagian `SPEC.md` yang relevan, dan `DECISION_LOG.md`. Untuk mekanisme printer, baca `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`; jangan gunakan peta v1.

Efisiensi GitHub Actions adalah syarat wajib:

1. Inventarisasikan tes yang telah lulus, belum diuji, gagal, dan memerlukan LIVE/perangkat sebelum merencanakan run.
2. Jangan mengulang tes yang telah lulus pada source terkait yang tidak berubah.
3. Kumpulkan semua tes otomatis yang benar-benar belum tercakup ke dalam satu batch source/test yang koheren.
4. Selesaikan pemeriksaan format, source, import/path, dependency, konfigurasi, workflow, dan preflight sebelum satu run validasi gabungan pada satu SHA yang diperiksa.
5. Jangan membuat run untuk dokumentasi, satu tes kecil, debugging bertahap, formatter interaktif, atau percobaan paralel.
6. Bila run gagal, kumpulkan semua penyebab yang benar-benar ditemukan dan seluruh perbaikan/regresi terkait sebelum validasi gabungan berikutnya. Jangan menebak penyebab suspend akun sebelumnya.

Workflow `.github/workflows/dart-core-validation.yml` hanya terpicu untuk perubahan source/paket/workflow pada path yang ditentukan; perubahan README/dokumentasi tidak menjalankan validasi aplikasi. Workflow ini tidak membangun APK.


## Pengujian TikTok LIVE manual (tanpa APK)

Workflow **TikTok LIVE observer (manual)** tersedia pada tab Actions dan hanya berjalan melalui tombol **Run workflow**. Masukkan username akun publik yang sedang LIVE dan pilih durasi 180, 300, atau 480 detik. Workflow ini tidak meminta password, cookie, session ID, atau token pribadi.

Pengamat memakai satu koneksi PirateTok/PFP yang sama untuk menerima gift dan aktivitas Free: Follow, Share, Like, Comment, serta Join. Tidak membuat PrintJob, tidak membuka database SQLite, dan tidak mengaktifkan auto-print.

Log memakai fingerprint SHA-256 bersalt acak per sesi untuk perbandingan identitas sementara. Log dan ringkasan tidak mencetak ID mentah, username, nama tampilan, isi komentar, atau payload mentah. Nilai gift mentah tetap dipisahkan dari Coins.

Katalog publik `webcast/gift/list/` hanya dicoba tanpa signing dan tanpa cookie. Hasil yang cocok pada `giftId` dan field `diamond_count` hanya menunjukkan kecocokan sumber-katalog; harga Coins masih perlu dicocokkan dengan panel TikTok. Jika endpoint menolak/ kosong, alat melaporkan tidak tersedia dan tidak memakai signing service.

Workflow ini belum dijalankan pada LIVE nyata. Pengujian tersebut baru dapat dilakukan ketika username publik yang sedang LIVE diberikan. 
