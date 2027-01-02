# PFP Printer Android

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

**Status 2 Januari 2027:** M1 selesai. M2 aktif pada branch kerja terpisah \`m2/task1-artwork-to-curl-20270102\`; source aplikasi M1 di \`main\` tetap dipertahankan. Dokumentasi kanonis berada pada branch \`project-notes\`.

## Status pekerjaan saat ini

- **Task 1 Free/Gift Small — visual whole-sheet curl diterima pengguna.** Enam GIF T1–T6 Run #120 pada SHA \`23a1e20666fec4623f28e6c30221b7e675978985\` telah diterima pada 2 Januari 2027. [Run #120](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747) · [Artifact](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747/artifacts/18474209338).
- Penerimaan tersebut **hanya** mencakup tampilan satu lembar artwork yang mengikuti satu pemetaan perspektif dan kontur curl: posisi relatif kartu tetap, bagian kartu atas masih terlihat pada muka curl, bagian bawah tertutup progresif.
- **Task 1 secara keseluruhan belum selesai.** Implementasi gerak mekanik saat mencetak, lima sapuan aktif, nama, bingkai, return ke standby, timeline runtime, sinkronisasi audio, dan review perangkat masih perlu diselesaikan.
- Task 2 Gift Large+ dan Task 3 Dedication belum dimulai; jangan mulai sebelum Task 1 runtime diterima penuh.

## Arah visual whole-sheet curl yang diterima

Template Free/Gift Small T1/T2 berisi 4 kartu, T3/T4 5 kartu, T5/T6 6 kartu. Setelah satu lembar penuh tercetak, seluruh artwork berada pada satu lembar dan mengikuti satu pemetaan global. Tidak ada transformasi kartu satu per satu, tidak ada asumsi "kartu terakhir", tidak ada kartu melayang atau pengecilan arbitrer.

Background resmi, gambar kertas/curl, printer, meja, dan rel tetap diam. Ini ilusi visual 2D pada artwork, bukan simulasi fisik kertas.

Spesifikasi: [TASK1_FREE_SMALL_CURL_INTERPRETATION](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md). Hasil visual yang sudah diterima tidak perlu dibuat ulang kecuali ada bug/perubahan source yang memang mengubah perilaku visual.

## Branch

- \`main\`: source aplikasi M1; jangan mengerjakan M2 di sini. README ini hanya catatan dokumentasi.
- \`m2/task1-artwork-to-curl-20270102\`: workspace source M2 Task 1.
- \`project-notes\`: dokumentasi kanonis.
- \`m2/task1-paper-surface-rebuild-20270102\` @ \`d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65\`: baseline eksperimen lama, immutable.
- \`m2/task1-approach-c-paper-surface-first-20270102\` @ \`b1dc65523c87cd22167cab1117c005c4c0981b1a\`: eksperimen dibekukan; jangan port.
- Branch B, Run #71, dan arsip eksperimen lain yang ditolak hanya sejarah; jangan hidupkan kembali.

## Pekerjaan berikutnya

Lanjutkan **sisa implementasi Task 1**, bukan mengulang pembuatan GIF:

1. Implementasikan profil timeline/runtime dan resolver frame untuk gerak printhead serta crossbar-slider pada satu Canvas engine.
2. Jalankan urutan satu kartu: lima sapuan foto/ornamen aktif; nama/username; bingkai clockwise. Lampu hanya menyala saat benar-benar mencetak.
3. Selesaikan semua slot sheet sesuai V3, tunggu event/kartu berikutnya, lalu setelah sheet penuh kembalikan mekanisme ke standby. Setelah return selesai, jalankan whole-sheet curl yang sudah diterima.
4. Hubungkan suara natural ke event timeline melalui satu audio manager; bangun satu player/decoder 16:9 dan test catalog M2 tanpa UI impor video M4.
5. Uji satu PrintJob sintetis end-to-end. Setelah gerakan dan audio siap dinilai di HP, buat APK debug hanya untuk review gerakan cetak dan kualitas/sinkronisasi audio. APK dan PNG diagnostik harus berasal dari satu SHA tervalidasi dalam satu run.
6. Setelah Task 1 runtime diterima penuh, lanjutkan Task 2 Gift Large+ dan Task 3 Dedication dengan mesin/timeline/renderer yang sama.

## Aturan proyek

- Satu Canvas renderer, satu controller/timebase/Ticker, satu artwork pipeline, satu player/decoder, dan satu audio manager. Tidak ada duplikasi atau paper physics.
- Tidak ada queue/consumer produksi, LIVE atau auto-print pada pekerjaan M2 ini. M3/M4 memiliki tahapnya sendiri.
- Tim menentukan detail teknis implementasi berdasarkan referensi dan pengukuran. Jangan membebankan pilihan algoritme/lintasan/parameter kepada pengguna.
- Sebelum setiap GitHub Actions run, audit seluruh diff/source dan lakukan formatter, analyzer, tes, dan validasi output lokal bila tool tersedia. Jangan gunakan Actions untuk menemukan kesalahan source-level yang bisa dicegah.
- Gabungkan perubahan terkait menjadi satu batch dan satu SHA; docs-only tidak membutuhkan Actions. Jika run gagal, baca log dan perbaiki penyebab sebelum menjalankan run baru.
- **APK hanya dibuat saat perlu review gerakan printer ketika mencetak dan audio melalui HP.** APK tidak digunakan untuk preview GIF atau gambar statis.
- Workflow M2 saat ini belum mengimplementasikan gate \`[device-eval]\`; jangan menganggap marker commit sudah menghasilkan APK.

## Dokumen proyek

- [START_HERE](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md)
- [ACTIVE_WORK](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ACTIVE_WORK.md)
- [SPEC](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md)
- [DECISION_LOG](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md)
- [M2_MOTION_DESIGN](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md)
- [TASK1_FREE_SMALL_CURL_INTERPRETATION](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md)
- [MECHANISM_MAPPING](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md)
- [ARCHIVE_TASK1_EXPERIMENTS](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ARCHIVE_TASK1_EXPERIMENTS.md)

**Lulus CI bukan penerimaan visual atau bukti performa perangkat.** Status implementasi terkini berada di ACTIVE_WORK.md.
