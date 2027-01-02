# PFP Printer Android

Repository resmi pembangunan ulang PFP Printer Android.

- Repository: https://github.com/yogaadiari-sys/Printer-Live
- Branch aplikasi utama: main
- Branch implementasi M2: m2/engine-player-foundation-20270101
- Branch dokumentasi: project-notes
- Status: **M1 selesai; M2 aktif dan terpisah dari main.**

## Fokus M2 — 2 Januari 2027

**Task 1 saat ini hanya mengerjakan geometri kertas. Gerakan mencetak dikunci sampai pengguna menyetujui seluruh geometri.**

- Rincian subtask A0–A7, sumber grid, acceptance criteria, serta urutan kerja: TASK1_PAPER_GEOMETRY.md di branch project-notes.
- Baseline kode bersih sebelum implementasi Task 1: 40c493bc9db722150f525aff672908ae596ce8da.
- Run #53, source 1c76e81c3cde6fbad6103f2888f7cfb4f9922516, adalah referensi visual statis yang diterima; bukan referensi gerakan.
- Artwork Run #53 dipertahankan. PrinterArtworkComposer menyiapkan raster transparan 1536×1536 dan PrinterStage menggambar raster tersebut terpisah dari background. Jangan mendesain ulang artwork.
- Gambar grid utama pengguna tersimpan di Library: /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp (WEBP RGB 1536×1536).
- Percobaan grid delapan penampang pada commit e49d863 / formatter c7b5dc4 belum disetujui dan bukan geometri final.
- Percobaan Run #63 disimpan pada branch arsip archive/rejected-m2-task1-attempt-20270102.

## Urutan dan gate

1. Rekonstruksi seluruh grid termasuk underside curl.
2. Pisahkan layer kertas dari lingkungan tanpa mengubah tampilan idle.
3. Buat koordinat material dan mesh bersama untuk kertas, segmen baru, dan artwork.
4. Pasang raster artwork Run #53 tanpa membuat ulang desain.
5. Bentuk transisi curl, underside yang masuk ke dalam, dan occlusion lip.
6. Buat PNG diagnostik penuh, crop detail, dan beberapa posisi geometri/feed.
7. Dapatkan persetujuan pengguna. Setelah itu baru rancang/implementasikan gerakan mencetak Task 1.

Tahap geometri adalah **PNG-only**. Jangan membangun APK atau menambahkan [device-eval] sampai gerakan benar-benar siap untuk dievaluasi di perangkat. Run #64 gagal pada analyzer sebelum tes/PNG; tidak ada APK atau PNG valid dari run tersebut.

## Fondasi dan batas scope

Pertahankan satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, geometri mekanisme standby/anchor v2, dan background resmi tidak diubah. Task 2/3, M3, M4, dan branch main tidak disentuh.
