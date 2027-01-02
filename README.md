# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 3 Januari 2027:** M1 selesai dan source aplikasi di main dipertahankan. M2 Task 1 Free/Gift Small aktif di branch terpisah m2/task1-artwork-to-curl-20270102. Dokumentasi kanonis berada pada branch project-notes, di root branch tersebut.

## Status pekerjaan saat ini

- **Whole-sheet curl Free/Small T1–T6 diterima pengguna.** Enam GIF Run #120 pada SHA 23a1e20666fec4623f28e6c30221b7e675978985 diterima pada 2 Januari 2027. [Run #120](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747) · [Artifact GIF](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747/artifacts/18474209338). Jangan membuat ulang GIF tersebut tanpa bug/perubahan visual konkret.
- **Runtime dasar Task 1 sudah diimplementasikan dan divalidasi pada branch M2.** Lima sapuan artwork, reveal name/footer, bingkai clockwise, jeda event antar-kartu, return mekanisme, dan whole-sheet curl disatukan dalam satu runtime/Canvas.
- **APK debug Device Eval untuk review gerakan sudah berhasil dibangun dan diunggah.** [Unduh APK + PNG diagnostik T1–T6](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571/artifacts/18480635975) · [Actions Run #5](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571). Source SHA: 00775d130609181c9d6d591976cb5d88ec630f00. Artifact bernama pfp-task1-device-eval-5, ID 18480635975; masa simpan 7 hari.
- APK ini adalah **debug build untuk evaluasi gerakan**, bukan APK release/produksi. APK belum dibuktikan terpasang/berjalan pada HP pengguna dan gerakannya belum diterima.
- **Audio printer belum diintegrasikan.** APK Run #5 tidak menyediakan efek suara printer; kualitas dan sinkronisasi audio belum diuji. Jangan gunakan APK ini untuk menyimpulkan audio sudah selesai.
- **Task 1 secara keseluruhan belum selesai.** Review gerakan pada HP, audio manager/sumber suara natural, player/decoder video 16:9, dan test catalog M2 masih harus diselesaikan.
- Task 2 Gift Large+ dan Task 3 Dedication belum dimulai; tunggu Task 1 diterima penuh.

## Arah visual whole-sheet curl yang diterima

T1/T2 berisi 4 kartu, T3/T4 5 kartu, T5/T6 6 kartu. Setelah satu lembar penuh selesai dicetak, satu komposit raster seluruh artwork mengikuti satu pemetaan perspektif global. Kartu pada posisi/baris atas tetap menjadi bagian yang terlihat pada muka curl; kartu di bawah tertutup progresif. Tidak ada transformasi satu per satu per kartu atau pemilihan kartu berdasarkan indeks/slot terakhir.

Background, gambar kertas/curl, printer, meja, dan rel tetap diam. Ini ilusi visual 2D pada artwork, bukan simulasi fisik kertas.

Spesifikasi otoritatif: [TASK1_FREE_SMALL_CURL_INTERPRETATION.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md).

## Branch dan batas kerja

- main: source aplikasi M1. Jangan implementasikan M2 di sini. README ini hanya dokumentasi/status proyek.
- m2/task1-artwork-to-curl-20270102: workspace source M2 Task 1. Checkpoint terakhir terverifikasi: 00775d130609181c9d6d591976cb5d88ec630f00.
- project-notes: dokumentasi kanonis di root branch ini.
- m2/task1-paper-surface-rebuild-20270102 @ d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65: baseline eksperimen lama, immutable.
- m2/task1-approach-c-paper-surface-first-20270102 @ b1dc65523c87cd22167cab1117c005c4c0981b1a: eksperimen dibekukan; jangan port.
- Branch B, Run #71, dan archive/rejected hanya sejarah; jangan hidupkan kembali.

Jangan merge/rebase main ke branch M2 secara otomatis. Audit riwayat dan pertahankan source M1.

## Pekerjaan berikutnya

1. Gunakan APK Run #5 untuk review gerakan Free/Gift Small T1–T6 pada HP. Periksa printhead, head/slider/crossbar, lima sapuan/reveal, name/footer, bingkai, jeda antar-kartu, return ke standby, dan curl akhir. Belum ada penerimaan gerakan perangkat sampai pengguna mengonfirmasi.
2. Jika ada masalah konkret, tim menentukan dan memperbaiki detail teknis berdasarkan spesifikasi/pengukuran; gabungkan perubahan terkait dalam satu batch, audit source, lalu satu Actions run yang sesuai. Jangan ulang GIF Run #120 untuk bagian yang tidak berubah.
3. Selesaikan satu audio manager dengan sumber suara natural dan hak penggunaan yang jelas, serta satu player/decoder 16:9 dan test catalog M2. Audio harus mengikuti timeline yang sama; tidak ada suara feed kertas fisik.
4. Buat APK evaluasi berikutnya hanya ketika audio/gerakan aktual siap dinilai di HP. APK dan PNG diagnostik harus dari satu SHA tervalidasi dalam satu run.
5. Setelah Task 1 diterima penuh, lanjutkan Task 2 Gift Large+ dan Task 3 Dedication dengan mesin, timeline, renderer, player, dan audio manager yang sama.

## Aturan proyek

- Satu Canvas renderer, satu controller/timebase/Ticker, satu artwork pipeline, satu player/decoder, dan satu audio manager. Tidak ada duplikasi atau paper physics.
- Tidak ada queue/consumer produksi, LIVE, atau auto-print pada pekerjaan M2 ini. M3/M4 memiliki tahapnya sendiri.
- Tim menentukan detail teknis implementasi berdasarkan referensi dan pengukuran. Jangan membebankan pilihan algoritme/lintasan/parameter kepada pengguna.
- Sebelum setiap GitHub Actions run, audit seluruh diff/source dan lakukan pemeriksaan format, analyzer, tes, serta validasi output yang tersedia. Jangan gunakan Actions untuk menemukan kesalahan source-level yang bisa dicegah.
- Gabungkan perubahan yang saling terkait menjadi satu batch/SHA dan satu run yang diperlukan. Docs-only tidak membutuhkan Actions. Jika run gagal, baca log dan perbaiki penyebab sebelum run berikutnya.
- **APK hanya dibuat ketika diperlukan untuk review gerakan aktual dan/atau audio pada HP.** APK bukan untuk GIF, gambar statis, atau pemeriksaan kode.

## Dokumen proyek

Dokumen berikut ada di **root branch project-notes**; jangan menambahkan prefix folder project-notes/ pada path GitHub:

- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [ACTIVE_WORK](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ACTIVE_WORK.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [TASK1_FREE_SMALL_CURL_INTERPRETATION](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md)
- [MECHANISM_MAPPING](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md)
- [ARCHIVE_TASK1_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ARCHIVE_TASK1_EXPERIMENTS.md)

**CI sukses bukan penerimaan visual/perangkat.** Status rinci implementasi, validasi, artifact, dan pekerjaan aktif ada di ACTIVE_WORK.md.
