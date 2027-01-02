# ACTIVE_WORK — PFP Printer Android

Checkpoint dokumentasi: 2 Januari 2027. Ini satu-satunya dokumen status/operasional aktif. Perbarui hanya ketika branch, checkpoint, hasil validasi, atau pekerjaan aktif berubah.

## Status
- M1 selesai dan wajib dipertahankan.
- Fokus: M2 Task 1 Free/Gift Small.
- Task 1 belum selesai. Belum ada preview artwork-to-curl yang diterima pengguna pada workspace baru.
- Task 2 Gift Large+, Task 3 Dedication, queue/consumer produksi, dan integrasi LIVE menunggu Task 1.
- Belum ada klaim APK atau performa perangkat untuk workspace baru.

## Branch dan checkpoint
| Item | Nilai | Keterangan |
|---|---|---|
| Repository | yogaadiari-sys/Printer-Live | Repository resmi. |
| Source M1 | main | Jangan kerjakan M2 di sini. |
| Branch kerja | m2/task1-artwork-to-curl-20270102 | Dibuat dari main pada SHA 2c59025c962c40a3b46e410e2a81af26b0532181, lalu fast-forward ke d588b510fdca233ef6fb659fe047720992bd9477 (README docs-only; source M1 tidak berubah). Branch saat ini berbasis main terbaru. |
| Branch docs | project-notes | Semua dokumen aktif berada di root branch. |
| Baseline lama | m2/task1-paper-surface-rebuild-20270102 @ d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Immutable; berisi grid helper 15×11/165 titik, bukan source M1 kosong. |
| Eksperimen C | m2/task1-approach-c-paper-surface-first-20270102 @ b1dc65523c87cd22167cab1117c005c4c0981b1a | Dibekukan. Jangan port. |
| Run #82 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791 | 33 tests pass; idle pixel gate MAE 0.262744086808187, P95=1, P99=1, max=20. Hanya idle reconstruction teknis; bukan penerimaan Task 1 atau bukti performa HP. |
| Run #83 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53295990430 | Workflow/tests/artifact sukses, tetapi hanya menggeser sampling UV pada mesh layar tetap. Siluet, curl, dan occlusion tidak berubah. Bukan solusi artwork-to-curl. |

Branch B, Run #71 dan archive/rejected dipertahankan sebagai sejarah; jangan hapus, reset, atau port. Verifikasi HEAD live sebelum coding. HEAD aktif setelah fast-forward: d588b510fdca233ef6fb659fe047720992bd9477. Fast-forward ini hanya menyertakan pembaruan README; source aplikasi M1 tidak berubah. Branch kerja baru harus tetap bersumber dari main, dan source M1 harus identik dengan main.

## Arah visual Task 1 — keputusan terbaru pengguna
**Ini ilusi visual 2D, bukan simulasi gerak fisik kertas.**
- Background resmi PFP_Printer_Static_Background_With_Paper.png 1536×1536 tetap diam dan tidak boleh diedit/dihapus/diganti.
- Kertas pada background, bentuk curl, printer, meja, dan rel tetap diam.
- Hanya raster artwork kartu yang ditransformasikan agar terlihat seolah-olah mengikuti permukaan kertas menuju curl.
- Tidak perlu menggerakkan atau mendeformasi seluruh sheet, memisahkan albedo kertas, membuat underside baru, membuat clean plate/backing, atau mensimulasikan fisika.
- Gunakan Canvas 2D, transformasi perspektif/lengkung, clipping dan occlusion sesederhana mungkin tetapi tetap natural. Siapkan data/cache sebelum animasi; jangan decode atau membuat bitmap besar per frame.
- Occlusion artwork memakai area badan printer yang benar-benar terlihat pada aset resmi/aset mekanisme disetujui. Jangan menggambar ulang meja/lingkungan yang tersembunyi.

### Perilaku visual yang wajib tampak
1. Selama mencetak, kartu berada di posisi Free/Small layout yang sudah disetujui.
2. Background, kertas, dan curl tidak bergerak.
3. Setelah semua slot sheet penuh dan printhead/rakitan kembali standby, jalankan satu fase visual artwork-to-curl. Tidak ada perpindahan di antara kartu.
4. Artwork berubah posisi/perspektif kontinu dari bidang datar, melalui transisi sekitar Y=1220–1300, lalu mengikuti muka curl sekitar Y=1300–1436.
5. Kartu terakhir tetap terlihat pada muka curl di dalam kotak oranye; tepi atasnya tidak boleh melewati sekitar Y=1300.
6. Kartu sebelumnya yang berada di bawah/di belakang kartu terakhir tertutup badan printer secara progresif lalu menghilang. Jangan hilangkan semua kartu sekaligus atau kartu terakhir; tidak ada curl yang berbalik keluar.

