# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status proyek
- Repository resmi: `yogaadiari-sys/Printer-Live`.
- M1 selesai pada `main`; M2 aktif pada `m2/engine-player-foundation-20270101`; dokumentasi di `project-notes`.
- M2 belum digabung ke `main`. Periksa HEAD live sebelum bekerja.
- Cakupan aktif: **M2 Task 1 — Free / Gift Small saja**.

## Hasil validasi dan visual terakhir
- Source/test M2 pada commit `2b2c87e4eb12b31543f365f11bbec9661e2f3532` lulus Actions Run #53: formatter, analyzer, dan 23 tes Flutter PASS.
- Preview Run #53 berisi 15 PNG full-scene untuk T1–T6, Large+ 04–09, Dedication 10–12, contact sheet, dan README. Komposisi statis diterima pengguna; jangan minta penilaian ulang.
- Run #53 tidak membuat APK dan tidak membuktikan gerakan, audio, atau performa pada HP.
- Dua PDF percakapan pengguna telah dibaca penuh: `Audit Task 1 PFP (1).pdf` (22 halaman) dan `Lanjutkan Proyek M2 (1).pdf` (25 halaman). Keputusan dan koreksi yang diverifikasi dari dua percakapan tersebut sekarang dirangkum di `M2_MOTION_DESIGN.md`. Gunakan dokumen itu sebagai titik sambung, jangan mengulang pertanyaan dasar atau membuat rancangan generik lagi.

## Task 1 — aturan operasional yang dikunci
1. **Satu event = satu kartu tuntas.** Urutan di dalam kartu: foto profil + ornamen → nama/username → bingkai. Jangan pindah ke kartu lain sebelum seluruh tiga tahap kartu aktif selesai. Jangan menunggu semua event satu lembar terkumpul sebelum mulai; satu event yang masuk langsung dicetak sampai tuntas, lalu menunggu event berikutnya.
2. **Foto/ornamen lima sapuan zig-zag turun:** kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Semua lima lintasan aktif mencetak/reveal; tidak ada sapuan balik kosong. Ini adalah koreksi eksplisit yang lebih baru terhadap interpretasi sebelumnya yang hanya mencetak ke kanan.
3. **Nama:** kiri→kanan dengan sedikit karakter tersendat seperti menulis; reveal sinkron, tidak bergerak mundur acak.
4. **Bingkai terakhir:** kiri atas → kanan atas → kanan bawah → kiri bawah → kembali kiri atas; cepat, menyambung, tanpa berhenti pada sudut.
5. **Slot:** satu urutan acak dibuat sekali per lembar 4/5/6 kartu. Setiap slot dipakai tepat satu kali; posisi fisik layout tidak berubah. Contoh: 4 slot 3→2→1→4; 5 slot 4→1→5→2→3; 6 slot 5→2→6→1→4→3. Jangan optimalkan menjadi slot terdekat.
6. **Kertas:** tidak bergerak di antara kartu. Setelah semua slot aktif pada lembar terisi, printhead/rakitan kembali ke standby, lalu kertas feed tepat satu kali. Return dan feed berurutan tanpa overlap; feed membawa lembar penuh/kartu ke curl dan menyiapkan lembar kosong berikutnya.
7. **Curl:** kartu bergerak bersama kertas, mengikuti kontur dan perspektif, lalu berhenti diam di dalam kotak oranye muka curl. Batas atas sekitar Y=1300; zona transisi Y=1220–1300; area muka curl sekitar Y=1300–1436. Tidak boleh tampak datar/tempelan, melayang, menembus, terdistorsi aneh, atau melewati batas.

Detail lengkap termasuk kronologi koreksi serta pemisahan keputusan vs usulan teknis ada di `M2_MOTION_DESIGN.md`.

