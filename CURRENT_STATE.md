# CURRENT_STATE — PFP Printer Android

Tanggal pembaruan: 2 Januari 2027

## Status dan urutan kerja yang berlaku

- Repository resmi: yogaadiari-sys/Printer-Live.
- main: M1, tetap tidak disentuh.
- m2/engine-player-foundation-20270101: branch Task 1 M2.
- project-notes: sumber dokumentasi.
- M1 selesai. M2 Task 1 Free/Gift Small aktif.
- **Prioritas saat ini hanya geometri kertas.** Task 1 dibagi menjadi Tahap A (kertas) dan Tahap B (gerakan mencetak). Tahap B terkunci sampai seluruh A0–A7 selesai dan pengguna menyetujui PNG geometri.
- Rincian langkah, urutan, kriteria lulus, larangan, serta sumber gambar ada di TASK1_PAPER_GEOMETRY.md. Dokumen itu adalah arahan kerja utama untuk subtask ini.

## Repository dan checkpoint kode

- Baseline bersih sebelum implementasi Task 1: 40c493bc9db722150f525aff672908ae596ce8da.
- Branch M2 saat catatan ini dibuat berada di c7b5dc40e565fcdf396fec0b1f28a898472aa5d2 (commit formatter otomatis setelah e49d863). SHA live wajib dicek ulang saat chat berikutnya.
- Percobaan lama pada Run #63 disimpan pada branch arsip archive/rejected-m2-task1-attempt-20270102; jangan digunakan sebagai baseline.
- Perbaikan lifecycle callback awal engine dari evaluasi Run #58 beserta tes regresinya dipertahankan saat pemulihan baseline. Ini bukan implementasi gerakan cetak.
- Source pada branch saat ini masih memuat model delapan penampang yang belum disetujui secara visual dan belum menjadi grid final. Jangan meneruskan atau menganggap angka tersebut benar. Rencana kerja sekarang mengikuti grid referensi pengguna yang disimpan di Library.

## Sumber visual yang dikunci

- Run #53, source 1c76e81c3cde6fbad6103f2888f7cfb4f9922516, diterima untuk **komposisi statis**. Gunakan sebagai pembanding tampilan awal dan artwork. Bukan referensi gerakan.
- Gambar grid utama pilihan pengguna disimpan pada Library: /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp. File WEBP RGB 1536×1536. Gambar ini menggambarkan grid permukaan kertas termasuk bidang depan/curl.
- Pengguna menyetujui gambar tersebut sebagai acuan utama. Pengguna menduga underside curl mungkin perlu lebih menjorok ke dalam, tetapi belum menetapkan kedalaman atau koordinatnya. Hal ini harus dievaluasi dan ditunjukkan pada overlay, bukan langsung dikunci sebagai angka.
- Background resmi 1536×1536, artwork, layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, serta geometri standby/anchor mekanisme v2 tetap dipertahankan.

## Artwork Run #53 — jangan dibuat ulang

- Baseline 40c493 memiliki PrinterArtworkComposer untuk menyiapkan raster artwork transparan 1536×1536.
- PrinterStage menerima background dan preparedArtworkLayer secara terpisah.
- Manfaatkan komposisi/raster artwork Run #53 yang telah diterima; perubahan yang dibutuhkan adalah pemetaan artwork ke permukaan grid yang sama dengan kertas.
- Jangan mendesain ulang foto, ornamen, font, teks, bingkai, rasio, posisi, atau slot kartu. Pada kondisi diam, hasil harus tetap cocok dengan Run #53.
- Artwork dan kertas harus memakai satu koordinat material/transformasi permukaan. Jangan menghasilkan artwork berbeda atau membuat bitmap besar setiap frame.

## Task 1 — Tahap A: geometri kertas (aktif)

