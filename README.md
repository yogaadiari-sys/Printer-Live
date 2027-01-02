# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 Task 1 Free/Gift Small sedang mengerjakan geometri kertas dalam dua tahap. Tahap 1 baru memiliki fondasi grid/mesh diagnostik; integrasi ke renderer kertas aktual belum selesai dan belum disetujui secara visual.

## Branch dan sumber kebenaran

- `main`: source aplikasi M1. Jangan mengubah source M1 atau menggabungkan pekerjaan M2 tanpa keputusan terpisah.
- `m2/task1-grid-canvas2d-clean-20270102`: branch aktif untuk pekerjaan Task 1. Dibuat dari baseline `40c493bc9db722150f525aff672908ae596ce8da`. HEAD terakhir yang diverifikasi: `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65`.
- `project-notes`: catatan spesifikasi, keputusan, desain gerak, dan status terkini.
- `m2/engine-player-foundation-20270101`: percobaan Task 1 terdahulu. Jangan lanjutkan atau port model geometri percobaan dari branch ini.
- Status aktif dan bukti terbaru selalu lihat [CURRENT_STATE.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md). Mulai chat baru dari [START_HERE.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md).

## Implementasi Task 1 yang sudah diverifikasi

Branch aktif menambahkan:
- `app/lib/engine/printer_paper_surface_grid.dart`: grid 2D terukur pada artboard 1536×1536, 15 baris × 11 kolom, 165 titik kontrol, 140 sel, dan 840 indeks segitiga.
- Lookup koordinat material bilinear, konstruksi mesh Canvas 2D, outline, dan painter diagnostik grid.
- Tes unit untuk grid dan tes ekspor preview PNG.
- Workflow yang memicu validasi pada branch bersih dan mengunggah preview diagnostik.

**GitHub Actions Run #66** — [hasil Run #66](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53226829983) — selesai **SUCCESS** pada 2 Januari 2027. Formatter, Flutter analyze, seluruh tes Flutter, dan ekspor preview PNG lulus. APK dilewati karena `BUILD_APK=false`. Artifact `pfp-m2-visual-previews-66` (ID `18436422321`) diunggah untuk pemeriksaan.

Validasi tersebut belum berarti geometri diterima. Saat ini:
- Mesh hanya menerapkan translasi vertikal seragam melalui `feedOffsetY`; deformasi lengkung/curl dan underside belum dibangun.
- `PrinterStage` masih memakai satu background gabungan berisi printer dan kertas. Mesh grid belum diintegrasikan ke painter.
- Pemisahan layer environment/paper/front-lip belum masuk repository atau runtime archive.
- Belum ada bukti PNG dari painter aktual pada beberapa posisi feed; Tahap 1 belum selesai.
- Tahap 2 integrasi artwork Run #53 belum dimulai.

## Dua tahap geometri — urutan wajib

1. **Tahap 1 — rekonstruksi grid dan pembentukan permukaan kertas.** Integrasikan grid ke satu Canvas 2D yang benar-benar menggambar permukaan kertas. Selesaikan pemisahan layer lingkungan dan kertas, perspektif, koordinat material, kontinuitas segmen, transisi, muka curl, underside yang masuk ke belakang printer, serta occlusion. Hasilnya harus dibuktikan melalui PNG diagnostik dan diterima pengguna.
2. **Tahap 2 — integrasi artwork Run #53 dan verifikasi.** Jangan buat ulang artwork. Terapkan mapping permukaan yang sama pada kertas dan raster artwork, lalu buktikan proporsi, tekstur, sambungan, curl, dan occlusion melalui PNG hingga diterima pengguna.

Kedua tahap geometri memakai validasi PNG-only; jangan membuat APK. Gerakan mencetak baru dimulai setelah kedua tahap diterima pengguna. APK baru diperlukan saat gerakan aktual siap dinilai pada perangkat.

## Keputusan yang tetap dipertahankan

- Komposisi statis Run #53 diterima pengguna; penerimaan itu bukan persetujuan atas feed, curl, atau gerakan.
- Layout Free/Small T1–T6 V3, Large+ V2, Dedication V2, background resmi, dan geometri standby/sambungan mekanisme v2 tidak boleh diubah tanpa instruksi.
- Kertas dan artwork nantinya bergerak bersama menuju belakang printer dan tertutup bodi secara bertahap. Jangan membalik kertas keluar ke sisi depan.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Jangan menambah renderer/physics/controller paralel.
- Semua parameter lintasan gerak runtime dibuat untuk implementasi baru dan mengikuti persetujuan pengguna; jangan menyalin parameter dari GIF studi, Run #58, branch percobaan lama, APK lama, atau repository/akun lama.
- Task 2 Gift Large+, Task 3 Dedication, M3, dan M4 bukan cakupan pekerjaan aktif saat ini.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap fail-closed.

## Fondasi M1

M1 menyediakan konektor PirateTok melalui adapter internal, normalisasi event LIVE, store SQLite, PrintJob Gift/Free, aturan Free Event/Like, lima toggle Free default OFF, kapasitas antrean tersimpan, dan segmentasi logis Free/Small T1–T6 serta Large+ standalone. Segmenter belum dijalankan oleh consumer produksi. Jangan memulai M3/M4 lebih awal.

Dokumen proyek:
- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [CURRENT_STATE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/CURRENT_STATE.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)
- [TASK1_PAPER_GEOMETRY](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_PAPER_GEOMETRY.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [MECHANISM_MAPPING](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md)
