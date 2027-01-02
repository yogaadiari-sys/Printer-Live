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
| `m2/task1-approach-c-paper-surface-first-20270102` | `fd22b43388493118bb545e5e60d3a683ae2e9cdc` | Branch eksperimen aktif. |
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

## Run #76 dan tiga PNG

- Actions Run #76 ID `53282350372`: SUCCESS; formatter, analyzer, dan 33 tests lulus.
- Commit yang divalidasi `6a3e268888d6c3da8061d82c7c0368ac0f7c20f5f`; workflow sync formatting menghasilkan HEAD branch C `fd22b43388493118bb545e5e60d3a683ae2e9cdc`.
- Artifact `pfp-m2-visual-previews-76`, ID `18458094821`, sekitar 21,7 MB. Folder paper-surface berisi **tiga PNG**:
  - `paper-surface-idle-grid.png` — 1536×1536.
  - `paper-material-unwrapped.png` — 1536×1187.
  - `paper-surface-curl-detail.png` — 1536×536.
- Preview idle tampak selaras dengan bidang/kontur kertas pada background; ini hanya pemeriksaan visual idle, bukan penerimaan feed/curl dinamis.
- Unwrapped texture membawa gradien terang-gelap pencahayaan/bayangan foto yang kuat di bawah/curl. Ini bukan albedo kertas murni. Jangan gunakan langsung sebagai tekstur dasar bergerak karena shadow akan ikut bergerak bersama material.
- APK tidak dibuat: `BUILD_APK=false`, tanpa `[device-eval]`.
- Link run: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53282350372

## Pekerjaan berikutnya — mulai dari sini

**Pisahkan base paper appearance dari pencahayaan/bayangan baked-in, kemudian rekonstruksi idle. Jangan mulai feed dinamis atau artwork dulu.**

1. Audit source C HEAD dan file background resmi serta PNG unwrap. Jangan mengulang audit 165 titik.
2. Identifikasi area kertas datar yang paling sedikit terpengaruh curl/shadow. Ukur warna, grain dan variasinya; jangan menganggap satu crop otomatis mewakili seluruh permukaan.
3. Estimasi dua komponen: (a) base paper texture/appearance, (b) illumination/shading/occlusion map. Satu gambar tidak memisahkan reflectance dan illumination secara unik tanpa asumsi; pilih metode sederhana yang bisa diuji terhadap piksel sumber.
4. Rekonstruksi tampilan idle dari base texture + shading map melalui mesh yang sama. Bandingkan pada mask kertas secara visual dan dengan metrik pixel-difference yang dilaporkan. Hindari seam, ghost, blur, perubahan warna atau tekstur berulang yang tampak.
5. Setelah reproduksi idle memadai, lanjutkan deformasi material dan lighting di bidang datar → transisi → muka curl → underside serta body occlusion tanpa artwork.
6. Ekspor PNG dari painter runtime aktual pada keadaan penting dan periksa setiap file. Tahap 1 baru diminta dinilai pengguna setelah bukti lengkap.

Jangan membuat texture dengan image generation, jangan mengedit background resmi, dan jangan membuat clean plate/meja sintetis tanpa bukti. Jika satu foto tidak cukup memisahkan komponen material/lighting dengan yakin, jelaskan batasnya dan uji kandidat secara terukur; jangan menyajikan tebakan sebagai fakta.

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
