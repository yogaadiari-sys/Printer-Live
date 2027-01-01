# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: \`main\`
- Branch implementasi M2: \`m2/engine-player-foundation-20270101\`
- Branch dokumentasi: \`project-notes\`
- Status: **M1 SELESAI; M2 AKTIF di branch terpisah dan belum digabung ke main.**

## Status repository — 2 Januari 2027

- \`main\` tetap berisi baseline source aplikasi M1. Pekerjaan Task 1 di sini tidak mengubah source M1.
- Implementasi M2 berada di branch \`m2/engine-player-foundation-20270101\`. Branch itu adalah source uji; jangan menganggapnya sudah menjadi release atau sudah tergabung ke \`main\`.
- \`project-notes\` adalah sumber status dan keputusan proyek. Setiap chat wajib membaca \`START_HERE.md\`, \`CURRENT_STATE.md\`, bagian relevan \`SPEC.md\`, \`DECISION_LOG.md\`, dan dokumen motion/mekanisme yang relevan, lalu memeriksa HEAD aktual.
- Fondasi M2 yang sudah ada: bundle 32 aset runtime, \`PrinterStage\` Canvas, satu \`PrintTimeline\`/Ticker, \`SyntheticPrintJob\`, \`PrinterEngineCanvas\` dengan satu controller/timebase/Ticker, komposer \`PrinterArtworkComposer\`, satu bridge Media3 ExoPlayer, satu audio manager, font Roboto Variable dan Roboto Serif Variable, beserta tes terkait.
- Komposer menyiapkan raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Run #53 sebelumnya merender 15 preview adegan statis printer+kertas berukuran 1536×1624 dan satu contact sheet 1536×2707. Preview berisi data contoh yang ditandai, bukan data LIVE.
- **Actions Run #53** (ID \`53171363760\`, SHA pemicu \`1c76e81c3cde6fbad6103f2888f7cfb4f9922516\`) selesai SUCCESS: formatter, Flutter analyzer, dan seluruh **23 tes Flutter lulus**. Artifact tersebut berasal dari source lama; hasil Run #53 tidak memvalidasi implementasi Task 1 yang baru.
- Artifact visual Run #53: \`pfp-m2-visual-previews-53\`, artifact ID \`18413843545\`. [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).
- **Komposisi statis Run #53 telah DITERIMA pengguna pada 2 Januari 2027.** Persetujuan itu berlaku untuk komposisi statis, bukan gerakan, audio, atau performa perangkat.
- **Status Task 1 sekarang: implementasi awal sudah dikompilasi dan divalidasi pada Run #57, tetapi visual geraknya belum diterima dan belum diuji di HP.** Run #54 (ID `53202815327`, SHA `31a805dea89353b7916e7179bd962a4368667d5e`) berhenti pada parse/format check; Run #55 (ID `53203427120`, SHA `8d802cf3abb649382861c7a64931db2ae15e7917`) berhenti pada format check; Run #56 (ID `53203570479`, SHA `f3edd0e8a4c9422769bf86c1d4c32057e175f39c`) berhenti pada analyzer. **Run #57** (ID `53204103970`, source SHA `9a160b3283770c6f662af887c2577780734c8d0a`) SUCCESS: Flutter analyzer dan seluruh tes lulus, APK debug terbangun, serta PNG statis dan preview gerak terunggah. Run #57 hanya memotret feed pada 72%, belum memotret feed 100%; preview final 100% ditambahkan pada revisi berikutnya. APK/PNG Run #57 adalah build evaluasi awal, bukan visual final. Tidak ada pengujian di perangkat fisik. Jangan menyatakan Task 1 lulus atau desain geraknya diterima sebelum APK dan preview dari commit baru diperiksa.

## Implementasi awal Task 1 — Free / Gift Small

Cakupan saat ini hanya Task 1. Task 2 (Gift Large+) dan Task 3 (Dedication) tidak disentuh.

- Satu event sintetis menjalankan satu kartu sampai selesai. Setelah kartu selesai, layar debug menunggu tombol **Kirim event berikutnya** sebelum kartu berikutnya dimulai. Ini menguji pola satu event satu kartu tanpa mengaktifkan LIVE atau antrean produksi.
- Slot fisik tetap pada posisi layout T1–T6 V3. Pola lembar dipilih sekali: T1/T2 untuk 4 kartu, T3/T4 untuk 5, T5/T6 untuk 6. Urutan cetak diacak sekali per lembar dan tidak mengubah posisi fisik kartu.
- Foto dan ornament memakai lima sapuan aktif zig-zag menurun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Perpindahan turun ke sapuan selanjutnya tidak melakukan scan cetak.
- Nama ditulis kiri→kanan dengan gerak mikro tersendat. Bingkai dicetak terakhir dengan arah clockwise: kiri atas → kanan atas → kanan bawah → kiri bawah → kiri atas.
- Sesudah kartu non-final selesai, engine menunggu event berikutnya. Hanya setelah kartu terakhir selesai printhead kembali ke standby; setelah return selesai, satu paper feed dijalankan. Kedua fase serial, bukan bersamaan.
- Posisi printhead diturunkan dari anchor nozzle di tengah lubang nozzle pada aset head resmi dan anchor telinga head/crossbar pada mapping mekanik. Lampu standby OFF; glow aktif hanya saat foto, nama, atau bingkai dicetak.
- Gambar latar resmi dipisah saat load menjadi lingkungan tetap dan permukaan kertas. Saat feed, artwork dan tekstur kertas menjadi satu lembar yang bergerak melalui mesh Canvas \`Vertices\` 12×18; sisi depan diproyeksikan ke area curl. Tidak ada physics engine, renderer, controller, ticker, atau queue kedua.
- Satu raster artwork tetap dipersiapkan sebelum timeline dimulai. Tiga reveal path terpisah (foto/ornament, nama, bingkai) dipakai oleh satu Canvas painter; tidak membuat ulang raster setiap frame.
- APK debug membuka layar uji Task 1. APK release tetap membuka layar Pengaturan. Skenario uji menggunakan avatar/nama contoh dan tidak tersambung ke LIVE.

### Parameter gerak awal — belum dikalibrasi di perangkat

| Gerakan | Kecepatan awal |
|---|---:|
| Perpindahan printhead antar-area | 620 px/detik |
| Sapuan foto/ornament | 680 px/detik |
| Turun antar-sapuan | 760 px/detik |
| Tulisan nama | 520 px/detik |
| Bingkai clockwise | 1.050 px/detik |
| Return ke standby | 620 px/detik |
| Paper feed | 480 px/detik |

Nilai di atas adalah baseline implementasi untuk APK evaluasi, bukan keputusan visual final. Perlu diperiksa dari preview dan uji HP sebelum ditetapkan. Geometri latar, template, slot, dan standby tidak boleh diubah tanpa instruksi.

## Deliverable dan GitHub Actions

- **Setiap push/run pada branch M2 Task 1 sekarang wajib** menjalankan formatter-check, analyzer, seluruh tes Flutter, membangun APK debug installable, dan mengunggah APK dari SHA pemicu yang sama.
- Run yang menilai visual juga mengekspor dan mengunggah PNG pada run yang sama: preview frame aktual saat foto disapu dan saat feed/curl, ditambah preview statis T1–T6 dan lainnya yang sudah ada.
- Workflow M2 tidak memformat atau mengubah source setelah checkout. Ia memastikan HEAD, working tree, dan index tetap sama dengan \`GITHUB_SHA\` sebelum APK dibuat. Langkah sinkronisasi otomatis yang hanya diperlukan branch \`main\` tidak dijalankan di branch M2.
- APK/PNG dari run baru belum ada sampai commit implementasi ini dipush dan Actions menyelesaikannya. Jangan memakai APK atau PNG Run #53 sebagai bukti gerak.
- Tes/formatter/analyzer lulus tidak menggantikan evaluasi visual/perangkat. Belum ada persetujuan final atas gerakan atau performa.

## Core M1 yang sudah tersedia

- Satu konektor TikTok LIVE PirateTok 0.2.1 melalui adapter internal.
- Normalisasi Gift, Follow, Share, Like, Comment, dan Join.
- Satu \`LiveSessionManager\`, satu store SQLite, dan satu \`GiftEventCoordinator\`.
- SQLite schema version 4 dengan satu model \`PrintJob\` untuk Gift dan Free Activity.
- Free Join/Follow/Share/Comment memiliki klaim per penonton/per kategori/per sesi; Like memakai milestone setiap 100 total Like.
- Lima sakelar Free terpisah di UI Pengaturan, semuanya default OFF.
- Kapasitas antrean tersimpan: maksimum total 1.000 job, maksimum Free 800 job, dan cadangan Gift 200 job.
- Segmentasi logis PrintJob Free/Small ke T1–T6 dan Large+ standalone tersedia. Pemilihan layout sheet 50:50 dilakukan sekali saat lembar baru dibuka dan dikunci selama lembar itu aktif.

**Batas penting:** segmenter belum dijalankan oleh consumer produksi. Belum ada scheduler/dispatcher atau kontrol printer. \`commonMsgIdVerified=false\` wajib dipertahankan; Gift LIVE produksi tetap fail-closed dan auto-print tidak aktif.

## Keputusan visual dan mekanik yang tetap dijaga

- Free/Small T1–T6 V3, Large+ V2, Dedication V2, gambar latar resmi sebagai posisi awal, serta mekanisme v4 telah disetujui. Jangan mengubah geometri tanpa instruksi.
- Lingkungan printer, meja, dan rel tetap statis. Saat fase feed, kertas serta artwork yang sudah tercetak bergerak bersama menuju curl; empat komponen mekanik dinamis tetap crossbar, slider kiri, slider kanan, dan printhead.
- Peta mekanik yang berlaku: \`MECHANISM_MAPPING.md\` dan \`MECHANISM_MAPPING_v2.json\`; jangan menggunakan peta v1.
- Geometri, anchor, dan sambungan mekanik yang sudah disetujui tetap dipertahankan. Itu tidak berarti hasil gerak runtime sudah diterima.
- Semua lintasan, urutan fase, speed, acceleration, durasi, jeda, travel/batas gerak, dan reveal runtime harus dinilai dari implementasi Task 1 saat ini. Jangan memakai angka atau lintasan dari APK/run/akun lama atau GIF studi sebagai parameter runtime.
- Video pendamping akan diimpor/dikelola pengguna melalui Pengaturan M4, bukan dibundel permanen. Saat M2, gunakan fixture sementara hanya untuk pengujian player dan keluarkan dari APK rilis.
- Suara printer harus natural dan sinkron dengan timeline gerakan. Sumber audio final belum tersedia; pemilihannya dilakukan bersama pekerjaan gerakan setelah fase nyata dirancang.

## Fokus pekerjaan berikutnya

1. Menambahkan preview feed akhir 100% dan memeriksa posisi seluruh kartu di ujung curl.
2. Menjalankan validasi ketat dengan formatter, analyzer, seluruh tes, APK debug installable, preview foto/scan, feed 72%, dan feed 100% dari satu committed source SHA.
3. Setelah APK dipasang di HP, mengevaluasi kehalusan, kecepatan, posisi nozzle, realisme feed/curl, dan stabilitas untuk kapasitas 4/5/6. Task 2/3 tetap menunggu giliran.

Jangan mengulang audit M1, pengadaan aset/font, fondasi engine M2, perbaikan Run #50, atau generator preview yang sudah terbukti pada Run #53 tanpa bukti perubahan yang memerlukannya. M2 tetap menggunakan satu jalur renderer/controller/Ticker/player/audio manager dan satu SyntheticPrintJob untuk pengujian; jangan masuk ke M3 (queue/consumer produksi) atau M4 (UI importer video) lebih awal.

## Aturan kesinambungan

- \`CURRENT_STATE.md\` di branch \`project-notes\` adalah snapshot status aktif.
- Sebelum bekerja, baca \`START_HERE.md\`, \`CURRENT_STATE.md\`, bagian relevan \`SPEC.md\`, dan \`DECISION_LOG.md\` dari branch \`project-notes\`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
