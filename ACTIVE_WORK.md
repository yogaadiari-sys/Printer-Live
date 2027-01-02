# ACTIVE_WORK — PFP Printer Android

Checkpoint terakhir: setelah Actions run #3 selesai pada 2027-01-02T17:21:40Z.
Repository adalah sumber kebenaran. Catatan ini memisahkan hasil yang sudah diterima dari pekerjaan implementasi yang masih harus dilakukan.

## Status ringkas

- **M1 selesai.** Pertahankan source aplikasi M1 pada branch `main`; jangan mengerjakan M2 langsung di sana.
- **M2 masih berlangsung — Task 1 Free/Gift Small.**
- **Subdeliverable visual artwork-to-curl Task 1: DITERIMA pengguna pada 2 Januari 2027**, berdasarkan enam GIF T1–T6 pada Run #120. Persetujuan ini menetapkan hasil visual whole-sheet curl sebagai baseline yang diterima. Jangan mengulang preview atau membuka kembali desain ini tanpa bug konkret/perubahan perilaku yang memang membutuhkan penilaian visual ulang.
- **Task 1 secara keseluruhan BELUM selesai.** Baseline runtime pertama kini tersedia dan lulus CI pada SHA b6160d63e58bf94ee1f16967ba5e603fc33fb958, tetapi gerakan printhead/scan/nama/bingkai/return belum diterima secara visual atau diuji performanya di HP. Audio manager, player/catalog M2, dan gate device-eval juga belum selesai. Persetujuan GIF hanya menerima perilaku visual artwork-to-curl.
- Task 2 Gift Large+ dan Task 3 Dedication **belum dimulai**; tunggu Task 1 runtime selesai dan diterima secara keseluruhan.
- M3 queue/consumer produksi, integrasi LIVE/auto-print, UI impor video M4, dan APK release belum menjadi pekerjaan aktif.
- APK belum dibuat. APK hanya diperlukan pada gate saat pengguna akan menilai gerakan printer ketika mencetak serta kualitas/sinkronisasi audio melalui HP.

## Repository dan branch

