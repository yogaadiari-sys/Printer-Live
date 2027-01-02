# ACTIVE_WORK — PFP Printer Android

**Pembaruan checkpoint: 3 Januari 2027.** Dokumen ini adalah sumber status implementasi, branch, Actions, artifact, dan pekerjaan berikutnya. Selalu verifikasi HEAD live sebelum mengubah source.

## Status sekarang

- **M1 selesai.** Source aplikasi M1 di main dipertahankan. Jangan mengerjakan source M2 langsung pada main.
- **M2 aktif — Task 1 Free/Gift Small.** Runtime dasar sudah ada pada branch M2 dan telah lulus validasi hosted. Task 1 secara keseluruhan **belum diterima/selesai**.
- **Subdeliverable visual whole-sheet curl T1–T6 sudah diterima pengguna** pada 2 Januari 2027 melalui Run #120. Jangan membuat ulang GIF atau membuka ulang keputusan itu tanpa bug konkret/perubahan visual yang memang membutuhkan pemeriksaan ulang.
- **APK debug Device Eval Task 1 berhasil dibuat, diverifikasi, dan diunggah** pada Run #5, 2 Januari 2027. APK itu disiapkan untuk pengguna menilai gerakan runtime melalui HP. APK belum berarti gerakan sudah diterima atau sudah diuji pada perangkat.
- **Audio belum terintegrasi.** APK Run #5 adalah evaluasi gerakan saja; tidak boleh diklaim memiliki efek suara printer, kualitas audio, atau sinkronisasi audio yang sudah diuji.
- **Player/decoder video 16:9 dan test catalog M2 belum selesai.**
- Task 2 Gift Large+ dan Task 3 Dedication **belum dimulai**. Keduanya menunggu Task 1 Free/Gift Small diterima penuh.
- M3 queue/consumer produksi, integrasi LIVE/auto-print, UI impor video M4, dan APK release bukan pekerjaan aktif saat ini.

## Repository dan branch