Urutan subtask wajib:
1. A0 — bekukan baseline dan sumber visual.
2. A1 — rekonstruksi seluruh grid dari persilangan aktual, termasuk transisi dan underside curl.
3. A2 — pisahkan layer lingkungan statis, kertas, dan bibir curl tanpa mengubah tampilan standby.
4. A3 — bentuk koordinat material dan mesh bersama; kertas kosong/segmen baru dan artwork menggunakan mapping identik.
5. A4 — pasang artwork Run #53 ke mesh tanpa membuat ulang artwork.
6. A5 — bentuk transisi curl, underside yang masuk ke dalam, serta occlusion bibir curl.
7. A6 — hasilkan PNG diagnostik lengkap: grid overlay, detail underside, idle compare, komposit artwork pada beberapa posisi feed, dan sambungan segmen.
8. A7 — minta penilaian pengguna dan perbaiki sampai pengguna menyetujui hasilnya.

Tidak ada gerakan printhead untuk mencetak selama tahap ini. PNG yang menunjukkan kertas/artwork pada beberapa posisi adalah diagnostik geometri/feed, bukan preview animasi cetak.

## Task 1 — Tahap B: gerakan mencetak (BELUM BOLEH DIMULAI)

Baru dimulai setelah A7 disetujui. Perilaku yang sudah dikunci tetap berlaku: satu event satu kartu tuntas, lima sapuan foto/ornamen zig-zag aktif, nama kiri→kanan dengan sedikit stutter, bingkai clockwise, slot acak sekali per lembar, kertas tidak feed antar-kartu, return ke standby sebelum satu feed setelah lembar penuh. Detail lengkap ada di M2_MOTION_DESIGN.md.

## GitHub Actions terakhir

- Run #64, ID 53219021836, dipicu oleh commit e49d863; formatter otomatis membuat validated source SHA c7b5dc40e565fcdf396fec0b1f28a898472aa5d2.
- Run #64 **FAILURE** pada Flutter analyzer, file app/lib/engine/printer_paper_surface_geometry.dart:249, dua error tipe double vs int?. Tes, PNG, dan build APK dilewati. Tidak ada PNG yang valid dari Run #64.
- BUILD_APK=false; tidak ada APK dibuat pada run ini.
- Jangan rerun atau membuat commit koreksi kecil berturut-turut. Sebelum validasi berikutnya, selesaikan rekonstruksi visual, audit source/test/format/import/workflow, lalu satu batch koheren dan satu Actions run.
- Tahap A selalu PNG-only. Jangan menambahkan [device-eval]. APK hanya pada gate evaluasi gerakan aktual di perangkat setelah geometri diterima dan pengguna siap.
- Periksa jumlah run terpicu dan VALIDATED_SOURCE_SHA; semua tes/preview harus berasal dari SHA tervalidasi yang sama.

## Fondasi yang dipertahankan dan batas scope

- Satu PrinterEngineCanvas, satu controller/timebase/Ticker, satu PrinterStage Canvas, satu player/decoder, satu audio manager.
- Jangan mengubah main, M1, artwork/layout, mekanisme standby/anchor v2, Task 2/3, M3, atau M4.
- commonMsgIdVerified=false; Gift LIVE produksi dan auto-print tetap nonaktif.
- Video pendamping dan efek suara final belum tersedia. Rekaman LIVE hanya referensi visual.

## Langkah berikutnya

1. Buka TASK1_PAPER_GEOMETRY.md dan ambil referensi grid dari Library path di atas.
2. Rekonstruksi titik grid secara teliti dan hasilkan overlay terhadap background resmi; tampilkan juga crop besar underside curl.
3. Periksa overlay sendiri sebelum menyerahkan ke pengguna. Jangan mengunci koordinat/mesh atau mengubah source runtime sebelum visual overlay diperiksa pengguna.
4. Setelah pengguna menyetujui geometri, lanjutkan subtask berikutnya sesuai urutan A0–A7. Jangan mulai gerakan mencetak sebelum A7 disetujui.

