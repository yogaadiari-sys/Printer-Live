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
- **Kertas, curl, printer, meja, rel, dan background resmi tetap diam.** Tidak ada simulasi fisik kertas bergerak, deformasi seluruh lembar, atau physics engine.
- Yang berubah hanya tampilan artwork kartu. Artwork ditransformasikan di Canvas 2D agar **terlihat seolah-olah kartu mengikuti kertas yang menggulung ke area curl**.
- Kartu terakhir tetap terlihat pada muka curl di dalam kotak oranye; tepi atasnya tidak boleh melewati sekitar Y=1300.
- Kartu-kartu sebelumnya tertutup dan hilang secara progresif di balik badan printer.
- Gunakan clipping, perspektif/lengkung artwork, dan occlusion dari bagian badan printer yang memang terlihat pada aset resmi. Background master tidak boleh diedit atau diganti.
- Tidak diperlukan clean plate, backing buatan, atau gambar lingkungan tambahan. Jangan gunakan aset model-generated sebagai backing.
- Preview yang dinilai harus memperlihatkan artwork kartu sebenarnya pada beberapa posisi transformasi, bukan hanya grid, mesh, atau permukaan kertas kosong.

## Aturan kerja
- Jangan mengubah source M1 pada main.
- Kerjakan M2 hanya pada branch aktif Task 1.
- Jangan merge seluruh baseline atau branch C. Audit dependensi lalu ambil hanya fondasi M2 yang benar-benar diperlukan.
- Jangan menambah renderer, controller, ticker, queue, consumer, player, atau audio manager paralel.
- Tim menentukan detail teknis; jangan membebankan pilihan Canvas/mesh/algoritme kepada pengguna. Tanyakan hanya bila perilaku produk memang belum jelas.
- Gabungkan perubahan teknis yang saling terkait dalam satu batch yang bisa diuji. Jangan membuat micro-task atau dokumen status baru untuk setiap eksperimen.
- Preview visual harus memakai artwork Free/Small nyata, dari painter produksi, pada state 0%, 25%, 50%, 75%, dan 100%. Sertakan contact sheet dan PNG resolusi penuh.
- Preview ini PNG-only; APK diperlukan nanti saat pengguna diminta menguji gerakan/audio aktual di perangkat.

## Urutan otoritas
1. Instruksi terbaru pengguna yang eksplisit.
2. SPEC.md dan DECISION_LOG.md.
3. ACTIVE_WORK.md untuk status implementasi.
4. Source, tests, workflow, dan Actions aktual pada branch aktif.
5. Arsip eksperimen dan ringkasan chat.

CI lulus bukan penerimaan visual. Preview statis bukan bukti gerakan sudah benar.
