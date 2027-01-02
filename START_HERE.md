# START_HERE — PFP Printer Android

Dokumen pintu masuk untuk chat baru. **Repository adalah sumber kebenaran; jangan mengikuti ringkasan chat yang bertentangan dengan branch dan dokumen aktif.**

Repository: https://github.com/yogaadiari-sys/Printer-Live

## Urutan baca wajib
1. README.md pada branch main — status proyek tingkat atas.
2. START_HERE.md ini — aturan sumber kebenaran dan urutan kerja.
3. ACTIVE_WORK.md — branch aktif, checkpoint, pekerjaan berikutnya, dan bukti validasi.
4. Bagian terkait pada SPEC.md — kebutuhan produk.
5. DECISION_LOG.md — keputusan pengguna yang masih berlaku.
6. M2_MOTION_DESIGN.md dan MECHANISM_MAPPING.md — hanya untuk Task 1 dan geometri mekanisme.
7. TASK1_FREE_SMALL_CURL_INTERPRETATION.md — spesifikasi otoritatif visual whole-sheet curl.

Dokumen eksperimen lama adalah arsip, bukan instruksi implementasi. Jangan ulang diagnosis atau eksperimen yang sudah dibekukan tanpa bukti baru yang spesifik.

## Peta branch
| Branch | Peran |
|---|---|
| main | Source aplikasi M1; jangan mengerjakan M2 langsung di sini. |
| m2/task1-artwork-to-curl-20270102 | Workspace M2 Task 1 baru, dibuat dari main; branch kerja aktif. |
| project-notes | Dokumentasi kanonis di root branch ini. |
| m2/task1-paper-surface-rebuild-20270102 (d43810d) | Baseline eksperimen lama, immutable. Jangan commit/reset. |
| m2/task1-approach-c-paper-surface-first-20270102 (b1dc655) | Eksperimen C dibekukan; jangan lanjutkan/port. |
| Branch B, Run #71, dan archive/rejected | Eksperimen dihentikan/ditolak; jangan lanjutkan/port. |

Verifikasi HEAD aktual setiap branch di GitHub saat chat baru dimulai. SHA di ACTIVE_WORK.md adalah checkpoint, bukan pengganti pemeriksaan live.

## Klarifikasi Task 1 yang wajib diikuti
**Baca TASK1_FREE_SMALL_CURL_INTERPRETATION.md terlebih dahulu. Dokumen itu adalah spesifikasi visual otoritatif Task 1.**
- T1/T2 berisi 4 kartu, T3/T4 5 kartu, dan T5/T6 6 kartu. Semua kartu menempati slot V3 yang telah disetujui sebelum satu lembar penuh menjalani fase curl.
- Yang menggulung secara visual adalah satu lembar beserta satu komposit artwork-nya. Transformasi/pemetaan berlaku ke seluruh raster secara kontinu; bukan loop transformasi untuk setiap kartu.
- Kartu pada posisi/baris atas layout menjadi yang masih terlihat pada curl; kartu di bawahnya berangsur tertutup dan hilang. Jangan memilih kartu berdasarkan slot terakhir/indeks array.
- Ukuran dan proporsi kartu dipertahankan semaksimal mungkin; perspektif harus konsisten dengan kontur kertas/curl. Tidak boleh ada kartu melayang atau muncul di dalam mesin.
- Background, kertas, curl, printer, meja, dan rel tetap diam. Ini ilusi 2D pada artwork, bukan simulasi fisik kertas.
- Preview wajib berupa enam GIF animasi T1–T6 dari lembar penuh ke akhir curl, dibuat dari artwork dan painter nyata. CI bukan penerimaan visual.

## Aturan kerja
- Jangan mengubah source M1 pada main.
- Kerjakan M2 hanya pada branch aktif Task 1.
- Jangan merge seluruh baseline atau branch C. Audit dependensi lalu ambil hanya fondasi M2 yang benar-benar diperlukan.
- Jangan menambah renderer, controller, ticker, queue, consumer, player, atau audio manager paralel.
- Tim menentukan detail teknis; jangan membebankan pilihan Canvas/mesh/algoritme kepada pengguna. Tanyakan hanya bila perilaku produk memang belum jelas.
- Gabungkan perubahan teknis yang saling terkait dalam satu batch yang bisa diuji. Jangan membuat micro-task atau dokumen status baru untuk setiap eksperimen.
- **Sebelum setiap GitHub Actions run, audit WAJIB seluruh diff dan kode yang dibuat/diubah.** Jalankan `git diff --check`, formatter check, analyzer, tes terdampak (dan seluruh suite bila workflow menjalankannya), serta generator/validasi artifact yang akan dipakai. Periksa khusus import, tipe/null-safety, API, async, lifecycle, koordinat, integrasi antar-file, workflow YAML, path trigger, dan lokasi output.
- Jika masih ada error source-level yang bisa diketahui/diperbaiki lokal, jangan jalankan Actions. Perbaiki lalu ulangi preflight. Perubahan setelah preflight membatalkan hasil pemeriksaan sebelumnya.
- Jalankan satu workflow gabungan pada satu SHA final; jangan memicu Actions per file atau percobaan kecil. Setelah failure, baca log, perbaiki semua penyebab, audit lokal ulang, baru satu run berikutnya. Jangan rerun SHA yang sama untuk error kode.
- Perubahan docs-only tidak membutuhkan Actions.
- Preview visual Task 1 harus berupa enam GIF (T1–T6), dengan frame perantara yang cukup. Sertakan contact sheet/still pembanding dan README. GIF wajib menjadi media utama penilaian gerak.
- **Status terbaru:** GIF whole-sheet curl T1–T6 Run #120 sudah diterima pengguna. Baseline runtime Task 1 Free/Small lulus analyzer dan 17 tes pada [Actions run #3](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53331069243), SHA b6160d63e58bf94ee1f16967ba5e603fc33fb958. Workflow menjalankan dart format di workspace runner; artefak formatter belum disalin kembali ke source branch, jadi commit belum dinyatakan strict-format-clean. Ini belum penerimaan visual gerakan printhead/scan/nama/bingkai/return dan belum uji perangkat/audio. Jangan mengulang preview GIF Run #120. Lihat ACTIVE_WORK.md.
- APK **hanya** dibuat saat pengguna perlu meninjau gerakan nyata printer ketika mencetak serta kualitas/sinkronisasi audio di HP. Jangan membuat APK untuk GIF, gambar statis, layout, atau pemeriksaan kode.

## Urutan otoritas
1. Instruksi terbaru pengguna yang eksplisit.
2. SPEC.md dan DECISION_LOG.md.
3. ACTIVE_WORK.md untuk status implementasi.
4. Source, tests, workflow, dan Actions aktual pada branch aktif.
5. Arsip eksperimen dan ringkasan chat.

CI lulus bukan penerimaan visual. Preview statis bukan bukti gerakan sudah benar.
