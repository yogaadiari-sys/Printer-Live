# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small sedang dikerjakan, tetapi geometri kertas Tahap 1 belum selesai dan belum diterima secara visual. Implementasi Run #71 dinyatakan tidak layak menjadi fondasi final dan akan dibangun ulang dari checkpoint pre-Run #71 setelah audit.

## Sumber kebenaran dan branch

- `main`: source aplikasi M1. Source aplikasi M1 tidak diubah oleh pembaruan dokumentasi ini.
- `project-notes`: seluruh spesifikasi, keputusan, desain, status, dan instruksi kerja.
- Branch `m2/task1-grid-canvas2d-clean-20270102` pada HEAD `826884467a72cf627e6c5b4b949d2344aea39a4d`: menyimpan implementasi Run #71 yang gagal secara visual. Bekukan; jangan menambal atau melanjutkan.
- Checkpoint pemulihan pre-Run #71: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`. Ini bukan baseline kosong: sudah mengandung helper measured grid 15×11 dan tes diagnostik Run #66. Audit helper terhadap grid referensi sebelum reuse.
- Baseline pembanding sebelum helper grid: `40c493bc9db722150f525aff672908ae596ce8da`.
- Branch pemulihan baru belum dibuat. Rencana membuat `m2/task1-paper-surface-rebuild-20270102` dari checkpoint `d43810d` setelah audit read-only dan validasi grid.
- Branch eksperimen/arsip lama bukan sumber implementasi; jangan cherry-pick atau port geometri darinya.

Untuk mulai kerja di chat baru, ikuti [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md) dan [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md).

## Run #71 — hasil teknis bukan penerimaan visual

[GitHub Actions Run #71](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53267999723) berstatus **SUCCESS** untuk formatter, analyzer, dan 30 tes Flutter. Artifact preview `pfp-m2-visual-previews-71` (ID `18453297723`) telah diperiksa.

Hasil visual **tidak diterima**: implementasi menggeser seluruh titik grid dengan translasi Y seragam, bukan mendeformasi satu permukaan menjadi transisi, curl face, dan underside yang masuk ke balik body printer. Clean plate meja sintetis dan pendekatan crop front-lip/occlusion juga belum terbukti benar. Tidak ada APK dari Run #71 dan tidak ada pengukuran performa HP.

**Jangan melanjutkan atau menambal HEAD Run #71.** Detail pemulihan ada di [TASK1_RECOVERY_PLAN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md).

## Metode implementasi yang dipilih

Bangun ulang Tahap 1 memakai **satu 2.5D textured mesh di dalam satu Flutter Canvas 2D**. Titik mesh harus benar-benar berubah posisi berdasarkan koordinat material untuk membentuk satu permukaan kontinu: bidang datar → transisi → curl face → underside yang masuk ke belakang printer dan tertutup body sampai menghilang.

Bukan engine 3D, physics engine penuh, renderer kedua, atau translasi seragam. Cache gambar/tekstur; jangan decode atau membuat bitmap baru pada setiap frame. Hindari alokasi dan efek mahal yang tidak perlu. Jumlah titik mesh harus secukupnya mengikuti grid acuan, bukan dibuat rapat tanpa manfaat. Metode ini dipilih untuk menjaga arsitektur ringan, tetapi performa APK belum terbukti sebelum pengukuran di perangkat.

## Dua tahap geometri — urutan wajib

1. **Tahap 1 — rekonstruksi grid dan pembentukan permukaan kertas.** Termasuk layer environment/paper/front-lip, mapping material, kontinuitas, transisi, curl face, underside, dan occlusion. PNG harus berasal dari painter runtime yang sebenarnya.
2. **Tahap 2 — integrasi artwork statis Run #53.** Jangan gambar ulang artwork. Terapkan mapping yang sama pada kertas dan artwork, lalu verifikasi proporsi, tekstur, seam, curl, underside, dan occlusion melalui PNG.

Tahap 1 harus diterima sebelum Tahap 2. Gerakan mencetak baru dimulai setelah kedua tahap diterima. Kedua tahap geometri memakai PNG-only; **jangan membuat APK dan jangan menggunakan `[device-eval]`**.

## Keputusan yang tetap dipertahankan

- Komposisi statis Run #53 diterima; penerimaan itu bukan persetujuan feed/curl/gerakan.
- Layout Free/Small T1–T6 V3, Gift Large+ V2, Dedication V2, background resmi, serta geometri standby/anchor mekanisme v2 tetap dipertahankan.
- Kertas dan artwork nantinya bergerak bersama ke belakang printer dan tertutup body. Tidak ada lengkungan yang kembali keluar pada akhir grid.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Jangan membuat sistem paralel.
- Parameter gerak runtime dibuat untuk implementasi baru dan mengikuti gate persetujuan yang berlaku.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap fail-closed.
- Task 2/3, M3, dan M4 bukan cakupan aktif.

## M1

M1 menyediakan fondasi konektor PirateTok melalui adapter internal, normalisasi event LIVE, store SQLite, PrintJob Gift/Free, aturan Free Event/Like, lima toggle Free default OFF, kapasitas antrean tersimpan, serta segmentasi logis Free/Small T1–T6 dan Large+ standalone. Jangan memulai queue/consumer produksi M3 atau integrasi LIVE M4 sebelum milestone tersebut.

## Dokumen proyek

- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md)
- [TASK1_RECOVERY_PLAN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_RECOVERY_PLAN.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)
- [TASK1_PAPER_GEOMETRY](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [MECHANISM_MAPPING](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md)
