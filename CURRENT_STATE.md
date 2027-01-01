# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status proyek
- Repository resmi: `yogaadiari-sys/Printer-Live`.
- M1 selesai pada `main`; M2 aktif pada `m2/engine-player-foundation-20270101`; dokumentasi di `project-notes`.
- M2 belum digabung ke `main`. Periksa HEAD live sebelum bekerja.
- Cakupan aktif: **M2 Task 1 — Free / Gift Small saja**.

## Validasi teknis dan evaluasi pengguna terakhir

- Komposisi statis Run #53 tetap diterima pengguna pada 2 Januari 2027; jangan minta penilaian ulang atas layout T1–T6 V3 atau geometri mekanisme.
- **Run #58 (ID `53205670164`) lulus pipeline CI, tetapi hasilnya DITOLAK pengguna.** Run dipicu oleh SHA `587b51b19c71a47333b375f88652152c8269a245`; formatter membuat commit source terformat `3040e1516d011c7c53e086d5b8c463f047f968d9`. Formatter-check, Flutter analyzer, seluruh tes Flutter, pemeriksaan SHA, dan build APK debug selesai SUCCESS. Semua validasi dan artefak mengacu pada `VALIDATED_SOURCE_SHA=3040e1516d011c7c53e086d5b8c463f047f968d9`.
- Artifact APK: `pfp-printer-debug-58`, ID `18428188130`. Artifact visual: `pfp-m2-visual-previews-58`, ID `18428465971`. [Actions Run #58](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53205670164).
- SHA-256 APK debug: `88547fa41f055f03c0da1a0e2934120ce6843bec6f19ac91eed770a3ee423046`. APK dibuat sebagai debug APK untuk layar uji Task 1; ini hanya deskripsi tujuan build, bukan klaim APK berhasil dipasang atau berjalan pada perangkat pengguna.
- PNG yang dihasilkan dari source SHA yang sama: `task1-photo-sweep.png`, `task1-paper-curl.png` (72%), dan `task1-paper-curl-final.png` (100%). File `task1-motion/source-sha.txt` mencatat trigger dan validated SHA.
- **Laporan pengguna (2 Januari 2027):** pengguna telah mengunduh APK Run #58 dan menyatakan APK tersebut gagal saat dicoba. Tahap dan gejala tepatnya belum dijelaskan; jangan mengasumsikan gagal dipasang, gagal dibuka, crash, atau gagal menjalankan gerakan. Pengguna juga menilai preview PNG Run #58 **"ancur"** dan menolak hasil visualnya.
- Karena itu, APK dan ketiga PNG Run #58 berstatus **artefak gagal/rejected untuk evaluasi pengguna**, bukan hasil yang diterima atau referensi visual. Jangan memakai bentuk/mesh/curl yang terlihat pada PNG tersebut sebagai contoh target atau bukti bahwa feed sudah benar.
- Status CI SUCCESS hanya menjelaskan bahwa formatter, analyzer, tes, pemeriksaan SHA, dan build berhasil. Itu tidak membatalkan laporan gagal pengguna. Penyebab teknis belum diketahui dan menunggu penjelasan gejala dari pengguna di chat berikutnya.
- Kecepatan, kualitas gerak, realisme curl, jank, CPU/RAM, dan penerimaan visual tetap belum tervalidasi. Jangan menyimpulkan penyebab kerusakan hanya dari status CI atau nama artifact.

## Task 1 — aturan operasional yang dikunci
1. **Satu event = satu kartu tuntas.** Urutan di dalam kartu: foto profil + ornamen → nama/username → bingkai. Jangan pindah ke kartu lain sebelum seluruh tiga tahap kartu aktif selesai. Jangan menunggu semua event satu lembar terkumpul sebelum mulai; satu event yang masuk langsung dicetak sampai tuntas, lalu menunggu event berikutnya.
2. **Foto/ornamen lima sapuan zig-zag turun:** kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Semua lima lintasan aktif mencetak/reveal; tidak ada sapuan balik kosong. Ini adalah koreksi eksplisit yang lebih baru terhadap interpretasi sebelumnya yang hanya mencetak ke kanan.
3. **Nama:** kiri→kanan dengan sedikit karakter tersendat seperti menulis; reveal sinkron, tidak bergerak mundur acak.
4. **Bingkai terakhir:** kiri atas → kanan atas → kanan bawah → kiri bawah → kembali kiri atas; cepat, menyambung, tanpa berhenti pada sudut.
5. **Slot:** satu urutan acak dibuat sekali per lembar 4/5/6 kartu. Setiap slot dipakai tepat satu kali; posisi fisik layout tidak berubah. Contoh: 4 slot 3→2→1→4; 5 slot 4→1→5→2→3; 6 slot 5→2→6→1→4→3. Jangan optimalkan menjadi slot terdekat.
6. **Kertas:** tidak bergerak di antara kartu. Setelah semua slot aktif pada lembar terisi, printhead/rakitan kembali ke standby, lalu kertas feed tepat satu kali. Return dan feed berurutan tanpa overlap; feed membawa lembar penuh/kartu ke curl dan menyiapkan lembar kosong berikutnya.
7. **Curl:** kartu bergerak bersama kertas, mengikuti kontur dan perspektif, lalu berhenti diam di dalam kotak oranye muka curl. Batas atas sekitar Y=1300; zona transisi Y=1220–1300; area muka curl sekitar Y=1300–1436. Tidak boleh tampak datar/tempelan, melayang, menembus, terdistorsi aneh, atau melewati batas.

**Klarifikasi penerimaan visual 2 Januari 2027:** sebagian kartu yang tertutup bibir curl ketika lembar bergerak masuk ke lengkungan adalah perilaku yang memang diharapkan. Pada tahap feed akhir, kartu boleh berangsur terlihat sebagian lalu tertutup oleh curl sesuai jalur kertas, dan berhenti pada posisi muka curl yang telah ditentukan. Penutupan oleh bibir curl bukan kerusakan dengan sendirinya. Yang ditolak adalah perubahan proporsi/geometri kartu yang tidak wajar, kartu tampak ceper atau melebar, sambungan kertas yang terlihat, kartu terlepas dari permukaan, atau tertutup pada batas/arah yang tidak mengikuti lengkungan.

Detail lengkap termasuk kronologi koreksi serta pemisahan keputusan vs usulan teknis ada di `M2_MOTION_DESIGN.md`.

## Geometri, artwork, dan fondasi yang tidak boleh dibuka ulang
- Layout Free/Small T1–T6 V3 dan komposisi statis Run #53 sudah diterima.
- Geometri mekanik, anchor, sambungan crossbar-slider-printhead, dan posisi standby sudah disetujui. Gunakan hanya `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.
- Latar resmi 1536×1536 dan tampilan awal dipertahankan. Lingkungan printer/meja/rel tetap diam; kertas bergerak saat feed.
- Jangan membangun ulang M1 atau fondasi M2, jangan mengubah layout/artwork/geometri.

## Implementasi baseline Task 1 pada source SHA 3040e151 — BELUM DITERIMA PENGGUNA

- Satu `PrinterTask1MotionPlan` menyusun profil per slot fisik dari asset mapping. Urutan slot acak disimpan terpisah dari komposisi artwork fisik.
- Setiap job sintetis menuntaskan satu kartu dengan tahap foto/ornamen → nama → bingkai. Foto/ornamen menggunakan lima sapuan zig-zag aktif. Nama bergerak kiri→kanan dengan progres bertahap monoton. Bingkai mengikuti perimeter clockwise.
- Mekanisme mengikuti anchor nozzle pada aset printhead resmi; posisi crossbar/slider dihitung agar sambungan tetap pada rel. Lampu standby OFF dan aktif pada fase reveal cetak.
- `PrinterTask1FrameResolver` memberi reveal clip foto, nama, dan bingkai pada satu painter. Satu raster artwork disiapkan sebelum timeline berjalan; tidak ada komposisi raster baru setiap frame.
- Latar resmi di-load menjadi lingkungan tetap, layer kertas kosong, dan lip curl. Pada paper feed, satu gambar lembar (tekstur + artwork) dipetakan dengan mesh Canvas `Vertices` 12×18. Satu timeline mengatur feed; tidak ada renderer/controller/Ticker/queue kedua.
- `PrinterTask1DebugScreen` menyediakan simulasi kapasitas 4/5/6 dan kontrol event manual; satu event menyelesaikan satu kartu lalu menunggu event berikutnya. Jalur ini hanya fixture debug/synthetic, bukan integrasi LIVE.
- Tes motion memeriksa arah lima sapuan, urutan return lalu satu feed, semua enam template T1–T6 sesuai kapasitas, dan penolakan slot duplikat/hilang. Tes preview mengekspor frame foto, feed 72%, dan feed 100%.

### Parameter runtime awal — masih provisional

| Gerakan | Baseline source |
|---|---:|
| Perpindahan ke awal foto | 620 px/detik |
| Sapuan foto/ornamen | 680 px/detik |
| Turun antar-sapuan | 760 px/detik (durasi clamp 95–240 ms) |
| Perpindahan ke nama | 650 px/detik |
| Tulisan nama | 520 px/detik |
| Perpindahan ke bingkai | 650 px/detik |
| Bingkai clockwise | 1.050 px/detik |
| Return ke standby | 620 px/detik (durasi clamp 560–1.300 ms) |
| Paper feed | 480 px/detik (durasi clamp 900–2.200 ms) |

Nilai ini berada di source dan lolos analyzer/tes/build pada Run #58, tetapi hasil APK/PNG run tersebut ditolak pengguna. Angka ini **bukan keputusan final atau kalibrasi visual** dan tidak boleh dipertahankan secara otomatis hanya karena pipeline CI berhasil. Periksa kelayakannya ulang setelah penyebab kegagalan diketahui.

## Yang sudah disetujui vs status evaluasi

**Tetap dikunci oleh pengguna:** satu event menyelesaikan satu kartu; foto/ornamen lima sapuan aktif zig-zag; nama kiri→kanan; bingkai clockwise; urutan slot acak sekali per lembar; kertas hanya feed setelah seluruh slot lembar penuh; return selesai sebelum feed; feed sekali; artwork bergerak bersama kertas menuju curl; geometri T1–T6 dan mapping mekanisme v2 tidak diubah.

**Sudah diimplementasikan sebagai baseline, belum diterima secara visual:** koordinat jalur, speed/durasi, pola micro-stutter nama, path bingkai, return, mesh feed/curl, mask dan lip occlusion. Tidak ada parameter runtime dari GIF/studi atau run/akun lama yang boleh dipakai.

## Langkah berikutnya

1. Mulai dari laporan pengguna: APK Run #58 gagal saat dicoba dan preview PNG dinilai rusak. Pengguna akan menjelaskan gejala rinci di chat baru. Jangan menebak tahap kegagalan APK atau bagian visual yang bermasalah.
2. Setelah penjelasan itu tersedia, cocokkan gejalanya dengan source M2 aktual, workflow, artefak Run #58, dan PNG yang dibuat dari `VALIDATED_SOURCE_SHA=3040e1516d011c7c53e086d5b8c463f047f968d9`. Bedakan kegagalan build CI (yang lulus) dari kegagalan APK/hasil visual pada evaluasi pengguna (yang ditolak).
3. Jangan meminta pengguna mengunduh/memasang ulang APK yang sama, jangan mengulang Run #58, dan jangan mengubah source secara tebakan. Lakukan audit terarah dulu; jelaskan bukti, akar masalah yang dapat dibuktikan, serta perbaikan koheren sebelum satu run validasi gabungan.
4. Jangan mulai ulang M1, komposisi statis Run #53, pemetaan aset, atau fondasi M2 yang tidak terkait dengan bukti kegagalan. Jangan gunakan preview Run #58 sebagai referensi desain yang diterima.
5. Setiap run perubahan/validasi gerak tetap wajib menghasilkan APK debug dan PNG diagnostik (bila visual dinilai) dari satu committed `VALIDATED_SOURCE_SHA` yang sama.
6. Task 2/3, M3, dan M4 tetap di luar cakupan.

## Batas keselamatan dan media
- `commonMsgIdVerified=false` tetap wajib. Gift LIVE produksi dan auto-print tetap nonaktif.
- Video pendamping dan efek printer final belum tersedia. Rekaman LIVE hanya referensi visual; audio insidental bukan aset efek printer.
- Video pendamping adalah file pengguna yang diimpor melalui Pengaturan M4, bukan video produk permanen.
