# PFP Printer Android

Repository ini adalah sumber utama source aplikasi PFP Printer Android. Branch aplikasi adalah `main`; empat catatan kesinambungan berada di branch `project-notes`. Milestone aktif masih **M1 — IN PROGRESS**; M2 belum dimulai.

## Status implementasi

Core Dart yang sudah tersedia:
- Model event gift internal PFP dan adapter untuk PirateTok `0.2.1`.
- Koneksi LIVE tunggal melalui `TikTokLiveConnector`, dengan enam ID transport yang tetap terpisah.
- Normalisasi Follow, Share, Like, Comment, dan Join melalui koneksi yang sama.
- Sinyal `liveEnded` yang berbeda dari disconnect/reconnect jaringan.
- Pengolah transisi combo yang tidak mengubah state sebelum penyimpanan.
- Penyimpanan SQLite transaksional untuk pesan, progress combo, dan PrintJob.
- `GiftEventCoordinator` yang memproses event satu per satu dan menerbitkan state setelah commit.
- Kontrak awal PrintJob satu unit per gift baru, ID stabil, dan pemilihan template sekali saat job dibentuk.

Fondasi LIVE sudah tersambung melalui satu alur runtime: konektor → `LiveSessionManager` → `GiftEventCoordinator` → SQLite. Katalog gift global Indonesia sudah dipakai oleh factory default. `commonMsgIdVerified` tetap `false`, sehingga PrintJob produksi dan auto-print masih ditahan. Belum ada Flutter UI, scaffold Android lengkap, SQLite Android, antrean prioritas/consumer produksi, renderer, atau APK.

## Sasaran performa

Prinsipnya adalah **metode paling ringan dan mudah dipelihara dengan kualitas visual maksimal**. Penghematan RAM/CPU tidak boleh mengorbankan detail artwork, kejernihan, ketepatan gerakan, sinkronisasi, atau kelancaran hasil cetak.

- Satu print queue, satu consumer, satu Canvas 2D renderer, satu controller/timebase, dan satu ticker.
- Siapkan raster sebelum animasi; jangan decode gambar, membaca layout, membuat bitmap besar, atau menyusun ulang artwork setiap frame.
- Gunakan ulang aset yang sudah disiapkan, batasi cache/resource, dan hentikan ticker saat scene idle.
- Satu pemutar video aktif dan satu pengelola suara sederhana; jangan memuat semua video ke memori.
- Jangan menambahkan shader, simulasi fisika, renderer/worker/queue paralel, atau package berat kecuali ada kebutuhan yang terukur.
- Jangan mengecilkan resolusi atau mengurangi detail secara membabi buta demi RAM/CPU. Klaim performa menunggu APK diuji dan diukur pada HP sasaran.

## Validasi otomatis terbaru