| Item | Branch / SHA | Peran |
|---|---|---|
| Repository | [yogaadiari-sys/Printer-Live](https://github.com/yogaadiari-sys/Printer-Live) | Repository resmi |
| Source M1 | `main` — app source baseline `d588b510fdca233ef6fb659fe047720992bd9477` | Source aplikasi M1; jangan ubah |
| README | `main` — pembaruan dokumentasi terbaru | Hanya status dan petunjuk proyek; bukan perubahan source aplikasi |
| Workspace M2 | `m2/task1-artwork-to-curl-20270102` @ `b6160d63e58bf94ee1f16967ba5e603fc33fb958` | Runtime Task 1 awal; formatter/analyzer/17 tes lulus pada Actions run #3 |
| Dokumentasi | `project-notes` | Catatan kanonis; verifikasi HEAD live saat memulai chat baru |
| Baseline lama | `m2/task1-paper-surface-rebuild-20270102` @ `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` | Immutable; jangan port |
| Eksperimen C | `m2/task1-approach-c-paper-surface-first-20270102` @ `b1dc65523c87cd22167cab1117c005c4c0981b1a` | Dibekukan; jangan port |

Branch B, Run #71, baseline lama, eksperimen C, dan hasil dari repository/akun lama yang ditangguhkan hanya merupakan sejarah. Jangan menghidupkan kembali atau mem-port kode tersebut.

## Penerimaan visual Task 1 — Run #120

**STATUS: DITERIMA PENGGUNA**

- [GitHub Actions Run #120](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747) — **SUCCESS** pada SHA `23a1e20666fec4623f28e6c30221b7e675978985`.
- Artifact: [`pfp-task1-whole-sheet-curl-gifs-120`](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747/artifacts/18474209338), ID `18474209338`, ukuran 41,530,698 bytes.
- SHA-256 ZIP: `82297e6f20777fe02f88f0651af08de9b737383e382ad713ebc3519ce939e939`.
- Isi yang diverifikasi: 6 GIF T1–T6 (17 frame, 768×768, loop, 90 ms/frame), 18 still PNG 1536×1536 (0/50/100%), satu contact sheet PNG 1536×3264, dan README; total 26 file.
- Formatter, whitespace check, analyzer, seluruh Flutter test, render enam template, perakitan/validasi GIF, dan upload artifact berhasil.
- Pengguna menyatakan setuju setelah melihat hasil Run #120 pada 2 Januari 2027. **Status visual whole-sheet curl: diterima.**
- Batas penerimaan: gerak artwork satu lembar, perspektif/pelebaran, kontur curl tetap, kartu bawah tertutup progresif, dan bagian kartu posisi atas tersisa pada muka curl. Penerimaan ini tidak mengesahkan detail runtime gerakan mekanik atau kualitas audio/perangkat.
- Timing preview 17 × 90 ms adalah parameter GIF preview, bukan durasi runtime yang disetujui. Jangan menyalinnya menjadi timing gerakan aplikasi.

### Run historis yang tidak boleh disalahartikan

- [Run #119](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320485720) — FAILURE pada SHA `e028e6df496794e95930cafe876fdbfccdeafd33`; satu assertion tes salah mengharuskan pusat kartu atas masih terlihat sampai frame akhir. Tes diperbaiki sebelum Run #120. Ini bukan status source saat ini.
- [Run #118](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320381544) — SUCCESS pada SHA sebelumnya `ab044eb6ef296262a07384e96254591f5015ea39`; preview kandidat, superseded oleh artifact Run #120.
- Run #116–#117: kegagalan analyzer/format yang tercatat sebagai pelajaran preflight. Run #114–#115: analyzer membaca salinan file Dart di direktori build. Jangan mengulang SHA gagal tersebut.

## Aset dan referensi kerja

- Folder aset kerja yang disediakan pengguna: Library ChatGPT `/PFP Printer - Aset APK Baru`. Gunakan background statis resmi, empat PNG mekanisme v4, paket artwork Free/Small T1–T6 V3, dan mapping/layout yang sudah disetujui. Aset runtime yang dipakai aplikasi harus berada di repository, bukan bergantung pada Library saat runtime.
- Video referensi gerak: Library root, `Screenrecorder-2026-12-10-05-44-04-957.mp4` (sekitar 4 menit 26 detik). Gunakan untuk menganalisis lintasan dan perilaku mekanisme. Track audio rekaman tersebut bukan sumber efek suara printer.
- Jangan mencari/menarik ulang aset dari Dropbox. Jangan memakai file backing/clean-plate atau aset mekanisme model-generated yang sebelumnya ditolak.

## Status source M2 saat ini

HEAD branch M2: b6160d63e58bf94ee1f16967ba5e603fc33fb958. Implementasi awal Task 1 berada di branch kerja; source M1 pada main tidak diubah.

### Yang sudah tersedia dan lulus tes CI

- RuntimeAssetArchive memuat bundle aset runtime 32 file.
- PrinterArtworkComposer menyiapkan satu raster sheet Free/Small T1–T6 serta metadata geometri tiap slot. Raster tetap satu komposit global; metadata slot hanya untuk klip reveal dan posisi printhead.
- PrinterArtworkToCurl mempertahankan pemetaan perspektif global whole-sheet. Baseline visual Run #120 tetap diterima dan tidak dibuat ulang.
- PrintTimeline memiliki fase artworkSweep, nameSweep, frameTrace, awaitingNextCard, cardTransfer, returnToStandby, dan wholeSheetCurl.
- SingleTickerPrintController berhenti pada batas awaitingNextCard dan melanjutkan timeline yang sama ketika pemanggil memberi sinyal kartu berikutnya. Tidak memakai durasi tunggu tetap atau Ticker kedua.
- Task1FreeSmallRuntime dan Task1FreeSmallFrameResolver menyatukan pose mekanisme, reveal, lampu, return, dan curl. Crossbar mengikuti jarak bore slider; kedua slider mengikuti rel statis yang dipetakan dari background.
- Tiap kartu: lima sapuan aktif L→R/R→L/L→R/R→L/L→R; nama dan footer L→R dengan stutter ringan; bingkai clockwise. Lampu hanya aktif selama fase artwork/name/frame.
- Setelah kartu nonfinal selesai, runtime menunggu event kartu berikutnya. Setelah seluruh slot terisi, rakitan naik di rel, kembali ke tengah standby, lalu satu kali menjalankan curl whole-sheet.
- PrinterEngineCanvas.task1FreeSmall menghubungkan profile/resolver ke Canvas dan controller yang sudah ada.
- Tes mencakup urutan lima sapuan, nama/bingkai, wait event antar-kartu, satu return dan satu curl akhir, phase-gated lamp, geometri mekanisme, penolakan sheet belum penuh, serta komposisi nyata T1 dengan empat slot V3.

### Bukti validasi runtime

- [Actions run #3](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53331069243) — SUCCESS, commit SHA b6160d63e58bf94ee1f16967ba5e603fc33fb958.
- Flutter 3.50.4, flutter pub get, dart format, git diff --check, dan flutter analyze --no-pub lulus; analyzer melaporkan No issues found.
- flutter test --no-pub --exclude-tags=task1-curl-preview: 17 tests passed. Exporter GIF Run #120 sengaja dikecualikan.
- Run sebelumnya: 53330426329 berhenti pada formatter; 53330802243 menemukan impor dart:typed_data yang tidak diperlukan. Penyebab diperbaiki sebelum run #3; jangan ulang SHA gagal.
- Artifact format runner: pfp-task1-runtime-formatted-sources-3, ID 18478353550. Karena Flutter/Dart CLI tidak tersedia lokal, dart format dijalankan pada workspace runner sebelum analyzer/tes; artefak menyimpan snapshot sumber setelah formatter. Formatter mengubah empat dari enam file yang diproses. Jangan mengklaim formatter lokal lulus. Snapshot hasil formatter tersebut belum disalin kembali ke blob source branch; commit source saat ini belum dinyatakan strict-format-clean.
- Semua run runtime memakai BUILD_APK=false. Tidak ada APK dibuat.

### Yang belum selesai / belum diterima

- Review visual lintasan printhead, perubahan tinggi lintasan, hubungan head-slider-crossbar, reveal lima sapuan, stutter nama/footer, bingkai, transfer antar-kartu, return, dan sambungan curl pada seluruh T1–T6.
- Durasi dan kemiringan rel runtime masih kalibrasi awal tim; CI tidak membuktikan gerak natural atau performa HP.
- Audio manager dengan efek natural berlisensi dan pemicu sinkron timeline belum dibuat.
- Player/decoder tunggal 16:9 dan test catalog M2 belum dibuat.
- Gate [device-eval] untuk satu run yang menghasilkan validasi, APK debug, dan PNG diagnostik dari SHA sama belum dibuat.
- APK belum dibuat dan review perangkat belum dilakukan.

## Pekerjaan berikutnya — urutan wajib

### Tahap aktif: review visual dan kalibrasi runtime Task 1

1. Jangan mengulang enam GIF whole-sheet curl Run #120. Pertahankan painter/mapping tersebut; gunakan fase curl final yang sudah ada pada siklus runtime.
2. Tinjau gerak printhead/crossbar-slider pada jalur visual runtime untuk T1–T6. Pastikan lima sapuan benar-benar reveal, head tetap menempel pada batang, slider mengikuti rel, lampu hanya menyala saat cetak, name/footer terbaca bertahap, frame clockwise tanpa jeda, dan tidak ada sapuan balik kosong.
3. Perbaiki masalah lintasan/koordinat/reveal dalam satu batch teknis yang saling terkait. Tambahkan tes untuk perilaku yang ditemukan; jangan memakai angka GIF motion-study lama.
4. Pastikan siklus sheet empat/lima/enam slot mengikuti urutan acak satu kali, menunggu event kartu berikutnya tanpa timer tetap, tidak curl antar-kartu, melakukan return alami sampai standby, lalu curl satu kali.
5. Setelah gerak stabil, implementasikan satu audio manager dengan sumber suara natural dan hak penggunaan jelas. Audio video LIVE bukan efek printer dan tidak boleh ada suara feed kertas fisik.
6. Sediakan satu player/decoder video 16:9 dan test catalog M2 sesuai SPEC. Video test dibisukan; UI impor/pengelolaan video tetap pekerjaan M4.
7. Sebelum review HP, implementasikan gate [device-eval] yang secara eksplisit menghasilkan validasi, APK debug, dan PNG diagnostik relevan dari satu SHA/run. Jangan membuat APK sebelum gate diaudit dan gerak/audio siap dinilai.
8. Minta review pengguna hanya untuk gerakan runtime yang belum diterima. CI sukses atau test desktop bukan penerimaan visual/performa perangkat.

### Setelah Task 1 runtime diterima

- Task 2 Gift Large+ memakai mesin, timeline, Canvas renderer, player/decoder, dan audio manager yang sama.
- Task 3 Dedication memakai fondasi yang sama.
- Setelah Task 1–3 stabil, uji katalog/media dan semua profil sintetis; kemudian lanjut M3 queue/consumer produksi tunggal, M4 integrasi LIVE dan UI impor video, M5 uji performa/perangkat, M6 APK release.

## Batas APK dan status workflow

- GIF/still/contact sheet untuk preview artwork tidak membutuhkan APK.
- APK debug dibuat hanya untuk review gerakan printer saat mencetak dan audio pada HP.
- Workflow M2 saat ini menjalankan formatter, analyzer, test, ekspor GIF, dan upload artifact; `BUILD_APK=false`. Workflow belum memiliki kondisi build berdasarkan `[device-eval]`. **Jangan menganggap menulis marker tersebut sudah menghasilkan APK.**
- Sebelum review perangkat, implementasikan dan audit gate APK secara eksplisit agar satu run menghasilkan validasi, APK debug, dan PNG diagnostik dari SHA yang sama. Jangan build APK untuk eksperimen kode atau preview statis.
- Lingkungan kerja sebelumnya tidak menyediakan Flutter/Dart CLI lokal. Bila toolchain lokal tetap tidak tersedia pada sesi berikut, nyatakan keterbatasan itu; lakukan audit statis dan gunakan satu hosted workflow hanya setelah pemeriksaan yang tersedia selesai. Jangan mengklaim preflight lokal lulus bila tidak dijalankan.

## Aturan kerja wajib

- Baca README pada `main`, START_HERE, dokumen ini, SPEC terkait, DECISION_LOG, M2_MOTION_DESIGN, TASK1_FREE_SMALL_CURL_INTERPRETATION, dan MECHANISM_MAPPING sebelum mengubah source.
- Verifikasi HEAD live branch `main`, `m2/task1-artwork-to-curl-20270102`, dan `project-notes`. Jangan memakai checkpoint chat untuk menggantikan pemeriksaan repository.
- Jangan mengubah source aplikasi M1. Jangan menghidupkan eksperimen/branch yang dibekukan.
- Tim menentukan detail teknis implementasi. Jangan membebankan pemilihan Canvas/mesh/algoritme, lintasan, speed, acceleration, struktur kelas, atau nilai koordinat kepada pengguna. Minta konfirmasi hanya bila perilaku produk benar-benar belum jelas.
- Sebelum setiap GitHub Actions run, audit seluruh diff dan kode yang dibuat/diubah; jalankan `git diff --check`, formatter check, analyzer, tes yang terdampak/seluruh suite yang dipakai, serta validasi generator/output secara lokal bila tool tersedia. Periksa import, null-safety, API, async, lifecycle, integrasi file, koordinat, workflow, dan artifact path.
- Jangan jalankan Actions bila masih ada error source-level yang bisa ditemukan/diperbaiki dengan pemeriksaan yang tersedia. Perubahan setelah preflight membatalkan hasil preflight.
- Gabungkan perubahan yang terkait menjadi satu batch, satu SHA, dan satu workflow run yang diperlukan. Docs-only tidak memakai Actions. Setelah run gagal, baca log, perbaiki seluruh penyebab, audit ulang, lalu baru run berikutnya; jangan rerun SHA yang sama untuk error kode.
- CI sukses bukan penerimaan visual/perangkat. Periksa artifact dan SHA sebelum membagikan.
- Satu queue/consumer produksi, satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, satu audio manager. Tidak ada duplikasi atau paper physics.

## Dokumen otoritatif

- [README.md pada main](https://github.com/yogaadiari-sys/Printer-Live/blob/main/README.md) — status tingkat atas.
- [START_HERE.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/START_HERE.md) — pintu masuk/urutan baca.
- [SPEC.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/SPEC.md) — spesifikasi produk dan milestone.
- [DECISION_LOG.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/DECISION_LOG.md) — keputusan pengguna.
- [M2_MOTION_DESIGN.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/M2_MOTION_DESIGN.md) — gerakan Task 1–3.
- [TASK1_FREE_SMALL_CURL_INTERPRETATION.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/TASK1_FREE_SMALL_CURL_INTERPRETATION.md) — visual whole-sheet curl yang sudah diterima.
- [MECHANISM_MAPPING.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/MECHANISM_MAPPING.md) — geometri mekanisme yang disetujui.
- [ARCHIVE_TASK1_EXPERIMENTS.md](https://github.com/yogaadiari-sys/Printer-Live/blob/project-notes/ARCHIVE_TASK1_EXPERIMENTS.md) — sejarah eksperimen saja, bukan instruksi aktif.
