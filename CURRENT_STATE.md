# CURRENT_STATE — PFP Printer Android

> Snapshot kesinambungan per 1 Januari 2027. Periksa ulang branch dan HEAD langsung di GitHub sebelum bekerja. Dokumen ini adalah status aktif; riwayat keputusan penting berada di DECISION_LOG.md.

## Status utama

**Milestone aktif: M1 — kunci kebutuhan dan siapkan fondasi aplikasi. M1 masih IN PROGRESS. M2 belum dimulai.**

Batch terakhir menambahkan fondasi pemrosesan Free/Like dan logika segmentasi lembar Free/Small. Source dan tes lulus GitHub Actions run #35. Namun, keduanya belum terhubung ke satu PrintJob yang persisten, antrean produksi, consumer, renderer, atau mekanisme printer. Jangan menyebut Free/Like sudah mencetak otomatis atau integrasi produksi telah selesai.

## Repository dan checkpoint terverifikasi

- Repository resmi: yogaadiari-sys/Printer-Live; tetap public.
- Branch aplikasi: main.
- HEAD main saat snapshot ini ditulis: 5e508007408da4aeda2b1dfc5a72365738b346fc. Commit ini hanya memperbarui README dokumentasi; tidak mengubah source, tes, dependency, atau workflow.
- Source/test terakhir yang tervalidasi berada pada tree setelah sinkronisasi formatter commit af13b0462e5562a84228e46080f43799e838bbc9. Commit tersebut adalah sinkronisasi formatter otomatis pada empat file dengan parent c2a7e38cdc5ad3aa17c5e54f62239a03502c47e0.
- Commit kode/tes yang diuji pada Actions run #35: c2a7e38cdc5ad3aa17c5e54f62239a03502c47e0. Run #35 menguji kode/tes tersebut, lalu step formatter otomatis menghasilkan af13b04.
- Branch catatan: project-notes. Periksa HEAD aktual lagi saat chat baru dimulai.
- Workflow validasi: .github/workflows/dart-core-validation.yml.
- Actions run #35: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53056876702 — SUCCESS, 86 tes root + 8 tes paket PirateTok = 94 tes.
- Format, verifikasi format, analyzer root, tes root, analyzer vendor, tes vendor, dan sinkronisasi formatter semuanya lulus.
- Run #31–#34 merupakan percobaan validasi selama perbaikan bertahap dan gagal pada analyzer/tes. Akar masalah yang ditemukan sudah diperbaiki dan run #35 lulus. Jangan mengulang percobaan lama atau tes yang sama tanpa perubahan source yang relevan.
- Tidak ada APK atau artifact aplikasi yang dihasilkan.

## Implementasi yang sekarang ada di main

### Konektor LIVE dan gift
- Satu TikTokLiveConnector memakai PirateTok 0.2.1 melalui adapter internal.
- Satu LiveSessionManager memiliki satu konektor, satu SqliteGiftEventStore, dan satu GiftEventCoordinator.
- Event gift memakai model internal NormalizedGiftEvent. Follow, Share, Like, Comment, dan Join memakai NormalizedLiveActivityEvent.
- Enam ID transport gift tetap terpisah: commonMsgId, commonLogId, giftLogId, orderId, responseMessageMsgId, dan pushFrameLogId.
- Sinyal liveEnded dipisahkan dari disconnect/reconnect biasa. State room hanya dibersihkan setelah sinyal LIVE berakhir yang eksplisit; disconnect biasa tidak membersihkan state.
- GiftEventCoordinator memproses gift berurutan. commitEvent menyimpan identitas pesan, progress combo, dan PrintJob gift secara atomik bila event lolos gerbang identitas.
- Harga Coins Indonesia sudah memakai katalog global TikTok, profil request yang diuji, parser fail-safe, batas streaming, timeout, dan cache 24 jam. Semantik diamond_count sebagai harga viewer Coins didukung bukti regional; kecocokan giftId dan nilai event per-unit tetap diwajibkan. Jangan menganggap harga region lain terverifikasi.
- commonMsgIdVerified tetap false. Event gift LIVE belum boleh membuat PrintJob produksi, dan auto-print dilarang sampai gerbang ini benar-benar dibuktikan. Jangan memakai groupId, orderId, waktu, pengirim, username, atau harga sebagai fallback ID pesan.

