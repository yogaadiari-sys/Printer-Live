# START_HERE — PFP Printer Android

## Sumber kebenaran

- Repository resmi: https://github.com/yogaadiari-sys/Printer-Live.
- main berisi source aplikasi M1. Jangan mengubah source M1 atau menggabungkan implementasi M2 ke sana.
- project-notes berisi spesifikasi, keputusan, status, dan instruksi kerja.
- Branch Run #71 yang ditolak: m2/task1-grid-canvas2d-clean-20270102, HEAD 826884467a72cf627e6c5b4b949d2344aea39a4d. Bekukan sebagai rekam jejak.
- Checkpoint pemulihan: d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65. Ini bukan baseline kosong: berisi helper grid 15×11 dan tes Run #66.
- Seluruh 165 titik helper grid telah diperiksa terhadap titik persilangan garis pada gambar referensi asli. Data koordinatnya dapat dipertahankan; fungsi buildVertices dengan translasi Y seragam bukan deformasi final.
- Branch baseline bersih m2/task1-paper-surface-rebuild-20270102 menunjuk tepat ke d43810d. Jangan commit source atau eksperimen ke branch baseline ini.
- Branch eksperimen B m2/task1-approach-b-artwork-mesh-20270102 dibuat langsung dari d43810d. Semua implementasi pendekatan B hanya boleh dikerjakan di branch ini.
- Baseline pembanding sebelum helper grid: 40c493bc9db722150f525aff672908ae596ce8da.
- Aturan eksperimen: TASK1_APPROACH_EXPERIMENTS.md. Rencana pemulihan: TASK1_RECOVERY_PLAN.md.

## Urutan wajib untuk setiap chat baru

1. Periksa branch list dan HEAD live untuk main, project-notes, branch Run #71, baseline bersih, branch eksperimen aktif, dan branch arsip.
2. Baca README.md pada main.
3. Baca START_HERE.md, CURRENT_STATE.md, TASK1_RECOVERY_PLAN.md, dan TASK1_APPROACH_EXPERIMENTS.md pada project-notes.
4. Baca TASK1_PAPER_GEOMETRY.md, bagian relevan SPEC.md, dan DECISION_LOG.md.
5. Baca M2_MOTION_DESIGN.md, MECHANISM_MAPPING.md, dan MECHANISM_MAPPING_v2.json bila menyentuh mekanisme.
6. Audit source, asset, test, workflow, Actions, dan artifact aktual sebelum mengubah source. Catatan status bukan bukti fitur sudah terintegrasi.

## Status yang tidak boleh disalahartikan

- M1 selesai. M2 Task 1 Free/Gift Small aktif; Tahap 1 geometri belum selesai/diterima. Tahap 2 belum dimulai dan gerakan mencetak belum boleh dimulai.
- Run #71 SUCCESS secara teknis, tetapi hasil visual ditolak. Jangan menambal atau port implementasinya.
- Baseline d43810d dan branch baseline bersih sudah diverifikasi. Helper grid 15×11 cocok dengan seluruh 165 titik persilangan pada file Library Task1_Paper_Surface_Grid_Reference.webp.
- m2/task1-paper-surface-rebuild-20270102 adalah baseline referensi yang dibekukan, bukan branch kerja.
- m2/task1-approach-b-artwork-mesh-20270102 adalah branch uji terisolasi untuk pendekatan B. Belum ada implementasi atau validasi di dalamnya.
- archive/rejected-m2-task1-attempt-20270102 dan m2/engine-player-foundation-20270101 adalah percobaan lama yang dilarang menjadi sumber implementasi.
- Source aplikasi main dan M1 tidak boleh diubah.

## Perilaku produk yang wajib dipertahankan

- Setelah semua slot satu lembar Free/Small selesai dicetak, printhead/rakitan kembali ke standby. Sesudah return selesai, lembar feed satu kali.
- Kartu terakhir yang dicetak pada lembar tersebut tetap terlihat dan berhenti di muka curl, di dalam kotak oranye. Tepi paling atas kartu tidak boleh melewati batas atas kotak (sekitar Y=1300).
- Kartu-kartu sebelumnya yang berada di bawah/di belakang kartu terakhir bergerak bersama lembar ke arah body, tertutup secara progresif, lalu menghilang di balik body printer.
- Jangan membuat seluruh lembar/kartu menghilang sekaligus. Jangan membuat kartu terakhir ikut hilang. Tidak ada lengkungan balik keluar pada akhir jalur.
- Kartu mengikuti kontur curl dan tidak terlihat seperti stiker datar, melayang, menembus, atau terdistorsi tidak wajar.

## Pendekatan teknis yang sedang diuji

- Pendekatan B: pertahankan gambar background resmi sepenuhnya utuh sebagai layer statis. Gunakan satu raster artwork transparan yang sudah disiapkan, lalu petakan raster tersebut dengan satu 2.5D textured mesh pada Canvas 2D agar kartu mengikuti perspektif bidang kertas dan curl.
- Pendekatan B masih eksperimen, bukan keputusan final dan bukan persetujuan visual. Uji dahulu dengan grid/pola diagnostik di Tahap 1; artwork Run #53 baru diintegrasikan pada Tahap 2 setelah Tahap 1 diterima.
- Pendekatan B tidak memerlukan clean plate dan tidak boleh mengedit, menghapus, memisahkan, atau membuat ulang gambar statis resmi.
- Jika B gagal memenuhi visual/occlusion, biarkan branch B sebagai rekam jejak gagal. Buat branch pendekatan berikutnya dari SHA baseline d43810d, bukan dari branch eksperimen yang gagal.
- Detail perbandingan pendekatan, batas, dan prosedur branch dicatat di TASK1_APPROACH_EXPERIMENTS.md.

## Performa dan validasi

- Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu jalur gambar, serta cache raster/texture yang sudah di-decode. Jangan decode, komposisi ulang, atau membuat bitmap setiap frame.
- Tidak menambah engine 3D, physics engine penuh, renderer/controller/Ticker kedua, atau efek mahal tanpa bukti kebutuhan.
- Kedua tahap geometri PNG-only. BUILD_APK=false, tanpa [device-eval], dan tanpa klaim performa sebelum pengukuran perangkat pada gate yang sesuai.
- Satu batch implementasi koheren → audit lengkap → satu commit → satu Actions validation. Dokumentasi saja tidak memerlukan Actions.
- PNG untuk persetujuan harus berasal dari painter runtime aktual yang dipakai aplikasi dan seluruh file diperiksa satu per satu.

## Batas proyek

- Pertahankan background resmi, komposisi statis Run #53, layout T1–T6 V3, Gift Large+ V2, Dedication V2, dan geometri/anchor mekanisme v2.
- Task 2/3, M3, dan M4 bukan pekerjaan aktif.
- commonMsgIdVerified=false; Gift LIVE produksi dan auto-print tetap fail-closed.
- Perbarui CURRENT_STATE.md dan dokumen terkait setiap kali status/keputusan berubah. Perubahan dokumentasi saja tidak menjalankan Actions.
