# START_HERE — PFP Printer Android

## Repository dan branch
- Repository resmi: `yogaadiari-sys/Printer-Live`.
- `main`: aplikasi dan fondasi M1.
- `m2/engine-player-foundation-20270101`: implementasi M2; jangan gabungkan ke `main` tanpa keputusan.
- `project-notes`: dokumentasi proyek.
- Selalu periksa HEAD live. SHA di catatan adalah bukti checkpoint, bukan pengganti pemeriksaan branch saat ini.

## Urutan mulai kerja
1. Periksa branch, HEAD, perubahan terakhir, workflow, dan status Actions secara langsung di GitHub.
2. Baca `CURRENT_STATE.md`.
3. Baca hanya bagian `SPEC.md` dan `DECISION_LOG.md` yang berkaitan dengan pekerjaan.
4. Untuk Task 1, baca `TASK1_PAPER_GEOMETRY.md` terlebih dahulu. Ikuti dua tahap geometri saja; gerakan mencetak menunggu persetujuan kedua tahap. Baca `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, dan `MECHANISM_MAPPING_v2.json` bila relevan.
5. Audit source, aset, tes, dan workflow yang benar-benar akan disentuh. Dokumentasi tidak membuktikan fitur sudah ada di source.

## Fungsi tiap catatan
- `CURRENT_STATE.md`: status terkini, bukti terakhir, batas implementasi, dan satu langkah berikutnya. Bukan jurnal harian.
- `SPEC.md`: kebutuhan dan aturan produk yang masih berlaku.
- `DECISION_LOG.md`: keputusan pengguna yang sudah dikunci, keputusan yang ditolak, dan hal yang tidak boleh dibuka ulang.
- `M2_MOTION_DESIGN.md`: arahan gerak tiga task, terutama detail Task 1 yang sedang dikerjakan.
- `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`: geometri mekanik yang disetujui. Gunakan v2; peta v1 sudah salah dan tidak dipakai.

## Aturan kerja penting
- Fokus aktif: M2 Task 1 Free/Gift Small. Geometri kertas diringkas menjadi dua tahap saja: (1) rekonstruksi grid dan pembentukan permukaan kertas; (2) integrasi artwork Run #53, pemeriksaan sambungan/curl, dan verifikasi PNG sampai disetujui. Gerakan mencetak baru dimulai setelah kedua tahap geometri diterima. Jangan memecahnya lagi menjadi banyak subtask/commit kecil.
- Jangan menanyakan ulang keputusan yang sudah tercatat. Ketidaklengkapan catatan tidak membuktikan pengguna belum pernah menjelaskan sesuatu. Periksa percakapan yang tersedia terlebih dahulu; jangan mengganti penjelasan pengguna dengan rancangan generik.
- Jangan mengubah layout, artwork, geometri, anchor, atau posisi standby yang sudah disetujui.
- Semua lintasan dan parameter gerak runtime harus mengikuti arahan pengguna serta dibuat untuk implementasi baru. Angka dari GIF/studi ilustratif atau eksperimen lama bukan parameter runtime.
- Percobaan geometri Task 1 terbaru belum disetujui dan Run #64 gagal analyzer. Jangan menganggap source geometri saat ini final. APK dan preview PNG Run #58 juga telah DITOLAK pengguna: APK dilaporkan gagal saat dicoba dan PNG dinilai rusak. Jangan menganggap implementasi itu diterima atau memakai preview Run #58 sebagai target visual. Jangan pula membangun ulang seluruh proyek tanpa diagnosis; tunggu penjelasan gejala, cocokkan dengan source/artefak, lalu tentukan perbaikan berdasarkan bukti.
- Pertahankan satu alur mesin cetak: satu queue/consumer saat tahapnya aktif, satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Jangan membuat jalur paralel.
- Kualitas visual dan gerak tidak boleh dikurangi demi menekan RAM/CPU. Ukur performa pada APK dan perangkat sasaran sebelum membuat klaim.
- Tahap geometri kertas Task 1 memakai PNG-only tanpa APK; tahap ini baru selesai setelah persetujuan visual pengguna. APK hanya dibuat pada gate evaluasi gerakan di perangkat ketika pengguna siap. Workflow M2 memformat dan meng-commit source sebelum analyzer/test/preview; gunakan VALIDATED_SOURCE_SHA untuk seluruh hasil. Perubahan dokumentasi saja tidak memerlukan Actions.
- Sebelum Actions, audit seluruh batch, format, import, dependensi, tes, dan workflow. Jalankan satu validasi gabungan yang siap; hindari run kecil/duplikat.

## Checkpoint evaluasi terakhir — Run #58 ditolak pengguna

- Pipeline GitHub Actions Run #58 lulus formatter/analyzer/tes/build pada `VALIDATED_SOURCE_SHA=3040e1516d011c7c53e086d5b8c463f047f968d9`, tetapi ini hanya keberhasilan CI.
- Pengguna telah mengunduh APK Run #58 dan menyatakan APK gagal saat dicoba. Tahap/gejala belum dijelaskan; jangan menebak penyebab atau meminta instal ulang artifact yang sama.
- Pengguna menilai tiga PNG Task 1 Run #58 yang diserahkan sebagai preview `ancur`; ketiganya ditolak sebagai hasil visual dan tidak boleh dipakai sebagai referensi yang diterima.
- Chat lanjutan harus membaca `CURRENT_STATE.md` dan `M2_MOTION_DESIGN.md`, memeriksa HEAD aktual branch M2/workflow/source, lalu menerima penjelasan gejala pengguna dan melakukan diagnosis terarah. Jangan mengulang Run #58, audit M1, desain statis Run #53, atau fondasi yang tidak relevan.

## Catatan kesinambungan
Perbarui `CURRENT_STATE.md` setelah perubahan source atau hasil validasi yang mengubah status. Tambahkan ke `DECISION_LOG.md` hanya keputusan baru yang benar-benar dikunci atau penolakan penting. Jangan menyalin seluruh checkpoint ke banyak dokumen. Jaga catatan singkat, spesifik, dan bebas pengulangan.

Gunakan Bahasa Indonesia yang sederhana. Jelaskan hasil dan blocker secara langsung; jangan meminta pengguna membaca log atau mengulang jawaban yang sudah diberikan.
