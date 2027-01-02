# START_HERE — PFP Printer Android

## Repository dan branch

- Repository resmi: `yogaadiari-sys/Printer-Live`.
- `main`: source aplikasi M1. Jangan mengubah source M1 atau menggabungkan M2 tanpa keputusan terpisah.
- Branch kerja Task 1 aktif: `m2/task1-grid-canvas2d-clean-20270102`.
- Branch dokumentasi: `project-notes`.
- Branch `m2/engine-player-foundation-20270101` adalah percobaan Task 1 terdahulu; jangan meneruskan atau menyalin model geometri dari sana.
- Selalu periksa HEAD live. SHA yang ditulis di dokumen adalah checkpoint, bukan pengganti pemeriksaan branch aktual.

## Urutan awal untuk setiap chat

1. Periksa branch, HEAD, perubahan terakhir, workflow, Actions run terakhir, dan artifact yang tersedia secara langsung di GitHub.
2. Baca `README.md` pada `main`, lalu dokumen ini dan `CURRENT_STATE.md` dari `project-notes`.
3. Baca `TASK1_PAPER_GEOMETRY.md` untuk pekerjaan Task 1. Baca bagian relevan `SPEC.md` dan `DECISION_LOG.md`; jangan mengulang keputusan yang sudah dikunci.
4. Baca `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, dan `MECHANISM_MAPPING_v2.json` bila menyentuh gerakan atau mekanisme.
5. Audit source, aset, tes, dan workflow aktual yang akan disentuh. Catatan status tidak membuktikan fitur sudah terintegrasi ke aplikasi.

## Kondisi pekerjaan yang wajib dipahami

- M1 selesai. M2 Task 1 Free/Gift Small aktif.
- Task 1 geometri hanya mempunyai **dua tahap besar**:
  1. Rekonstruksi grid dan pembentukan permukaan kertas sampai sambungan, transisi, curl, underside, dan occlusion benar.
  2. Integrasi artwork Run #53 tanpa membuat ulang artwork, lalu verifikasi mapping bersama, proporsi, tekstur, curl, dan occlusion.
- Jangan memecah dua tahap ini menjadi subtask/commit kecil buatan. Periksa bagian teknis sebagai satu batch yang koheren.
- Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima pengguna.
- Tahap geometri memakai PNG-only; jangan membuat APK atau mengaktifkan `[device-eval]`.
- Pengguna tidak perlu menentukan detail teknis implementasi. Tentukan metode teknis yang paling tepat berdasarkan spesifikasi, pertahankan kualitas dan performa, lalu minta persetujuan pengguna hanya pada gate visual yang memang membutuhkan penilaian.
- Jangan menanyakan ulang keputusan produk yang sudah tercatat. Jangan meminta pengguna melakukan Git, terminal, atau pekerjaan teknis yang dapat dijalankan langsung melalui GitHub.

## Status implementasi terbaru

Rujuk `CURRENT_STATE.md`. Fakta penting yang tidak boleh terlewat:
- Branch Task 1 aktif dibuat dari baseline bersih `40c493bc9db722150f525aff672908ae596ce8da`.
- Grid helper Canvas 2D dan tesnya sudah ada di branch aktif. GitHub Actions Run #66 SUCCESS, tetapi hanya membuktikan formatter/analyzer/tes/ekspor preview berhasil.
- Mesh masih berupa helper diagnostik dan translasi vertikal seragam; belum menjadi renderer permukaan kertas yang terintegrasi.
- `PrinterStage` masih memakai background gabungan. Pemisahan layer environment/paper/front-lip belum masuk repository/runtime.
- Karena itu Tahap 1 belum selesai dan belum disetujui. Tahap 2 belum dimulai.
- Run #66 tidak membangun APK. Artifact visual tersedia untuk pemeriksaan, tetapi CI SUCCESS bukan persetujuan visual.

## Aturan teknis dan batas scope

- Pertahankan satu Flutter Canvas 2D; jangan tambah renderer 3D, physics engine, ticker/controller, atau jalur render paralel.
- Lingkungan printer/meja/rel tetap statis. Kertas dan artwork bergerak bersama menuju belakang printer dan tertutup bodi secara bertahap sampai menghilang. Jangan membalikkan kertas keluar ke sisi depan.
- Jaga background resmi, layout yang diterima, artwork Run #53, geometri mekanisme/anchor v2, dan posisi standby.
- Semua lintasan, timing, speed, acceleration, durasi, return, dan parameter gerak runtime harus dibuat untuk implementasi baru serta disetujui sebelum coding gerak. Jangan memakai angka dari GIF studi, APK/run lama, branch percobaan, akun GitHub lama, atau repository lama.
- Jangan mengubah `main`, M1, Task 2/3, M3, atau M4 untuk menyelesaikan Task 1.
- `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.
- Jangan membangun APK sampai pengguna siap menilai gerakan aktual pada perangkat. Jangan menyebut performa ringan tanpa pengukuran di perangkat sasaran.

## Fungsi tiap catatan

- `CURRENT_STATE.md`: snapshot fakta status aktif, HEAD/source, hasil Actions, batas implementasi, dan satu langkah kerja berikutnya.
- `SPEC.md`: kebutuhan produk dan roadmap.
- `DECISION_LOG.md`: keputusan pengguna yang dikunci dan penolakan penting; bukan log harian.
- `TASK1_PAPER_GEOMETRY.md`: spesifikasi dan status dua tahap geometri Task 1.
- `M2_MOTION_DESIGN.md`: keputusan gerakan yang sudah dikonfirmasi serta status kesiapan implementasi gerak.
- `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`: geometri mekanisme/anchor yang disetujui. Jangan gunakan peta v1.

## Setelah pekerjaan

Perbarui `CURRENT_STATE.md` setelah perubahan source atau validasi yang mengubah status. Tambahkan `DECISION_LOG.md` hanya jika ada keputusan pengguna baru atau penolakan penting. Jangan menyalin checkpoint panjang ke semua dokumen. Perubahan dokumentasi saja tidak memerlukan workflow aplikasi.
