# START_HERE — PFP Printer Android

Dokumen pintu masuk untuk chat baru. **Repository adalah sumber kebenaran; ringkasan chat hanya membantu navigasi dan tidak boleh mengalahkan source/dokumen/Actions yang live.**

Repository resmi: https://github.com/yogaadiari-sys/Printer-Live

## Urutan baca wajib

1. [README.md pada main](https://github.com/yogaadiari-sys/Printer-Live/blob/main/README.md) — status singkat tingkat atas.
2. Dokumen ini — aturan sumber kebenaran, branch, dan urutan kerja.
3. [ACTIVE_WORK.md](ACTIVE_WORK.md) — checkpoint implementasi, SHA, status Actions/artifact, serta langkah berikutnya.
4. Bagian terkait pada [SPEC.md](SPEC.md) — kebutuhan produk dan roadmap.
5. [DECISION_LOG.md](DECISION_LOG.md) — keputusan pengguna dan pendekatan yang ditolak.
6. [M2_MOTION_DESIGN.md](M2_MOTION_DESIGN.md) serta [MECHANISM_MAPPING.md](MECHANISM_MAPPING.md) — rancangan gerak dan geometri.
7. [TASK1_FREE_SMALL_CURL_INTERPRETATION.md](TASK1_FREE_SMALL_CURL_INTERPRETATION.md) — aturan otoritatif visual whole-sheet curl.

Semua dokumen kanonis berada di **root branch project-notes**. Jangan memakai path project-notes/SPEC.md atau project-notes/ACTIVE_WORK.md; branch ini sendiri bernama project-notes.

## Peta branch

| Branch | Fungsi |
|---|---|
| main | Source aplikasi M1; jangan implementasikan M2 di sini. README boleh diperbarui untuk status proyek. |
| m2/task1-artwork-to-curl-20270102 | Workspace source M2 Task 1; checkpoint terakhir terverifikasi SHA 00775d130609181c9d6d591976cb5d88ec630f00. |
| project-notes | Dokumentasi kanonis di root branch ini. Selalu periksa HEAD live setelah pembaruan. |
| m2/task1-paper-surface-rebuild-20270102 @ d43810d | Baseline eksperimen lama, immutable; jangan port. |
| m2/task1-approach-c-paper-surface-first-20270102 @ b1dc655 | Eksperimen C dibekukan; jangan lanjutkan/port. |
| Branch B, Run #71, dan archive/rejected | Eksperimen yang ditolak/dihentikan; sejarah saja. |

Branch source M2 dan main berbeda riwayatnya. Jangan merge/rebase main secara otomatis; audit setiap perubahan dan pertahankan source M1.

## Checkpoint pekerjaan saat pindah chat — 3 Januari 2027

- M1 selesai; M2 Task 1 Free/Gift Small aktif.
- Whole-sheet curl T1–T6 Run #120 telah diterima pengguna. GIF itu tidak perlu dibuat ulang.
- Runtime Task 1 sudah diimplementasikan pada branch M2.
- **APK debug untuk review gerakan sudah berhasil dibangun dan diunggah** melalui [Run #5](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571), source SHA 00775d130609181c9d6d591976cb5d88ec630f00.
- Artifact: [Unduh APK + PNG diagnostik T1–T6](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53333101571/artifacts/18480635975), nama pfp-task1-device-eval-5, ID 18480635975. Tautan kedaluwarsa 9 Januari 2027 17:41:36 UTC.
- APK itu adalah build debug Device Eval. Belum dibuktikan berjalan di HP pengguna dan gerakannya belum diterima.
- APK tersebut **tidak memuat integrasi audio printer**. Jangan menyimpulkan audio sudah diuji atau meminta pengguna menilai audio dari APK ini.
- Task 1 belum selesai; player/decoder 16:9 dan test catalog juga belum selesai. Task 2 Gift Large+ dan Task 3 Dedication belum dimulai.

Rincian teknis, ukuran artifact, dan bukti tes ada di ACTIVE_WORK.md. Chat baru wajib mengecek HEAD live dan status artifact terlebih dahulu.

## Klarifikasi Task 1 yang wajib diikuti

**Baca TASK1_FREE_SMALL_CURL_INTERPRETATION.md.** Dokumen itu mengunci interpretasi visual whole-sheet curl yang telah diterima.

- T1/T2 berisi 4 kartu, T3/T4 5 kartu, T5/T6 6 kartu. Semua kartu mengisi slot V3 yang disetujui sebelum satu lembar penuh memasuki fase curl.
- Yang mendapat transformasi adalah satu komposit artwork seluruh lembar dengan satu pemetaan global kontinu; bukan transformasi satu per satu untuk setiap kartu.
- Kartu di posisi/baris atas layout menjadi bagian yang masih terlihat pada muka curl; kartu di bawah tertutup progresif. Jangan memilih kartu berdasarkan slot terakhir atau indeks array.
- Pertahankan proporsi dan perspektif yang konsisten. Tidak boleh ada kartu melayang atau berpindah sendiri.
- Background, gambar kertas/curl, printer, meja, dan rel tetap diam. Ini ilusi visual 2D pada artwork, bukan simulasi fisik kertas.
- GIF whole-sheet curl Run #120 sudah diterima. Jangan mengulang eksport/review GIF tersebut tanpa bug atau perubahan visual konkret.

## Aturan kerja

- Jangan mengubah source M1 di main. Implementasi M2 hanya di branch aktif Task 1.
- Jangan menghidupkan branch/eksperimen yang dibekukan atau menyalin pendekatan yang sudah ditolak.
- Jangan menambah renderer, controller, ticker, artwork pipeline, player, atau audio manager paralel. Queue/consumer produksi adalah milestone berbeda.
- Tim menentukan detail teknis berdasarkan spesifikasi, aset, pengukuran, dan tes. Jangan meminta pengguna memilih algoritme, struktur class, lintasan, koordinat, speed, acceleration, atau implementasi Canvas/mesh.
- Gabungkan pekerjaan teknis yang saling bergantung dalam satu batch. Hindari micro-task/commit/workflow terpisah tanpa alasan teknis.
- Sebelum GitHub Actions, audit seluruh diff dan semua file yang diubah; periksa import, tipe/null-safety, API, async, lifecycle, koordinat, integrasi file, workflow YAML, trigger, dan lokasi artifact.
- Jalankan formatter check, analyzer, tes, serta pemeriksaan output lokal bila tool tersedia. Bila Flutter/Dart CLI tidak tersedia, katakan jelas bahwa preflight lokal tidak dilakukan; jangan mengklaim lulus.
- Docs-only tidak membutuhkan Actions. Untuk perubahan source, satu batch pada satu SHA dan satu run validasi gabungan adalah default. Jika run gagal, baca log dan perbaiki penyebab sebelum run berikutnya.
- Periksa artifact dan SHA sebelum menyebut deliverable tersedia. CI lulus bukan penerimaan visual/perangkat.

## Urutan otoritas

1. Instruksi terbaru pengguna yang eksplisit.
2. SPEC.md dan DECISION_LOG.md.
3. ACTIVE_WORK.md untuk checkpoint status implementasi.
4. Source, tests, workflow, Actions, dan artifact live pada branch aktif.
5. Dokumen rancangan/arsip dan ringkasan chat.