| GitHub Actions | SHA yang diuji | Hasil |
|---|---|---|
| [Run #22](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53020594224) | `b9c110c` | 46 tes root + 2 vendor = 48, success |
| [Run #23](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53026115199) | `41212d9` | 55 tes root + 2 vendor = 57, success |
| [Run #24](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53026738174) | `1dbb385` | 55 tes root + 8 vendor = 63, success |
| [Run #28](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53041204867) | `6ab2e2d` | 70 tes root + 8 vendor = 78, success |
| [Run #29](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53043311271) | `1aecfb5` | 71 tes root + 8 vendor = 79, success |
| [Run #30](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53045267975) | `7bdea2c` | 71 tes root + 8 vendor = 79, success; decoder ID string diperbaiki |

Run #29 memvalidasi pemetaan harga Coins Indonesia, batas region, formatter, analyzer, dan seluruh tes. Step terakhir menyinkronkan empat file M1 yang diformat pada runner ke commit `3de4a08`; lima file lain di luar cakupan sengaja tidak diubah. Tidak ada workflow formatter-only.

Tes menggunakan data lokal/fake dan SQLite FFI pada runner Linux. Hasil ini tidak membuktikan performa APK atau adapter SQLite Android.

## Pengamatan TikTok LIVE nyata

Tiga sesi publik yang menghasilkan data observasi telah dijalankan menggunakan workflow manual tanpa APK (Run #3 gagal pada validasi input sebelum koneksi, sehingga bukan sesi observasi):

| Sesi | Akun publik | Durasi aktif | Gift | Follow | Share | Like | Comment | Join |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| [Run #1](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53022745889) | `momskitchenponorogo` | 5 menit | 109 | 5 | 5 | 121 | 30 | 510 |
| [Run #2](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53028585435) | `eripras3_` | sekitar 3 menit 31 detik | 89 | 17 | 8 | 196 | 458 | 208 |
| [Run #4](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53048668480) | `abukultsum116gmail.com` | 5 menit | 123 | 13 | 18 | 290 | 50 | 429 |

Run #2 diminta berjalan 480 detik, tetapi berhenti lebih awal karena penanda LIVE berakhir diterima. Tidak ada error atau reconnect yang tercatat. Delapan penanda final combo diterima; total 85 event combo (9 pertama terlihat, 76 pembaruan, 8 final).

`commonMsgId` tersedia dan unik pada semua gift di Run #1/#2/#4 (109/109, 89/89, dan 123/123). Pada Run #4, `commonLogId` dan `giftLogId` masing-masing tersedia 123/123 dengan 90 fingerprint unik/33 pengulangan; `orderId` tidak tersedia pada 123 gift. Combo Run #4: 112 event, 33 pertama terlihat, 79 pembaruan, 33 final. Retransmisi dan reconnect nyata tidak teramati; `commonMsgIdVerified` tetap `false`.

Katalog global TikTok sekarang diambil lewat endpoint resmi `webcast/gift/list/` dengan profil browser lengkap, batas 8 MiB, dan cache lokal 24 jam. Probe terpisah pada 1 Januari 2027 menghasilkan 897 baris, 889 ID dengan harga positif yang tidak ambigu, serta 3/3 sampel event lama yang cocok berdasarkan `giftId`.

Untuk wilayah Indonesia, pemetaan `diamond_count` menjadi harga Coins didukung oleh dokumentasi teknis web-player dan katalog harga regional independen yang mencantumkan harga sama untuk tiga sampel lama: Caterpillar Chaos 149, Blow a kiss 1, dan Nusantara Coin 1. Nilai panel langsung tidak diklaim telah ditangkap dari layar pengguna; kedua tingkat bukti disimpan terpisah. Region lain tetap memerlukan bukti regionalnya sendiri.

Pengamat LIVE hanya mengumpulkan bukti. Ia tidak membuat PrintJob, membuka SQLite produksi, menjalankan antrean, atau mencetak otomatis.

## Batas dan pekerjaan berikutnya

- Jangan mengaktifkan deduplikasi permanen/auto-print sebelum semantik retransmisi `commonMsgId` cukup dibuktikan.
- Jangan mengasumsikan penggunaan ulang `groupId` setelah final; pertahankan penolakan aman sampai ada bukti.
- Harga Coins Indonesia kini dapat dipetakan dari katalog global resmi berdasarkan bukti semantik regional dan kecocokan tiga sampel lama. Harga panel langsung tetap dibedakan dari bukti pemetaan field.
- Katalog wilayah selain Indonesia tidak otomatis dianggap harga Coins.
- Belum ada reconnect nyata yang teramati. Tes reconnect pada Run #28 adalah tes tiruan.
- Uji replay/reconnect/reuse identitas ditunda sampai APK tersedia untuk pengujian integrasi/perangkat. Keputusan ini tidak membuka `commonMsgIdVerified`; gate tetap `false` dan auto-print tetap dilarang sampai bukti cukup.
- Pengguna menyetujui untuk kembali menuntaskan sisa M1. Fokus berikutnya: Free/Like dan integrasi lembar Free/Small 4/5/6; kapasitas antrean dan penanganan saat penuh; audit aset video/audio dan kunci aturan media; audit override gift; fondasi Flutter/Android minimal serta verifikasi build dasar.
- Jangan ulangi decoder, observer #1/#2/#4, atau katalog Coins. Jangan mulai M2 sebelum M1 selesai menurut SPEC. APK uji untuk penilaian visual menjadi deliverable M2.

## Workflow TikTok LIVE manual

Workflow [TikTok LIVE observer](https://github.com/yogaadiari-sys/Printer-Live/actions/workflows/tiktok-live-observer.yml) hanya berjalan saat pengguna menekan **Run workflow**. Default saat ini: username `eripras3_`, durasi 480 detik; pilihan durasi 180/300/480 detik. Gunakan hanya username akun publik yang memang sedang LIVE. Workflow tidak meminta password, cookie login, session ID, atau token pribadi.

## Sumber catatan dan aturan kerja

Sebelum bekerja, baca `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, dan `DECISION_LOG.md` dari branch `project-notes`. Untuk detail mekanisme printer, gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`, bukan peta v1.

Efisiensi GitHub Actions adalah syarat mutlak: audit seluruh source dan tes terlebih dahulu, gabungkan tes terkait dalam satu batch, lakukan preflight, lalu satu workflow gabungan pada satu SHA. Perubahan dokumentasi tidak boleh memicu workflow aplikasi.