## Geometri, artwork, dan fondasi yang tidak boleh dibuka ulang
- Layout Free/Small T1–T6 V3 dan komposisi statis Run #53 sudah diterima.
- Geometri mekanik, anchor, sambungan crossbar-slider-printhead, dan posisi standby sudah disetujui. Gunakan hanya `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.
- Latar resmi 1536×1536 dan tampilan awal dipertahankan. Lingkungan printer/meja/rel tetap diam; kertas bergerak saat feed.
- Jangan membangun ulang M1 atau fondasi M2, jangan mengubah layout/artwork/geometri.

## Fakta source M2 yang harus diingat saat mulai implementasi
- Tersedia satu `PrinterEngineCanvas`, satu `SingleTickerPrintController`/timebase/Ticker, satu `PrintTimeline`, satu `PrinterStage` Canvas, `SyntheticPrintJob`, `PrinterArtworkComposer`, satu bridge Media3 ExoPlayer, dan satu audio manager.
- `PrinterStageFrameResolver` belum memiliki gerak produksi.
- `PrinterArtworkComposer` membuat satu raster gabungan untuk foto/ornamen/nama/bingkai. Agar tiap tahap dapat di-reveal terpisah, persiapkan layer atau mask tahap cetak sebelum animasi; jangan menyusun ulang artwork setiap frame.
- Komposer sheet mengharapkan kartu dalam urutan slot fisik. Simpan urutan cetak acak sebagai urutan ID slot terpisah; jangan mengubah urutan fisik daftar artwork.
- Latar runtime masih satu bitmap gabungan printer/kertas/curl. Belum ada transform feed kertas, artwork mengikuti kertas, occlusion, atau deformasi curl.
- APK uji belum memiliki jalur debug yang menjalankan `SyntheticPrintJob` ke `PrinterEngineCanvas`; perlu disediakan untuk uji manual tanpa LIVE/auto-print.
- Catatan percakapan sebelumnya menyebut audio manager masih one-shot/stop (belum loop motor) dan sinkronisasi kesiapan sampel native/Dart belum lengkap. Periksa source aktual lagi saat masuk implementasi audio.

## Yang sudah disetujui vs yang masih terbuka
**Disetujui pengguna:** seluruh alur satu kartu tuntas per event; zig-zag lima arah aktif; karakter gerak nama; jalur bingkai; randomisasi slot per lembar; kertas hanya feed setelah lembar penuh; return selesai sebelum feed; feed satu kali; kartu mengikuti curl dan berhenti dalam batas oranye; performa ringan tanpa menurunkan kualitas; APK installable untuk setiap run gerak Task 1.

**Belum ditetapkan:** titik/koordinat detail, jarak antar-sapuan, perpindahan antar-slot, pola micro-stutter, detail tikungan bingkai, profil return, transform feed, metode mask/deformasi/occlusion curl, dan nilai timing/kecepatan/akselerasi. Metode Canvas 2D dengan deformasi lokal pernah diusulkan, tetapi tidak boleh dicatat seolah-olah pengguna telah menyetujui algoritme spesifik tersebut.

## Langkah berikutnya
Task 1 **siap dimulai di chat baru**. Chat baru harus membaca `M2_MOTION_DESIGN.md`, melakukan preflight source/assets/workflow, lalu melanjutkan pekerjaan teknis yang tersisa tanpa mengulang penjelasan kebutuhan dasar. Dua PDF secara eksplisit menetapkan bahwa angka/runtime dan coding gerakan baru dilakukan setelah detail teknis yang belum diputuskan diselesaikan dan disetujui. Jangan memperluasnya menjadi rancangan ulang dari nol.

Setiap GitHub Actions run untuk implementasi/perbaikan/validasi gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama. Jika visual juga dinilai, PNG preview wajib dari run/SHA yang sama. Audit satu batch secara menyeluruh sebelum run; dokumentasi-only tidak memerlukan Actions.

## Batas keselamatan dan media
- `commonMsgIdVerified=false` tetap wajib. Gift LIVE produksi dan auto-print tetap nonaktif.
- Video pendamping dan efek printer final belum tersedia. Rekaman LIVE hanya referensi visual; audio insidental bukan aset efek printer.
- Video pendamping adalah file pengguna yang diimpor melalui Pengaturan M4, bukan video produk permanen.