### Free Event dan Like
Source utama: lib/src/live/free_event_processor.dart, normalized_live_activity_event.dart, piratetok_live_activity_payload_adapter.dart, gift_event_store.dart, dan live_session_manager.dart.

Aturan yang telah dikonfirmasi pengguna:
- Join, Follow, Share, dan Comment masing-masing hanya memberi paling banyak satu klaim cetak per penonton per kategori dalam satu sesi LIVE.
- Penonton yang sama boleh mendapat klaim terpisah dari kategori event lain pada sesi yang sama.
- Like dihitung dari total Like sesi, bukan jumlah count pada satu push event. Satu permintaan muncul pada setiap total 100 Like: 100, 200, 300, dan seterusnya. Jika total melonjak melewati beberapa batas, semua milestone yang dilewati dibentuk satu kali.
- Identitas penonton tidak boleh diteruskan sebagai ID mentah, username, atau nama tampilan.

Implementasi core saat ini:
- Adapter menghitung viewerSessionHash dari SHA-256 atas roomId dan viewer ID. Nilai ID mentah dibuang setelah adapter. Hash ini pseudonim untuk deduplikasi, bukan anonimisasi kriptografis; jangan mengklaim data tersebut mustahil ditebak atau dipulihkan.
- SQLite schema version 3 menambahkan free_event_settings, free_event_claims, dan like_session_progress. Kunci klaim adalah room + jenis event + viewerSessionHash. Progress Like menyimpan total tertinggi per room.
- LiveSessionManager berlangganan activityEvents dan memproses event melalui jalur berurutan. Hasil diterbitkan melalui stream freeActivityResults.
- FreePrintRequest memiliki ID stabil dan memakai template tetap 01_free_classic.
- FreePrintRequest belum menjadi PrintJob dan belum ditulis ke tabel print_jobs. Hasil saat ini diterbitkan melalui stream, bukan outbox/job persisten. Crash setelah klaim/progress disimpan tetapi sebelum pemroses lanjutan menerima hasil berpotensi menyebabkan permintaan hilang.
- Klaim dan progress Like dibersihkan setelah sinyal liveEnded eksplisit. Pengaturan master tetap disimpan.

Dua perilaku saat OFF perlu dianggap sebagai perilaku kode saat ini, bukan keputusan produk yang sudah dikonfirmasi:
1. Pengaturan Free saat ini berupa satu master switch global, default OFF. Belum ada UI Pengaturan. Pengguna belum memastikan apakah toggle harus satu global atau terpisah untuk Join/Follow/Share/Comment/Like.
2. Ketika master switch OFF, klaim Join/Follow/Share/Comment tetap dicatat dan total Like tetap diperbarui, tetapi permintaan cetak tidak dibuat. Event yang lewat saat OFF tidak dicetak ulang ketika switch dinyalakan. Konfirmasi perilaku ini sebelum menganggapnya final untuk produksi.

### Segmentasi lembar Free/Small
Source utama: lib/src/live/free_small_sheet_segmenter.dart.

Aturan yang telah dikonfirmasi pengguna:
- T1/T2 menampung 4 kartu; T3/T4 menampung 5 kartu; T5/T6 menampung 6 kartu.
- Kartu yang tersedia langsung ditempatkan; tidak perlu menunggu semua slot penuh. Jika tiga kartu tersedia pada lembar 4-slot, lembar tetap terbuka dengan satu slot tersisa. Permintaan berikutnya dapat mengisi slot keempat.
- Saat seluruh slot terisi, lembar ditutup/digulung.
- Jika Gift Large, Very Large, atau Super datang ketika ada lembar Free/Small yang belum penuh, lembar parsial diakhiri dan gift besar dicetak pada lembar tersendiri.
- LIVE berakhir menutup lembar Free/Small yang masih terbuka.

Status implementasi:
- Segmenter logis dan tes T1–T6 sudah ada.
- Pemilihan template spesifik disuntikkan melalui callback chooseTemplate. Kebijakan memilih T1 vs T2, T3 vs T4, dan T5 vs T6 belum ditetapkan di kode.
- Segmenter belum terhubung ke PrintJob, antrean persisten, renderer, mekanisme penggulung kertas, atau printer fisik.
- Geometri, ukuran, gap, dan susunan artwork T1–T6 yang sudah disetujui tidak boleh diubah.

