# ACTIVE_WORK — PFP Printer Android

Checkpoint terakhir: **2 Januari 2027, 23:15 WIB**.
Repository adalah sumber kebenaran. Catatan ini memisahkan hasil yang sudah diterima dari pekerjaan implementasi yang masih harus dilakukan.

## Status ringkas

- **M1 selesai.** Pertahankan source aplikasi M1 pada branch \`main\`; jangan mengerjakan M2 langsung di sana.
- **M2 masih berlangsung — Task 1 Free/Gift Small.**
- **Subdeliverable visual artwork-to-curl Task 1: DITERIMA pengguna pada 2 Januari 2027**, berdasarkan enam GIF T1–T6 pada Run #120. Persetujuan ini menetapkan hasil visual whole-sheet curl sebagai baseline yang diterima. Jangan mengulang preview atau membuka kembali desain ini tanpa bug konkret/perubahan perilaku yang memang membutuhkan penilaian visual ulang.
- **Task 1 secara keseluruhan BELUM selesai.** Persetujuan GIF hanya menerima perilaku visual artwork-to-curl. Ini bukan persetujuan atas lintasan/speed/acceleration printhead, gerakan crossbar-slider, return, timing cetak, audio, performa perangkat, ataupun keseluruhan alur cetak.
- Task 2 Gift Large+ dan Task 3 Dedication **belum dimulai**; tunggu Task 1 runtime selesai dan diterima secara keseluruhan.
- M3 queue/consumer produksi, integrasi LIVE/auto-print, UI impor video M4, dan APK release belum menjadi pekerjaan aktif.
- APK belum dibuat. APK hanya diperlukan pada gate saat pengguna akan menilai gerakan printer ketika mencetak serta kualitas/sinkronisasi audio melalui HP.

## Repository dan branch

| Item | Branch / SHA | Peran |
|---|---|---|
| Repository | [yogaadiari-sys/Printer-Live](https://github.com/yogaadiari-sys/Printer-Live) | Repository resmi |
| Source M1 | \`main\` — app source baseline \`d588b510fdca233ef6fb659fe047720992bd9477\` | Source aplikasi M1; jangan ubah |
| README | \`main\` — pembaruan dokumentasi terbaru | Hanya status dan petunjuk proyek; bukan perubahan source aplikasi |
| Workspace M2 | \`m2/task1-artwork-to-curl-20270102\` @ \`23a1e20666fec4623f28e6c30221b7e675978985\` | HEAD source M2 aktif dan tervalidasi Run #120 |
| Dokumentasi | \`project-notes\` | Catatan kanonis; verifikasi HEAD live saat memulai chat baru |
| Baseline lama | \`m2/task1-paper-surface-rebuild-20270102\` @ \`d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65\` | Immutable; jangan port |
| Eksperimen C | \`m2/task1-approach-c-paper-surface-first-20270102\` @ \`b1dc65523c87cd22167cab1117c005c4c0981b1a\` | Dibekukan; jangan port |

Branch B, Run #71, baseline lama, eksperimen C, dan hasil dari repository/akun lama yang ditangguhkan hanya merupakan sejarah. Jangan menghidupkan kembali atau mem-port kode tersebut.

## Penerimaan visual Task 1 — Run #120

**STATUS: DITERIMA PENGGUNA**

- [GitHub Actions Run #120](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747) — **SUCCESS** pada SHA \`23a1e20666fec4623f28e6c30221b7e675978985\`.
- Artifact: [\`pfp-task1-whole-sheet-curl-gifs-120\`](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747/artifacts/18474209338), ID \`18474209338\`, ukuran 41,530,698 bytes.
- SHA-256 ZIP: \`82297e6f20777fe02f88f0651af08de9b737383e382ad713ebc3519ce939e939\`.
- Isi yang diverifikasi: 6 GIF T1–T6 (17 frame, 768×768, loop, 90 ms/frame), 18 still PNG 1536×1536 (0/50/100%), satu contact sheet PNG 1536×3264, dan README; total 26 file.
- Formatter, whitespace check, analyzer, seluruh Flutter test, render enam template, perakitan/validasi GIF, dan upload artifact berhasil.
- Pengguna menyatakan setuju setelah melihat hasil Run #120 pada 2 Januari 2027. **Status visual whole-sheet curl: diterima.**
- Batas penerimaan: gerak artwork satu lembar, perspektif/pelebaran, kontur curl tetap, kartu bawah tertutup progresif, dan bagian kartu posisi atas tersisa pada muka curl. Penerimaan ini tidak mengesahkan detail runtime gerakan mekanik atau kualitas audio/perangkat.
- Timing preview 17 × 90 ms adalah parameter GIF preview, bukan durasi runtime yang disetujui. Jangan menyalinnya menjadi timing gerakan aplikasi.

### Run historis yang tidak boleh disalahartikan

- [Run #119](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320485720) — FAILURE pada SHA \`e028e6df496794e95930cafe876fdbfccdeafd33\`; satu assertion tes salah mengharuskan pusat kartu atas masih terlihat sampai frame akhir. Tes diperbaiki sebelum Run #120. Ini bukan status source saat ini.
- [Run #118](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320381544) — SUCCESS pada SHA sebelumnya \`ab044eb6ef296262a07384e96254591f5015ea39\`; preview kandidat, superseded oleh artifact Run #120.
- Run #116–#117: kegagalan analyzer/format yang tercatat sebagai pelajaran preflight. Run #114–#115: analyzer membaca salinan file Dart di direktori build. Jangan mengulang SHA gagal tersebut.

## Aset dan referensi kerja

- Folder aset kerja yang disediakan pengguna: Library ChatGPT `/PFP Printer - Aset APK Baru`. Gunakan background statis resmi, empat PNG mekanisme v4, paket artwork Free/Small T1–T6 V3, dan mapping/layout yang sudah disetujui. Aset runtime yang dipakai aplikasi harus berada di repository, bukan bergantung pada Library saat runtime.
- Video referensi gerak: Library root, `Screenrecorder-2026-12-10-05-44-04-957.mp4` (sekitar 4 menit 26 detik). Gunakan untuk menganalisis lintasan dan perilaku mekanisme. Track audio rekaman tersebut bukan sumber efek suara printer.
- Jangan mencari/menarik ulang aset dari Dropbox. Jangan memakai file backing/clean-plate atau aset mekanisme model-generated yang sebelumnya ditolak.

## Status source M2 saat ini

Source HEAD \`23a1e20666fec4623f28e6c30221b7e675978985\` berisi:

- \`RuntimeAssetArchive\`: pemuatan bundle aset runtime 32 file.
- \`PrinterArtworkComposer\`: komposisi raster artwork, termasuk sheet Free/Small T1–T6.
- \`PrinterStage\` / \`PrinterStagePainter\`: satu Canvas stage untuk background, artwork dan komponen mekanik.
- \`PrinterArtworkToCurl\`: satu komposit raster whole-sheet dengan pemetaan perspektif global dan permukaan curl; inilah implementasi visual yang dipakai Run #120 dan diterima pengguna.
- \`PrintTimeline\`, \`SingleTickerPrintController\`, \`PrinterEngineCanvas\`, dan \`SyntheticPrintJob\`: kerangka timeline/controller/job sintetis untuk M2.

Yang **belum** ada/selesai pada source tersebut:

- Profil fase runtime dan resolver frame final untuk gerakan cetak Free/Small.
- Integrasi lintasan crossbar-slider dan printhead, lampu aktif hanya saat sapuan cetak, reveal artwork, serta pause antar-kartu.
- Siklus lengkap dari lembar kosong → semua kartu tercetak → return mekanisme ke standby → whole-sheet curl yang sudah diterima.
- Timing runtime yang dikalibrasi dari gerakan mekanik nyata. Nilai dari GIF preview atau motion-study lama bukan angka runtime.
- Satu audio manager dengan sumber efek suara natural/berlisensi dan pemicu yang mengikuti event/fase timeline.
- Satu pemutar video 16:9/decoder dan test catalog slot default/Small/Large/Very Large/Super sesuai cakupan M2.
- APK untuk uji gerak/audio aktual pada perangkat sasaran.

Catatan penting: \`PrinterEngineCanvas\` saat ini menerima \`resolveFrame\` dari pemanggil; jangan menganggap resolver produksi atau profil gerak final sudah tersedia. Enum fase dan tes timeline saat ini masih fondasi/fixture, bukan parameter gerakan yang telah disetujui.

## Pekerjaan berikutnya — urutan wajib

### Tahap aktif: selesaikan Task 1 Free/Gift Small

1. Implementasikan satu profil timeline runtime dan satu resolver frame yang menghubungkan waktu dengan geometri seluruh komponen. Satu timeline tetap menjadi sumber waktu tunggal; gunakan satu renderer, satu controller/Ticker, dan satu pipeline artwork.
2. Integrasikan gerakan mekanik dari posisi standby: crossbar-slider turun mengikuti rel statis dan panjang crossbar mengikuti jarak anchor; printhead bergerak horizontal sepanjang batang. Lampu mati saat standby/perjalanan non-cetak dan menyala hanya ketika benar-benar melakukan sapuan cetak.
3. Implementasikan satu kartu penuh sesuai keputusan: foto/ornamen dengan **lima sapuan aktif** kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan; lalu nama/username kiri→kanan dengan karakter tulisan sedikit tersendat; lalu bingkai terakhir mengitari perimeter clockwise secara cepat dan berkesinambungan. Tidak ada sapuan balik kosong. Artwork yang sudah dicetak tetap terlihat.
4. Setelah satu kartu selesai, tunggu job/kartu berikutnya sesuai urutan slot yang sudah dipilih untuk sheet; jangan menjalankan fase curl antar-kartu dan jangan memindahkan posisi fisik layout.
5. Setelah semua slot pada sheet penuh, kembalikan printhead dan rakitan ke posisi standby dengan gerakan mekanik wajar, bukan teleport. **Return harus selesai sebelum** fase whole-sheet curl yang telah diterima dijalankan satu kali.
6. Hubungkan audio ke event/fase timeline melalui satu audio manager. Pilih sumber suara natural dengan hak penggunaan jelas; efek video LIVE bukan aset suara printer. Jangan menambah suara feed kertas yang menyiratkan kertas bergerak fisik.
7. Sediakan satu test catalog/player 16:9 dengan satu decoder aktif sesuai kebutuhan M2; video fixture bukan konten produk dan audio bawaan video dibisukan. Tidak membuat UI impor/koleksi video (itu M4).
8. Uji satu PrintJob sintetis dari awal sampai akhir pada seluruh variasi Free/Small yang relevan. Pertahankan preview GIF #120 sebagai baseline visual; jangan membuat ulang enam GIF kecuali perubahan source memang mengubah perilaku visual yang telah diterima atau ditemukan bug konkret.

### Setelah Task 1 runtime diterima

- Task 2: Gift Large+ menggunakan mesin, timeline, Canvas renderer dan audio manager yang sama.
- Task 3: Dedication menggunakan fondasi yang sama.
- Selesaikan player/test catalog dan audio manager M2 untuk semua profil, lalu uji alur sintetis end-to-end.
- Ketika gerak cetak dan audio sudah siap untuk dinilai pengguna di HP, siapkan satu gate perangkat: satu run memvalidasi satu SHA dan menghasilkan APK debug serta PNG diagnostik relevan bersama-sama. Pengguna menggunakan APK itu hanya untuk menilai gerakan cetak dan kualitas/sinkronisasi audio.
- Setelah M2 diterima, lanjutkan M3 queue/consumer produksi tunggal; kemudian M4 integrasi LIVE dan UI impor/pengelolaan video; M5 pengujian terpadu/performa perangkat; M6 APK release.

## Batas APK dan status workflow

- GIF/still/contact sheet untuk preview artwork tidak membutuhkan APK.
- APK debug dibuat hanya untuk review gerakan printer saat mencetak dan audio pada HP.
- Workflow M2 saat ini menjalankan formatter, analyzer, test, ekspor GIF, dan upload artifact; \`BUILD_APK=false\`. Workflow belum memiliki kondisi build berdasarkan \`[device-eval]\`. **Jangan menganggap menulis marker tersebut sudah menghasilkan APK.**
- Sebelum review perangkat, implementasikan dan audit gate APK secara eksplisit agar satu run menghasilkan validasi, APK debug, dan PNG diagnostik dari SHA yang sama. Jangan build APK untuk eksperimen kode atau preview statis.
- Lingkungan kerja sebelumnya tidak menyediakan Flutter/Dart CLI lokal. Bila toolchain lokal tetap tidak tersedia pada sesi berikut, nyatakan keterbatasan itu; lakukan audit statis dan gunakan satu hosted workflow hanya setelah pemeriksaan yang tersedia selesai. Jangan mengklaim preflight lokal lulus bila tidak dijalankan.

## Aturan kerja wajib

- Baca README pada \`main\`, START_HERE, dokumen ini, SPEC terkait, DECISION_LOG, M2_MOTION_DESIGN, TASK1_FREE_SMALL_CURL_INTERPRETATION, dan MECHANISM_MAPPING sebelum mengubah source.
- Verifikasi HEAD live branch \`main\`, \`m2/task1-artwork-to-curl-20270102\`, dan \`project-notes\`. Jangan memakai checkpoint chat untuk menggantikan pemeriksaan repository.
- Jangan mengubah source aplikasi M1. Jangan menghidupkan eksperimen/branch yang dibekukan.
- Tim menentukan detail teknis implementasi. Jangan membebankan pemilihan Canvas/mesh/algoritme, lintasan, speed, acceleration, struktur kelas, atau nilai koordinat kepada pengguna. Minta konfirmasi hanya bila perilaku produk benar-benar belum jelas.
- Sebelum setiap GitHub Actions run, audit seluruh diff dan kode yang dibuat/diubah; jalankan \`git diff --check\`, formatter check, analyzer, tes yang terdampak/seluruh suite yang dipakai, serta validasi generator/output secara lokal bila tool tersedia. Periksa import, null-safety, API, async, lifecycle, integrasi file, koordinat, workflow, dan artifact path.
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