## Aset/referensi
- Background resmi: PFP_Printer_Static_Background_With_Paper.png; tidak boleh dimodifikasi.
- Grid referensi: Task1_Paper_Surface_Grid_Reference.webp 1536×1536. Grid 15×11/165 titik sudah pernah diverifikasi; dipakai sebagai panduan koordinat/area, bukan untuk menggerakkan paper mesh. Jangan ukur ulang tanpa bukti titik tertentu keliru.
- Free/Small T1–T6 V3 dan JSON mapping V3 disetujui. Jangan desain ulang ukuran/rasio/posisi/gap.
- Komposisi statis Run #53 untuk Free/Small, Large+, Dedication diterima pada 2 Jan 2027. Pertahankan desain tersebut; tidak perlu menyalin kode eksperimental Run #53.
- Video Screenrecorder-2026-12-10-05-44-04-957.mp4 hanya referensi visual kualitatif. Jangan mengambil parameter timing/kecepatan dari rekaman.
- Mekanisme Printer di Atas Meja Kayu.png dan pfp_paper_surface_layers.zip adalah aset model-generated yang tidak disetujui sebagai backing/runtime asset. Jangan gunakan.

## Pekerjaan berikutnya
1. Verifikasi branch kerja masih berdasarkan main terbaru dan source M1 identik dengan main.
2. Audit source/assets/tests/workflow di main, workspace baru, baseline lama. Petakan dependensi M2 yang benar-benar dibutuhkan (misalnya RuntimeAssetArchive, ArtworkComposer, StagePainter, timeline/controller). Ambil hanya komponen/fondasi yang relevan; jangan merge seluruh baseline atau C.
3. Implementasikan satu jalur artwork-to-curl pada Canvas 2D. Pakai raster artwork yang sama dari layout disetujui; siapkan transformasi perspektif/lengkung, clipping permukaan yang tampak, dan occlusion body.
4. Buat preview dari painter produksi memakai artwork nyata. Target semua pola T1–T6 bila aset siap, minimal 4–6 variasi; setiap variasi dalam lima state 0/25/50/75/100%. Hasilkan contact sheet dan PNG full-resolution.
5. Audit PNG terhadap kriteria visual sebelum Actions. Satukan source, tests, dan preview dalam satu batch koheren lalu jalankan satu Actions validation pada SHA sama. Perubahan dokumentasi saja tidak memerlukan Actions.
6. Setelah pengguna menerima hasil artwork-to-curl, lanjutkan integrasi scan/printhead/return/timeline Task 1. APK dibuat pada gate uji perangkat saat pengguna memang diminta menilai gerakan/audio aktual.

## Kriteria visual
- Sambungan bidang datar → transisi → curl kontinu; tidak ada seam, gap, overlap atau lompatan.
- Artwork mengikuti kontur dan perspektif; bukan stiker datar yang hanya digeser.
- Teks/bingkai/foto tidak blur atau berubah proporsi secara tak wajar.
- Artwork yang berada di balik body tertutup pada lapisan yang benar.
- Kartu terakhir tetap terlihat dan batas atasnya sekitar Y=1300 atau lebih ke bawah.
- Kartu sebelumnya hilang progresif.
- Background dan kertas pada background identik dengan gambar master.

## Arsitektur dan validasi
- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline artwork, satu player/decoder, satu audio manager. Queue/consumer produksi hanya saat milestone terkait aktif.
- Tidak ada physics engine, paper simulation, renderer/ticker/controller/player paralel.
- Decode, layout text, artwork composition, dan kalkulasi transform disiapkan/cache sebelum animasi.
- Tes preview engine async memakai test() biasa dan Canvas(PictureRecorder); jangan memaksa tes non-widget memakai testWidgets/tester.runAsync.
- Preview artwork-to-curl PNG-only: BUILD_APK=false, tanpa [device-eval].
- APK dan PNG relevan harus dibuat bersama dari satu SHA tervalidasi pada gate uji perangkat.
- Jangan mengubah M1, settings, data, atau perilaku queue yang sudah selesai sebagai jalan pintas Task 1.

Dokumen aktif hanya START_HERE.md, ACTIVE_WORK.md, SPEC.md, DECISION_LOG.md, M2_MOTION_DESIGN.md, dan MECHANISM_MAPPING.md, ditambah README.md di main. Sejarah Run #71/B/C/82/83 ada di ARCHIVE_TASK1_EXPERIMENTS.md.