## Status antrean dan PrintJob

- PrintJob yang ada masih berorientasi gift dan memiliki field gift wajib seperti giftId, giftName, commonMsgId, individualCoinPrice, tier, profile, dan unitOrdinal.
- Satu unit gift baru menghasilkan satu PrintJob; combo memakai delta unit baru, bukan total kumulatif. Template gift berbayar dipilih 50:50 satu kali per kartu dan disimpan pada job.
- Tabel print_jobs menyimpan PrintJob gift dengan queueSequence AUTOINCREMENT. getPrintJobs membaca sequence ASC; ini hanya urutan masuk, bukan scheduler prioritas.
- Belum ada satu model PrintJob yang mencakup gift dan Free secara terpadu. FreePrintRequest belum dipersistenkan sebagai job.
- Belum ada dispatcher/scheduler antrean produksi, consumer, status transisi runtime, atau kontrol printer.
- Satu queue dan satu consumer tetap merupakan arsitektur wajib. Jangan membuat antrean Free terpisah.
- Aturan prioritas yang telah diterima: gift berbayar berdasarkan harga satuan tertinggi lebih dahulu; Free berada setelah semua gift berbayar yang masih menunggu; FIFO untuk harga satuan sama; job aktif diselesaikan dan tidak dipotong.
- Maksimum kapasitas antrean dan perilaku saat penuh belum ditetapkan. Jangan memilih angka, menolak, membatalkan, atau membuang job secara diam-diam. Ini memerlukan keputusan pengguna sebelum kebijakan produksi dibuat.

## GiftTierOverrides

- Audit simbol APK lama menemukan nama seperti GiftTierThresholds, GiftTierOverrides, dan GiftTierResolution.
- Nilai override, daftar pengecualian, dan pemetaan konfigurasi lama tidak dapat dipulihkan dari APK yang tersedia. Tidak ada daftar override yang sah untuk diimplementasikan.
- Threshold bawaan yang disetujui tetap Small 1–49, Large 50–299, Very Large 300–499, Super 500+.
- Jangan mengarang override atau mengubah threshold berdasarkan dugaan. Audit ini sudah dilakukan sampai batas bukti yang tersedia.

## Aset dan keputusan visual yang sudah disetujui

- Latar statis resmi: PFP_Printer_Static_Background_With_Paper.png, 1536×1536; kertas dan curl menyatu dengan latar dan tetap statis.
- Aset mekanik dinamis v4: crossbar, slider kiri, slider kanan, dan printhead. Gunakan MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json; jangan memakai peta v1.
- Posisi standby: printhead di tengah atas crossbar; lampu bawah printhead mati saat standby dan hanya menyala selama proses cetak.
- Free/Small T1–T6 revisi v3 telah disetujui pengguna. Large+ dan Dedication v2 juga disetujui. README_Pemetaan_Layout_Disetujui.txt dan konfirmasi pengguna adalah rujukan persetujuan; metadata draft yang bertentangan tidak membatalkan persetujuan pengguna.
- Jangan mengubah geometri, ukuran, gap, atau urutan layout yang telah disetujui tanpa instruksi baru.
- Pasangan template gift dan dedication tercantum dalam SPEC bagian 13.3.
- Screenshot referensi tampilan lama: header aplikasi, area printer dominan, video 16:9 di bawahnya, kontrol bawah. Area visual printer adalah 50% tinggi area konten APK, bukan 50% lebarnya.
- Video yang tersedia di Library adalah video referensi mekanisme. Belum ada video pendamping aplikasi dan efek suara printer yang dikonfirmasi sebagai aset runtime. Jangan menyamakan video mekanisme dengan video default pendamping.

## Hal yang belum tersedia atau belum diuji

