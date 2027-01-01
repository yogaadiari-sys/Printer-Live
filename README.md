# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: \`main\`
- Branch implementasi M2: \`m2/engine-player-foundation-20270101\`
- Branch dokumentasi: \`project-notes\`
- Status: **M1 SELESAI; M2 AKTIF di branch terpisah dan belum digabung ke main.**
- Tahap aktif setelah evaluasi Run #58: perbaikan geometri permukaan kertas/curl berbasis PNG diagnostik. Push M2 menghasilkan PNG saja; APK hanya dibuat bila pesan commit M2 secara eksplisit memuat `[device-eval]` saat pengguna siap menilai gerak di perangkat.

## Status repository — 2 Januari 2027

- \`main\` tetap berisi baseline source aplikasi M1. Pekerjaan Task 1 di sini tidak mengubah source M1.
- Implementasi M2 berada di branch \`m2/engine-player-foundation-20270101\`. Branch itu adalah source uji; jangan menganggapnya sudah menjadi release atau sudah tergabung ke \`main\`.
- \`project-notes\` adalah sumber status dan keputusan proyek. Setiap chat wajib membaca \`START_HERE.md\`, \`CURRENT_STATE.md\`, bagian relevan \`SPEC.md\`, \`DECISION_LOG.md\`, dan dokumen motion/mekanisme yang relevan, lalu memeriksa HEAD aktual.
- Fondasi M2 yang sudah ada: bundle 32 aset runtime, \`PrinterStage\` Canvas, satu \`PrintTimeline\`/Ticker, \`SyntheticPrintJob\`, \`PrinterEngineCanvas\` dengan satu controller/timebase/Ticker, komposer \`PrinterArtworkComposer\`, satu bridge Media3 ExoPlayer, satu audio manager, font Roboto Variable dan Roboto Serif Variable, beserta tes terkait.
- Komposer menyiapkan raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Run #53 sebelumnya merender 15 preview adegan statis printer+kertas berukuran 1536×1624 dan satu contact sheet 1536×2707. Preview berisi data contoh yang ditandai, bukan data LIVE.
- **Actions Run #53** (ID \`53171363760\`, SHA pemicu \`1c76e81c3cde6fbad6103f2888f7cfb4f9922516\`) selesai SUCCESS: formatter, Flutter analyzer, dan seluruh **23 tes Flutter lulus**. Artifact tersebut berasal dari source lama; hasil Run #53 tidak memvalidasi implementasi Task 1 yang baru.
- Artifact visual Run #53: \`pfp-m2-visual-previews-53\`, artifact ID \`18413843545\`. [Run dan artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760).
- **Komposisi statis Run #53 telah DITERIMA pengguna pada 2 Januari 2027.** Persetujuan itu berlaku untuk komposisi statis, bukan gerakan, audio, atau performa perangkat.
- **Status evaluasi pengguna Run #58: DITOLAK.** Pipeline CI Run #58 (ID `53205670164`) memang selesai SUCCESS: formatter, Flutter analyzer, seluruh tes, verifikasi SHA, dan build APK debug berhasil pada source SHA `3040e1516d011c7c53e086d5b8c463f047f968d9` (trigger SHA `587b51b19c71a47333b375f88652152c8269a245`). Namun, setelah mengunduhnya, pengguna melaporkan APK gagal saat dicoba; tahap dan gejala kegagalannya belum dijelaskan. Pengguna juga menilai preview PNG Run #58 **"ancur"** dan menolak hasil visualnya. Karena itu APK/PNG tersebut tidak boleh disebut berhasil secara fungsional atau diterima secara visual. Artifact APK `pfp-printer-debug-58` (ID `18428188130`), visual `pfp-m2-visual-previews-58` (ID `18428465971`), SHA-256 APK `88547fa41f055f03c0da1a0e2934120ce6843bec6f19ac91eed770a3ee423046`. [Run #58](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53205670164). Penyebab belum diketahui; jangan menebak sebelum pengguna menjelaskan gejalanya dan source diperiksa.

## Implementasi awal Task 1 — Free / Gift Small

Cakupan saat ini hanya Task 1. Task 2 (Gift Large+) dan Task 3 (Dedication) tidak disentuh.

- Satu event sintetis menjalankan satu kartu sampai selesai. Setelah kartu selesai, layar debug menunggu tombol **Kirim event berikutnya** sebelum kartu berikutnya dimulai. Ini menguji pola satu event satu kartu tanpa mengaktifkan LIVE atau antrean produksi.
- Slot fisik tetap pada posisi layout T1–T6 V3. Pola lembar dipilih sekali: T1/T2 untuk 4 kartu, T3/T4 untuk 5, T5/T6 untuk 6. Urutan cetak diacak sekali per lembar dan tidak mengubah posisi fisik kartu.
- Foto dan ornament memakai lima sapuan aktif zig-zag menurun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Perpindahan turun ke sapuan selanjutnya tidak melakukan scan cetak.
- Nama ditulis kiri→kanan dengan gerak mikro tersendat. Bingkai dicetak terakhir dengan arah clockwise: kiri atas → kanan atas → kanan bawah → kiri bawah → kiri atas.
- Sesudah kartu non-final selesai, engine menunggu event berikutnya. Hanya setelah kartu terakhir selesai printhead kembali ke standby; setelah return selesai, satu paper feed dijalankan. Kedua fase serial, bukan bersamaan.
- Posisi printhead diturunkan dari anchor nozzle di tengah lubang nozzle pada aset head resmi dan anchor telinga head/crossbar pada mapping mekanik. Lampu standby OFF; glow aktif hanya saat foto, nama, atau bingkai dicetak.
- Gambar latar resmi dipisah saat load menjadi lingkungan tetap dan permukaan kertas. Geometri feed memakai kisi kalibrasi 10 kolom × 14 baris yang dipetakan ke batas area kertas, transisi curl, dan muka curl pada artboard 1536×1536. Raster kertas dan seluruh artwork bergerak sebagai satu lembar melalui satu mesh Canvas `Vertices` 10×28 (dua subdivisi per baris kontrol); segmen kosong dan lembar tercetak memakai koordinat material serta titik sambung yang sama. Faktor pemendekan tetap 22% dan pemetaan strip tetap 64 px dihapus. Tidak ada physics engine, renderer, controller, ticker, atau queue kedua.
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

Nilai di atas adalah baseline implementasi yang belum diterima pengguna dan tetap provisional. Geometri-first harus lolos penilaian PNG sebelum timing/speed dan gerak perangkat dibuka. Jangan memakai preview Run #58 atau Run #62 yang belum dinilai sebagai target visual. Geometri latar, template, slot, dan standby tidak boleh diubah.

## Deliverable dan GitHub Actions

- Push pada branch M2 menjalankan formatter, analyzer, seluruh tes Flutter, dan mengunggah PNG diagnostik dari satu committed source SHA yang sama. Push tidak membangun APK pada tahap geometri/preview-only.
- APK debug baru dibuat hanya bila pesan commit memuat `[device-eval]`, dan penanda itu dipakai hanya ketika pengguna akan menilai gerakan/audio pada perangkat. Run tersebut juga menghasilkan PNG diagnostik bila visual ikut dinilai, semuanya memakai satu committed `VALIDATED_SOURCE_SHA`.
- Step formatter dapat membuat commit source terformat sebelum analyzer/tes/preview/build; workflow mencatat `GITHUB_SHA` pemicu dan `VALIDATED_SOURCE_SHA` yang benar-benar diuji/dibangun.
- Run geometri Task 1 mengekspor kisi permukaan, frame foto disapu, dan perkembangan feed 25%, 50%, 72%, serta 100% dalam PNG 1536×1536 pada run yang sama; hasil ini diagnostik, bukan klaim sudah diterima pengguna.
- Workflow M2 memformat source dan, bila ada perubahan format, membuat commit sebelum analyzer/test/build. Sesudah itu workflow memastikan HEAD, working tree, dan index bersih serta HEAD sama dengan \`VALIDATED_SOURCE_SHA\` yang diuji/dibangun; nilai ini dapat berbeda dari trigger \`GITHUB_SHA\` jika terjadi commit format otomatis. Langkah sinkronisasi khusus branch \`main\` tidak dijalankan pada branch M2.
- APK dan PNG Run #58 hanya disimpan sebagai artefak diagnostik/reproduksi, bukan hasil yang diterima. Jangan menjadikan PNG Run #58 sebagai referensi visual yang disetujui; jangan memakai APK/PNG Run #53 sebagai bukti gerak Task 1.
- Keberhasilan formatter/analyzer/tes/build pada CI tidak mengesampingkan laporan pengguna bahwa APK gagal dan preview PNG rusak. Belum ada gerakan Task 1 yang diterima pengguna.
- Run #59 (ID `53212363012`) berhenti di analyzer karena test helper belum memiliki constructor `key` dan test geometri belum mengimpor tipe UI. Run #60 (`53212788149`) serta #61 (`53212941439`) mencapai test, tetapi regression test callback fase awal gagal karena fixture membuat `PrintMotionProfile` baru pada setiap rebuild. Helper kemudian memakai satu `late final` profile yang stabil. Run #62 (ID `53213103307`) selesai SUCCESS pada validated source `7d476469db20d92a098e437c5d69a07ad95e507a`: analyzer dan seluruh Flutter tests lulus, APK sengaja dilewati, dan artifact PNG `pfp-m2-visual-previews-62` (ID `18430004708`) diunggah. CI hanya mengesahkan tes; preview #62 belum diterima sebagai hasil visual. [Run #62](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53213103307).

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

1. Perbaiki geometri Task 1 secara berurutan: kalibrasi kisi permukaan kertas dari grid referensi ke aset resmi, lalu gunakan satu koordinat material untuk lembar tercetak dan segmen kertas kosong baru. Pertahankan batas page dan kontur latar yang disetujui.
2. Periksa kontinuitas sambungan, proporsi kartu, perspektif, transisi curl, dan occlusion bibir curl pada PNG diagnostik beberapa titik feed. Sebagian kartu tertutup bibir curl secara progresif adalah perilaku yang diharapkan.
3. Tahap geometri hanya menghasilkan PNG; jangan membuat APK sampai pengguna siap menilai gerak aktual di perangkat. Jika PNG belum benar, jangan kalibrasi speed/timing.
4. Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu SyntheticPrintJob untuk tes, dan seluruh keputusan yang sudah disetujui. Task 2/3, M3, dan M4 tetap di luar cakupan.


## Aturan kesinambungan

- \`CURRENT_STATE.md\` di branch \`project-notes\` adalah snapshot status aktif.
- Sebelum bekerja, baca \`START_HERE.md\`, \`CURRENT_STATE.md\`, bagian relevan \`SPEC.md\`, dan \`DECISION_LOG.md\` dari branch \`project-notes\`.
- Repository dan branch aktif adalah sumber kebenaran; periksa HEAD terbaru.
- Jangan mengulang tes yang sudah lulus pada source yang tidak berubah.