| Area | Branch / checkpoint | Aturan |
|---|---|---|
| Repository resmi | [yogaadiari-sys/Printer-Live](https://github.com/yogaadiari-sys/Printer-Live) | Sumber kebenaran tunggal |
| Source M1 | main — HEAD terverifikasi sebelum pembaruan README: 09415d39ec382af579c201b6e5c3df94334b25bc | Pertahankan source M1; hanya README dokumentasi yang boleh diperbarui untuk status proyek |
| Workspace source M2 | m2/task1-artwork-to-curl-20270102 — HEAD terverifikasi: 00775d130609181c9d6d591976cb5d88ec630f00 | Branch implementasi aktif Task 1; Run #5 memakai SHA ini |
| Dokumentasi | project-notes | Semua dokumen kanonis berada di **root branch ini**, bukan di folder project-notes/. Periksa HEAD live setelah sinkronisasi dokumen |
| Baseline eksperimen lama | m2/task1-paper-surface-rebuild-20270102 @ d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Immutable; jangan commit/reset/port |
| Eksperimen C | m2/task1-approach-c-paper-surface-first-20270102 @ b1dc65523c87cd22167cab1117c005c4c0981b1a | Dibekukan; jangan lanjutkan/port |
| Eksperimen lain yang ditolak | Branch B, Run #71, dan arsip archive/rejected | Sejarah saja; jangan hidupkan kembali |

Branch M2 dan main sengaja tidak disatukan. Jangan merge/rebase main secara otomatis hanya karena ada commit dokumentasi yang lebih baru. Audit setiap perbedaan dan pertahankan batas source M1/M2.

## Penerimaan visual yang tetap berlaku — Run #120

- [Actions Run #120](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747) — SUCCESS, SHA 23a1e20666fec4623f28e6c30221b7e675978985.
- [Artifact GIF T1–T6](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747/artifacts/18474209338), artifact ID 18474209338.
- Pengguna menerima enam GIF pada 2 Januari 2027. Cakupan penerimaan hanya whole-sheet artwork-to-curl: satu komposit raster global, perspektif mengikuti kontur curl, kartu bagian atas masih terlihat pada muka curl, kartu di bawah tertutup progresif, dan tidak ada transformasi kartu satu per satu.
- T1/T2 berisi 4 kartu, T3/T4 5 kartu, T5/T6 6 kartu. Ikuti seluruh interpretasi pada [TASK1_FREE_SMALL_CURL_INTERPRETATION.md](TASK1_FREE_SMALL_CURL_INTERPRETATION.md).
- Background, gambar kertas/curl, printer, meja, dan rel tetap diam; ini ilusi 2D pada artwork, bukan simulasi fisik kertas.
- Penerimaan Run #120 **tidak** menerima lintasan printhead/crossbar-slider, reveal scan, penulisan nama, bingkai, return, audio, performa HP, atau Task 1 secara keseluruhan. Timing GIF bukan timing runtime.

## Runtime Task 1 yang sudah tersedia

Source pada branch M2 mencakup fondasi berikut:

- Satu timeline dan satu SingleTickerPrintController; event awaitingNextCard menghentikan progres di batas kartu, lalu sinyal berikutnya melanjutkan timeline yang sama.
- Satu Canvas renderer melalui PrinterEngineCanvas.task1FreeSmall.
- Satu raster sheet Free/Small T1–T6 dengan metadata geometri slot. Whole-sheet curl tetap menggunakan pemetaan global yang diterima pada Run #120.
- Urutan per kartu: lima sapuan artwork aktif L→R, R→L, L→R, R→L, L→R; name/footer L→R dengan stutter ringan; bingkai clockwise.
- Setelah slot penuh, return mekanisme melalui dua tahap lalu satu fase whole-sheet curl.
- Lampu hanya aktif saat fase cetak yang ditetapkan; bukan saat standby, posisi, wait, transfer, return, atau curl.
- APK Device Eval menyediakan pilihan T1–T6 serta variasi Free/Gift Small dan menjalankan jalur sintetis. APK tidak mengaktifkan LIVE, queue/consumer produksi, atau auto-print.

Kode dan tes harus tetap diperiksa langsung; daftar ini menjelaskan cakupan yang telah ditambahkan, bukan bukti penerimaan visual gerak.

## Bukti validasi runtime dan APK — Run #5

<badge>SUCCESS</badge> [GitHub Actions Run #5](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571)

- Workflow: M2 Task 1 runtime validation and device-evaluation APK.
- Branch: m2/task1-artwork-to-curl-20270102.
- Source SHA tervalidasi: 00775d130609181c9d6d591976cb5d88ec630f00.
- Setup Flutter 3.50.4, dependency resolution, formatter runner, git diff --check, dan flutter analyze --no-pub selesai; analyzer melaporkan No issues found.
- Test suite engine: **17 tests passed**.
- Test diagnostik khusus device-eval T1–T6: **1 test passed** dan menghasilkan PNG contact sheet dari production Canvas painter.
- Debug APK berhasil dibuat pada app/build/app/outputs/flutter-apk/app-debug.apk, ukuran **173,751,993 bytes**.
- APK diverifikasi memiliki runtime asset archive assets/pfp_m2_runtime_assets_bundle.zip.
- PNG diagnostik: task1-device-eval-diagnostics.png, ukuran **1,847,554 bytes**.
- File SHA diagnostik menyatakan VALIDATED_SOURCE_SHA=00775d130609181c9d6d591976cb5d88ec630f00, sama dengan source yang diuji dan APK yang dibuat.
- Artifact berhasil diunggah: pfp-task1-device-eval-5, ID 18480635975, ukuran ZIP **94,273,529 bytes**, SHA-256 280038d08bacd4ad021b28cc9c4fb382dcd263d7c410aafb88c69c090a87bdd0.
- [Unduh artifact APK + PNG diagnostik](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571/artifacts/18480635975). Masa simpan 7 hari; waktu kedaluwarsa GitHub: **9 Januari 2027 17:41:36 UTC** (10 Januari 2027 00:41:36 WIB).

**Batas pembuktian Run #5:**
- Run #5 membuktikan APK berhasil dikompilasi, file/asset utama terverifikasi, diagnostik berhasil dirender, dan artifact berhasil diunggah. Run ini tidak membuktikan APK sudah terpasang atau berjalan benar pada HP pengguna.
- APK Run #5 adalah **debug device-evaluation build**, bukan APK release/produksi.
- APK ini hanya untuk penilaian gerakan Task 1. Efek suara printer belum diintegrasikan; jangan meminta pengguna menilai audio dari APK ini.
- CI sukses bukan penerimaan visual atau bukti performa perangkat. Tunggu hasil pemeriksaan pengguna pada HP sebelum menandai gerakan diterima.
- Workflow saat ini menjalankan dart format dalam mode write pada workspace runner sebelum analyzer/test. Jangan menyimpulkan source commit di GitHub telah lolos pemeriksaan formatter strict hanya dari langkah itu. Flutter/Dart CLI lokal tidak tersedia pada sesi sebelumnya, sehingga tidak ada klaim formatter-check lokal. Pada batch source berikutnya, audit dan rapikan seluruh source yang tersentuh lalu pastikan hasil format masuk ke commit; gunakan pemeriksaan format mode check bila tersedia.

## Pekerjaan yang belum selesai

1. **Review gerakan pada perangkat pengguna.** Gunakan APK Run #5 dan periksa alur Free/Gift Small pada seluruh layout T1–T6. Periksa gerakan printhead, hubungan head/slider/crossbar, lima sapuan/reveal, name/footer, bingkai, pause/event antar-kartu, return ke standby, dan satu whole-sheet curl akhir. Catat umpan balik pengguna; jangan menganggap diterima sebelum dikonfirmasi.
2. **Perbaikan gerakan jika ada temuan konkret.** Tim memilih solusi teknis berdasarkan spesifikasi dan bukti. Gabungkan perbaikan yang saling terkait, tambahkan tes, audit penuh, lalu satu Actions run yang relevan. Jangan membuat ulang GIF Run #120 untuk hal yang tidak berubah.
3. **Audio M2.** Implementasikan satu audio manager dengan sumber suara natural dan hak penggunaan jelas; suara mengikuti event timeline yang sama. Tidak ada suara feed kertas fisik. Sesudah integrasi, siapkan APK/device-eval baru bila perlu menilai suara dan sinkronisasi pada HP.
4. **Player/decoder dan test catalog M2.** Satu player/decoder 16:9 dan katalog uji; jangan membuat UI impor/pengelolaan video M4 atau player kedua.
5. Setelah gerakan, audio, dan fondasi media Task 1 diterima penuh, baru mulai Task 2 Gift Large+ dan Task 3 Dedication dengan mesin/timeline/renderer yang sama.

## Aset dan referensi

- Aset kerja yang diberikan pengguna berada di ChatGPT Library /PFP Printer - Aset APK Baru. Aset runtime yang digunakan aplikasi harus dibundel di repository dan tidak boleh bergantung pada Library saat runtime.
- Video referensi mekanisme: Library root, Screenrecorder-2026-12-10-05-44-04-957.mp4. Gunakan sebagai referensi gerak visual/mekanik, bukan sumber audio efek printer.
- Jangan menarik ulang aset dari Dropbox. Jangan memakai clean-plate/backing atau aset mekanisme model-generated yang sebelumnya ditolak.
- Jangan mengambil gerak dari repository/akun lama yang ditangguhkan atau menjadikan Run SCAN #63/#64 sebagai dasar lintasan. Detail gerak runtime harus dibangun dari spesifikasi dan pengukuran yang berlaku pada repository aktif.

## Aturan kerja

- Baca README.md pada main, lalu START_HERE.md, dokumen ini, bagian SPEC yang relevan, DECISION_LOG, M2_MOTION_DESIGN, MECHANISM_MAPPING, dan TASK1_FREE_SMALL_CURL_INTERPRETATION sebelum mengubah source.
- Verifikasi HEAD live main, branch M2, dan project-notes; periksa run/artifact yang relevan. SHA di dokumen ini adalah checkpoint, bukan pengganti pemeriksaan live.
- Jangan mengubah source M1. Kerjakan implementasi M2 hanya pada branch kerja M2.
- Jangan menghidupkan eksperimen/branch yang dibekukan atau mengulang eksperimen gagal yang sudah dicatat.
- Tim menentukan detail teknis implementasi; jangan membebankan pilihan algoritme, Canvas/mesh, lintasan, speed, acceleration, struktur class, atau koordinat kepada pengguna. Tanyakan hanya bila perilaku produk benar-benar belum jelas.
- Gabungkan perubahan yang saling bergantung menjadi satu batch yang dapat diuji. Jangan memecah pekerjaan teknis menjadi micro-task/commit yang tidak memberi manfaat.
- Sebelum Actions, audit seluruh diff/source, workflow, tes, path dan output artifact. Jalankan pemeriksaan lokal yang tersedia; bila Flutter/Dart CLI tidak tersedia, nyatakan keterbatasan dan gunakan hosted run sebagai validasi akhir setelah audit statis.
- Docs-only tidak membutuhkan Actions. Jika run gagal, baca log, perbaiki penyebab, audit ulang, lalu jalankan satu run untuk batch perbaikan.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu artwork pipeline, satu player/decoder, satu audio manager. Queue/consumer produksi baru di milestone berikutnya.