- Belum ada Flutter UI, project scaffold Android, adapter SQLite Android, APK, renderer Canvas 2D, animasi, video player, atau audio engine.
- Repository masih berupa paket Dart core. Tidak ditemukan android/, lib/main.dart, atau kerangka aplikasi Flutter pada HEAD yang diperiksa.
- SQLite dites dengan sqflite_common_ffi di runner Linux; belum diuji pada SQLite Android atau setelah force-stop.
- Tidak ada pengukuran RAM, CPU, frame drop, atau kualitas cetak di HP sasaran.
- commonMsgIdVerified tetap false; replay/retransmisi, reuse groupId sesudah final, dan reconnect nyata belum dibuktikan. Pengguna telah memilih menunda observasi LIVE mandiri tambahan sampai APK tersedia. Jangan mengulang observer #1/#2/#4 atau probe katalog Coins tanpa temuan/keperluan baru.
- Tidak ada PrintJob Free produksi, consumer antrean, auto-print, atau APK.

## Roadmap resmi

Roadmap pengguna: M1 → M2 → M3 → M4 → M5 → M6.

| Tahap | Fokus | Status |
|---|---|---|
| M1 | Kunci aturan, aset, event, harga, kontrak job, kebutuhan media, dan fondasi Flutter/Android | IN PROGRESS |
| M2 | Satu mesin cetak Canvas 2D, mekanisme visual, video/audio dasar, APK uji untuk penilaian pengguna | Belum dimulai |
| M3 | Satu antrean produksi, satu consumer, prioritas gift, status job, penanganan penuh/gagal | Menunggu M1 dan M2 |
| M4 | Hubungkan LIVE, antrean, video, dan Pengaturan | Menunggu M1–M3 |
| M5 | Uji seluruh aplikasi pada perangkat sasaran | Menunggu M4 |
| M6 | APK final | Menunggu M5 |

## Langkah berikutnya yang direkomendasikan

**Lanjutkan M1 dengan mengintegrasikan permintaan Free/Like dan segmentasi lembar ke satu kontrak job/penyimpanan yang sama dengan gift, tanpa membuat queue kedua atau consumer paralel.** Sebelum perubahan kode, selesaikan keputusan material yang belum dikunci:
1. Apakah Pengaturan Free harus satu master switch atau toggle terpisah per kategori?
2. Apakah event yang datang saat Free OFF harus tetap mengonsumsi klaim dan memperbarui progress Like seperti perilaku kode sekarang, atau harus dijeda?
3. Tetapkan kapasitas maksimum antrean dan kebijakan saat penuh. Jangan mengarang angka.
4. Tetapkan cara memilih layout yang disetujui pada tiap kapasitas: T1/T2, T3/T4, T5/T6, berdasarkan data layout dan kebutuhan kartu yang benar-benar tersedia.

Setelah keputusan yang terdampak jelas, kerjakan satu batch terpadu:
- Bentuk satu model job yang dapat mewakili gift dan Free, dengan field khusus masing-masing yang tervalidasi.
- Persistensikan klaim/progress dan Free job secara atomik agar aplikasi yang berhenti di tengah proses tidak kehilangan permintaan.
- Tempatkan Free dan Small pada segmenter T1–T6, serta Large+ sebagai lembar tersendiri.
- Pertahankan satu tabel/queue, aturan prioritas, ID stabil, dan gate commonMsgIdVerified=false.
- Tambahkan migrasi dan tes regresi seluruh jalur yang berubah.
- Audit/preflight semua source dan tes sebelum satu workflow gabungan.

Jangan membuat scheduler/consumer produksi sebelum batas M3, dan jangan mulai renderer/animasi M2 sebelum sisa M1 serta bentuk PrintJob disepakati. Sesudah core job stabil, tuntaskan keputusan aset video/audio dan fondasi Flutter/Android paling dasar untuk menyelesaikan M1.

## Aturan wajib GitHub Actions

- Inventarisasikan tes lulus/gagal/belum diuji sebelum setiap run. Jangan ulangi tes untuk source yang tidak berubah.
- Selesaikan audit source, dependency, import/path, format, dan tes secara lokal bila tersedia.
- Gabungkan seluruh tes terkait ke satu batch; satu batch siap = satu workflow validasi gabungan pada satu SHA.
- Jangan membuat run per perubahan kecil, run paralel, formatter-only, diagnostik, atau untuk dokumentasi.
- Jika gagal, baca seluruh log dan perbaiki seluruh akar masalah yang diketahui sebelum satu validasi gabungan berikutnya.
- Branch project-notes dan perubahan README dokumentasi tidak boleh memicu workflow aplikasi.
- Jangan pernah mengklaim APK/test selesai bila artifact atau hasil aktual belum diperiksa.
