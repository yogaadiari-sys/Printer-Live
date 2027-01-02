# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small aktif pada branch kerja terpisah. Source aplikasi M1 di `main` dipertahankan; jangan mengerjakan M2 langsung di `main`.

## Arah Task 1 yang berlaku

Klarifikasi eksplisit pengguna 2 Januari 2027: template Free/Gift Small T1/T2 berisi 4 kartu, T3/T4 5 kartu, dan T5/T6 6 kartu. Setelah satu lembar penuh tercetak, **seluruh artwork pada lembar diperlakukan sebagai satu permukaan utuh**. Transformasi curl harus berupa satu pemetaan kontinu untuk satu raster komposit, bukan transformasi kartu satu per satu. Kartu-kartu pada posisi/baris atas layout menjadi bagian yang tetap terlihat pada curl; kartu di bawahnya berangsur tertutup/tergulung dan menghilang. Tidak ada asumsi "kartu terakhir", tidak ada kartu melayang di dalam mesin, dan ukuran kartu tidak boleh mengecil secara arbitrer.

Background resmi, gambar kertas/curl, printer, meja, dan rel tetap diam. Ini ilusi visual 2D pada artwork, bukan simulasi fisik kertas. Perspektif artwork harus mengikuti kontur curl secara seragam dan mempertahankan skala/proporsi kartu semaksimal mungkin.

Spesifikasi terperinci dan aturan anti-salah-tafsir: [TASK1_FREE_SMALL_CURL_INTERPRETATION](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md). Preview penerimaan wajib berupa enam GIF animasi T1–T6 dari artwork/painter nyata, bukan hanya PNG statis.

## Branch

- `main`: source aplikasi M1.
- `m2/task1-artwork-to-curl-20270102`: workspace M2 Task 1 baru, dibuat dari `main`; branch kerja aktif.
- `project-notes`: dokumentasi kanonis.
- `m2/task1-paper-surface-rebuild-20270102` @ `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`: baseline eksperimen lama, immutable.
- `m2/task1-approach-c-paper-surface-first-20270102` @ `b1dc65523c87cd22167cab1117c005c4c0981b1a`: eksperimen dibekukan, bukan solusi akhir.
- Branch B, Run #71, dan arsip eksperimen lain yang ditolak tetap disimpan; jangan port atau hidupkan kembali.

## Baca dokumen

- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [ACTIVE_WORK](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ACTIVE_WORK.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [MECHANISM_MAPPING](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md)
- [ARCHIVE_TASK1_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ARCHIVE_TASK1_EXPERIMENTS.md)

## Status eksperimen lama

- Run #82: formatter/analyzer dan 33 tes lulus; idle pixel reconstruction MAE 0.262744086808187, P95=1, P99=1, max=20. Ini hanya validasi idle teknis.
- Run #83: formatter/analyzer/tes/artifact lulus, tetapi hanya menggeser sampling UV pada mesh layar yang tetap. Siluet, batas curl, dan occlusion tidak bergerak. Bukan solusi artwork-to-curl.
- Detail sejarah: [ARCHIVE_TASK1_EXPERIMENTS.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ARCHIVE_TASK1_EXPERIMENTS.md).

## Langkah berikutnya

Task aktif: ganti transformasi slot-per-slot dengan satu pemetaan permukaan global untuk komposit artwork seluruh lembar. Pertahankan posisi V3 T1–T6, tampilkan kartu-kartu posisi atas pada curl, dan biarkan kartu di bawahnya tertutup progresif tanpa kartu melayang atau pengecilan arbitrer. Jangan mengubah source M1 atau menghidupkan eksperimen lama.

Preview penerimaan Task 1 wajib berupa enam GIF animasi T1–T6 dari painter Canvas dan artwork Free/Small nyata, dari lembar penuh hingga keadaan akhir curl. Sertakan still 0/50/100%, contact sheet, dan README sebagai pendamping. PNG statis bukan pengganti GIF. APK hanya dibuat pada gate ketika pengguna diminta menguji gerakan/audio aktual di perangkat.

## Batas arsitektur

Satu Canvas renderer, satu controller/timebase/Ticker, satu artwork pipeline, satu player/decoder, dan satu audio manager. Tidak ada simulasi fisika kertas, renderer/ticker/controller paralel, decode ulang, atau bitmap besar per frame. M1, layout yang disetujui, background resmi, dan geometri mekanisme v2 harus dipertahankan.

Lulus CI bukan penerimaan visual atau bukti performa perangkat.
