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
4. Untuk gerakan printer, baca `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, dan `MECHANISM_MAPPING_v2.json`.
5. Audit source, aset, tes, dan workflow yang benar-benar akan disentuh. Dokumentasi tidak membuktikan fitur sudah ada di source.

## Fungsi tiap catatan
- `CURRENT_STATE.md`: status terkini, bukti terakhir, batas implementasi, dan satu langkah berikutnya. Bukan jurnal harian.
- `SPEC.md`: kebutuhan dan aturan produk yang masih berlaku.
- `DECISION_LOG.md`: keputusan pengguna yang sudah dikunci, keputusan yang ditolak, dan hal yang tidak boleh dibuka ulang.
- `M2_MOTION_DESIGN.md`: arahan gerak tiga task, terutama detail Task 1 yang sedang dikerjakan.
- `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`: geometri mekanik yang disetujui. Gunakan v2; peta v1 sudah salah dan tidak dipakai.

## Aturan kerja penting
- Fokus aktif: M2 Task 1 Free/Gift Small. Jangan membuka Task 2, Task 3, M3, atau M4 kecuali diminta.
- Jangan menanyakan ulang keputusan yang sudah tercatat. Ketidaklengkapan catatan tidak membuktikan pengguna belum pernah menjelaskan sesuatu. Periksa percakapan yang tersedia terlebih dahulu; jangan mengganti penjelasan pengguna dengan rancangan generik.
- Jangan mengubah layout, artwork, geometri, anchor, atau posisi standby yang sudah disetujui.
- Semua lintasan dan parameter gerak runtime harus mengikuti arahan pengguna serta dibuat untuk implementasi baru. Angka dari GIF/studi ilustratif atau eksperimen lama bukan parameter runtime.
- Source M2 sekarang sudah memiliki implementasi baseline Task 1. Jangan mengulang rancangan atau membangun ulang dari nol. Perlakukan angka/runtime di source sebagai provisional sampai dievaluasi pada APK/HP; revisi hanya berdasarkan masalah konkret dan persetujuan bila perubahan berdampak material.
- Pertahankan satu alur mesin cetak: satu queue/consumer saat tahapnya aktif, satu Canvas renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Jangan membuat jalur paralel.
- Kualitas visual dan gerak tidak boleh dikurangi demi menekan RAM/CPU. Ukur performa pada APK dan perangkat sasaran sebelum membuat klaim.
- Setiap Actions run yang mengubah atau memvalidasi gerakan Task 1 wajib menghasilkan APK debug installable dari satu committed source SHA yang sama dengan tes dan PNG bila visual dinilai. Workflow M2 memformat dan meng-commit source sebelum analyzer/test/build; gunakan `VALIDATED_SOURCE_SHA` (bukan menganggap selalu sama dengan trigger SHA). Perubahan dokumentasi saja tidak memerlukan Actions.
- Sebelum Actions, audit seluruh batch, format, import, dependensi, tes, dan workflow. Jalankan satu validasi gabungan yang siap; hindari run kecil/duplikat.

## Catatan kesinambungan
Perbarui `CURRENT_STATE.md` setelah perubahan source atau hasil validasi yang mengubah status. Tambahkan ke `DECISION_LOG.md` hanya keputusan baru yang benar-benar dikunci atau penolakan penting. Jangan menyalin seluruh checkpoint ke banyak dokumen. Jaga catatan singkat, spesifik, dan bebas pengulangan.

Gunakan Bahasa Indonesia yang sederhana. Jelaskan hasil dan blocker secara langsung; jangan meminta pengguna membaca log atau mengulang jawaban yang sudah diberikan.
