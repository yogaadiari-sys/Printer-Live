# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android. Source aplikasi berada pada branch main; catatan kesinambungan dan spesifikasi berada pada branch project-notes.

**Status: M1 — IN PROGRESS. M2 belum dimulai.**

## Core yang sudah tersedia

- Satu konektor TikTok LIVE PirateTok 0.2.1 melalui adapter internal PFP.
- Normalisasi event Gift, Follow, Share, Like, Comment, dan Join.
- Satu LiveSessionManager, satu store SQLite, dan satu GiftEventCoordinator.
- Transaksi SQLite untuk event gift, combo, dan PrintJob gift bila gerbang identitas mengizinkan.
- Katalog global harga viewer Coins TikTok Indonesia dengan parser fail-safe dan cache 24 jam.
- Fondasi klaim Free per penonton/per kategori, milestone Like setiap 100 total Like, satu master setting Free di database, serta hasil FreePrintRequest.
- Logika segmentasi lembar Free/Small T1–T6 untuk kapasitas 4/5/6 dan Large+ standalone.

**Batas penting:** FreePrintRequest belum menjadi PrintJob persisten atau masuk tabel print_jobs. Segmenter belum tersambung ke PrintJob/queue/printer. PrintJob saat ini masih gift-only. Belum ada scheduler/consumer antrean produksi, Flutter UI, scaffold Android, renderer, video/audio engine, APK, atau auto-print. commonMsgIdVerified tetap false dan wajib dipertahankan.

## Validasi otomatis terbaru

[GitHub Actions run #35](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53056876702) pada commit kode/tes c2a7e38cdc5ad3aa17c5e54f62239a03502c47e0 berhasil:
- 86 tes root lulus.
- 8 tes paket PirateTok lulus.
- Format, analyzer root, analyzer vendor, dan kedua test suite lulus.

Workflow menyinkronkan formatter ke HEAD main af13b0462e5562a84228e46080f43799e838bbc9. Commit formatter tersebut tidak memicu workflow kedua.

## Keputusan yang harus tetap dijaga

- Satu print queue dan satu consumer; jangan membuat queue Free terpisah.
- Prioritas gift berbayar memakai harga satu gift individual tertinggi; FIFO untuk harga sama; Free berada setelah semua gift berbayar yang masih menunggu; job aktif tidak dipotong.
- Join/Follow/Share/Comment maksimal satu klaim per viewer per kategori per sesi LIVE.
- Like menghasilkan satu milestone pada setiap 100 total Like sesi.
- Free/Small T1/T2 kapasitas 4, T3/T4 kapasitas 5, T5/T6 kapasitas 6. Lembar parsial tetap terbuka; Large+ mengakhiri lembar parsial dan berdiri sendiri.
- Layout Free/Small v3, Large+/Dedication v2, latar statis resmi, serta mekanisme v4 telah disetujui. Jangan mengubah geometri tanpa instruksi.
- commonMsgIdVerified=false; jangan gunakan groupId/orderId/waktu/pengirim/harga sebagai fallback ID pesan.
- Efisiensi GitHub Actions adalah syarat mutlak: audit dan gabungkan tes dalam satu batch sebelum satu workflow gabungan.

## Belum dikunci sebelum integrasi berikutnya

- Apakah setting Free satu master toggle atau toggle per kategori.
- Apakah klaim/progress tetap dikonsumsi ketika Free OFF. Kode saat ini tetap mencatat klaim dan memperbarui total Like tetapi tidak mengeluarkan request; perilaku ini belum dikonfirmasi sebagai keputusan produk.
- Kapasitas maksimum antrean dan kebijakan saat penuh.
- Cara memilih T1/T2, T3/T4, dan T5/T6 dalam kapasitas yang sama.
- Nilai GiftTierOverrides lama tidak dapat dipulihkan; jangan mengarang daftar override.
- Video pendamping dan audio printer belum memiliki aset runtime yang dikonfirmasi; video yang tersedia adalah referensi mekanisme.

## Langkah berikutnya

Lanjutkan M1 dengan satu kontrak job persisten yang dapat mewakili Gift dan Free/Like, memakai satu tabel/queue, serta menghubungkan segmentasi Free/Small tanpa membuat consumer kedua. Simpan klaim/progress dan Free job secara atomik agar request tidak hilang saat aplikasi berhenti. Sebelum implementasi, selesaikan keputusan yang belum dikunci di CURRENT_STATE.md. Jangan membuat scheduler/consumer sebelum batas M3, dan jangan mulai M2 sebelum sisa M1 dan bentuk PrintJob cukup jelas.

## Catatan kesinambungan

Sebelum bekerja, baca START_HERE.md, CURRENT_STATE.md, bagian relevan SPEC.md, dan DECISION_LOG.md dari branch project-notes. CURRENT_STATE.md adalah satu-satunya snapshot status terkini; jangan memakai daftar pekerjaan pada bagian historis DECISION_LOG sebagai status terbaru.
