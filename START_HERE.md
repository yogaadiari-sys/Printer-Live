# START_HERE — PFP Printer Android

**Dibaca pertama saat chat baru melanjutkan proyek.** Repository live adalah sumber kebenaran; jangan mengandalkan ringkasan chat bila berbeda dengan branch/commit.

## Urutan pemeriksaan wajib

1. Verifikasi HEAD live `main`, `project-notes`, branch baseline, branch B/C, Run #71 dan arsip.
2. Baca `README.md` pada `main`.
3. Baca `START_HERE.md`, `CURRENT_STATE.md`, `TASK1_APPROACH_EXPERIMENTS.md`, `TASK1_RECOVERY_PLAN.md`, lalu `TASK1_PAPER_GEOMETRY.md` pada `project-notes`.
4. Baca bagian relevan `SPEC.md` dan `DECISION_LOG.md`.
5. Bila menyangkut mekanisme/motion, baca `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, dan `MECHANISM_MAPPING_v2.json`.
6. Audit source, tests, assets, workflow, Actions dan artifact yang relevan sebelum mengubah source. Jangan ulang audit grid atau metode gagal tanpa bukti baru.

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

## Branch/checkpoint pada 2 Januari 2027

| Branch | HEAD | Status |
|---|---|---|
| `main` | `0756163a47c6781f136c67fd1058f1a969e29370` | Source M1 tidak berubah; README status proyek. |
| `project-notes` | Verifikasi live HEAD | Dokumentasi kanonis. |
| `m2/task1-paper-surface-rebuild-20270102` | `d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65` | Baseline bersih immutable. |
| `m2/task1-approach-b-artwork-mesh-20270102` | `dd8b0d237da589741c84a751c2845e6f64ffeee1` | Dihentikan/superseded; jangan dilanjutkan/port. |
| `m2/task1-approach-c-paper-surface-first-20270102` | `bba886f0ffc79fade9f739878683cbf21aad5a29` | Branch eksperimen aktif. |
| `m2/task1-grid-canvas2d-clean-20270102` | `826884467a72cf627e6c5b4b949d2344aea39a4d` | Run #71 ditolak visual; dibekukan. |
| `archive/rejected-m2-task1-attempt-20270102` | `4d6e884303bc26dde3867d6463d2ea55daeb7c33` | Arsip; jangan port. |
| `m2/engine-player-foundation-20270101` | `cd5f5d52ddc61222b4ab3a819a1d17c8b797eb9e` | Percobaan lama; jangan port. |

Baseline `d43810d` bukan baseline kosong: berisi helper grid 15×11 dan tes diagnostik Run #66. Seluruh 165 titik telah dicocokkan terhadap persilangan garis pada referensi asli. Pertahankan data ukur; jangan ulang ukur dari nol.

## Status proyek

- M1 selesai. M2 Task 1 Free/Gift Small aktif.
- Arah aktif adalah **Pendekatan C — paper-surface-first**: selesaikan geometri dan material kertas dulu; artwork menyusul setelah permukaan diterima.
- Branch C sudah berisi fondasi local material coordinates, mesh unwrap/projection, material texture hasil unwrap background resmi, cache shader/mesh, dan integrasi ke satu `PrinterStagePainter`.
- Belum ada artwork kartu pada jalur paper-surface C, deformasi/feed dinamis atau occlusion dinamis yang diterima. Tahap 1 belum selesai/diterima; Tahap 2 belum dimulai.
- Jangan menggunakan raster artwork yang sudah diproyeksikan ke artboard sebagai input geometri Tahap 1. Jangan mengulang pendekatan B.

## Run #76–#78 dan bukti material split

Run #76 (`53282350372`) lulus formatter/analyzer/33 tests; tiga PNG awal tersedia. Idle mapping statis selaras, tetapi unwrap membawa shadow curl.

- Run #77 ID `53287835704` pada commit percobaan gagal di analyzer; lokasi ColorFilter dan dua null assertion diperbaiki pada commit final.
- Run #78 ID `53288015232` pada SHA final: formatter SUCCESS, analyzer SUCCESS (No issues found), dependency resolution SUCCESS; Flutter test 32 passed / 1 failed.
- Tes `reconstructs idle paper from separate base and illumination maps` mencatat MAE RGB `25.504168175245514` (batas <1.5). Rekonstruksi idle BELUM cocok; threshold tidak boleh diturunkan.
- Preview dibuat di runner sebelum assertion, tetapi upload artifact dilewati karena job gagal. Tidak ada PNG Run #78 yang dapat diperiksa.
- APK tidak dibuat (`BUILD_APK=false`); tanpa `[device-eval]`.

Source C sekarang `bba886f0ffc79fade9f739878683cbf21aad5a29`. Implementasi menguji dua texture cache (base high-frequency residual dan low-frequency illumination) pada mesh yang sama. Encoding midpoint `[220,210,190]` hanya headroom numerik, bukan albedo. [Run #76](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53282350372) · [Run #77](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53287835704) · [Run #78](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53288015232).

## Pekerjaan berikutnya — mulai dari sini

**Checkpoint berikutnya: diagnosis pixel reconstruction, bukan lanjut feed/artwork.**

1. Jangan ulang audit 165 titik, Run #76, metode B atau Run #71. Baseline tetap immutable.
2. Isolasi UV/material sampling, alpha/coverage, base-only draw, illumination-only draw, dua-pass compositing dan paper mask. MAE 25.504 belum mengungkap komponen penyebab.
3. Ekspor preview base-only, illumination-only, composite, mask dan source dari `PrinterStagePainter` produksi via `Canvas(PictureRecorder)` dalam `test()` async biasa. Tambahkan nilai pixel sampel di area datar atas/tengah/bawah, transisi dan curl.
4. Pertahankan ambang pixel-difference. Jangan mengubah rumus sebelum penyebab selisih terisolasi.
5. Setelah idle match dan diterima, lanjutkan deformasi, curl shading, underside, feed dan body occlusion tanpa artwork. Tahap2/Run #53 dan gerakan cetak tetap terkunci.

Pemisahan Gaussian sigma 5 saat ini adalah hipotesis frekuensi gambar, bukan pengukuran albedo. Satu foto tidak memisahkan reflectance dan illumination secara unik.

## Aturan tetap

- Setiap metode baru dibuat langsung dari SHA baseline `d43810d`; metode gagal dibekukan, bukan ditambal jadi metode lain.
- Satu Canvas renderer, satu controller/timebase/Ticker, satu pipeline render, cache resource. Tidak ada decode/komposisi bitmap besar setiap frame.
- Tes preview/komposisi/geometri wajib `test()` async biasa dan memanggil `PrinterStagePainter` produksi pada `Canvas(PictureRecorder)`. Jangan gunakan `testWidgets`, `tester.runAsync`, fake scheduler, `pump`, atau `RenderRepaintBoundary.toImage` untuk ekspor PNG; pola widget-test itu berulang kali macet/timeout.
- Widget tests hanya untuk perilaku widget sesungguhnya, seperti lifecycle Ticker/engine atau UI pengaturan.
- Tahap 1/2 PNG-only: `BUILD_APK=false`, tanpa `[device-eval]`, tanpa APK.
- Satu batch koheren → preflight formatter/analyzer/tests/assets/workflow/preview → satu commit → satu Actions validation. Hindari micro-commit dan run berulang.
- CI SUCCESS bukan penerimaan visual atau bukti performa perangkat.
- Jangan membebankan keputusan implementasi teknis ke pengguna. Tentukan berdasarkan bukti; minta persetujuan hanya untuk keputusan produk/perilaku yang belum jelas.
- Jangan ubah source M1/main. Pertahankan background, komposisi Run #53, layout T1–T6 V3, Large+ V2, Dedication V2, serta mekanisme/anchor v2.

## Perilaku produk

Setelah semua slot satu lembar selesai, printhead/rakitan kembali standby lalu satu feed terjadi. Kartu terakhir tetap terlihat dan berhenti di muka curl dalam kotak oranye (batas atas sekitar Y=1300). Kartu-kartu sebelumnya yang berada di bawah/di belakangnya masuk ke balik body, tertutup progresif lalu hilang. Tidak ada lengkungan balik keluar. Gerakan mencetak baru dimulai setelah Tahap 1 dan 2 diterima.
