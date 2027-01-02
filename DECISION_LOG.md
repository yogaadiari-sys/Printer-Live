# DECISION_LOG — PFP Printer Android

Dokumen ini berisi keputusan produk yang masih berlaku dan penolakan penting. Status pekerjaan/branch hanya di ACTIVE_WORK.md; spesifikasi lengkap di SPEC.md.

## 1. Milestone dan arsitektur
- Urutan proyek: M1 fondasi → M2 mesin cetak/gerak/media → M3 queue/consumer produksi → M4 integrasi LIVE dan pengelolaan video → M5 uji perangkat → M6 APK final.
- M1 selesai. Fokus aktif M2 Task 1 Free/Gift Small. Task 2 Gift Large+ dan Task 3 Dedication menunggu Task 1 diterima.
- Satu mesin/Canvas renderer/controller-timebase-Ticker/artwork pipeline/player-decoder/audio manager. Satu queue/consumer produksi saat milestone terkait diaktifkan.
- Tim memilih detail teknis sederhana dan terukur; jangan meminta pengguna memilih algoritme atau detail implementasi.

## 2. Tampilan, template, dan mekanisme disetujui
- Ikuti tampilan aplikasi PFP Printer sebelumnya; jangan mengubah UI tanpa alasan nyata dan persetujuan.
- Background resmi 1536×1536 tidak diubah.
- Geometri standby, bounds, anchors, sambungan crossbar-slider-printhead, dan empat aset mekanisme v2 disetujui. Gunakan MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json, bukan peta v1.
- Free/Small T1–T6 V3, Large+ V2, Dedication V2 disetujui; jangan ubah ukuran, posisi, rasio, gap, atau artwork tanpa instruksi.
- Free: 01_free_classic. Pair gift: Small 02_small_rose/03_small_ribbon; Large 04_large_spotlight/05_large_comet; Very Large 06_very_large_emerald/07_very_large_diamond; Super 08_super_ruby_crown/09_super_ruby_flourish. Pilih salah satu dari pair 50:50 sekali saat kartu dibuat dan simpan template ID; duplikasi diperbolehkan.
- 04_large_spotlight: artboard 1640×1500, footer 390 px, Follow baseline 1436 px, Gratitude minimum 96 px.
- Lampu printhead mati saat standby/perjalanan non-cetak; menyala hanya ketika benar-benar mencetak.

## 3. Task 1 — perilaku cetak
- Satu event menyelesaikan satu kartu penuh: foto profil/ornamen → nama/username → bingkai. Setelah selesai tunggu event berikutnya; jangan pindah slot saat kartu masih dicetak.
- Foto/ornamen lima sapuan aktif: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Semua sapuan menghasilkan reveal; tidak ada sapuan balik kosong.
- Nama setelah foto/ornamen, kiri→kanan, sedikit tersendat seperti tulisan; progres monoton dan mengikuti printhead.
- Bingkai terakhir, perimeter clockwise, cepat dan berkesinambungan.
- Layout T1/T2 untuk sheet 4 kartu, T3/T4 untuk 5, T5/T6 untuk 6. Layout dipilih acak 50:50 sekali saat sheet disiapkan dan dikunci selama sheet aktif. Urutan slot diacak sekali per sheet; setiap slot digunakan sekali tanpa mengubah posisi fisiknya.
- Tidak ada fase artwork-to-curl antar-kartu. Setelah semua slot sheet penuh, printhead/rakitan kembali standby; setelah return selesai, jalankan satu fase visual artwork-to-curl.

## 4. Klarifikasi pengguna — ilusi visual artwork-to-curl (2 Januari 2027)
**Background, kertas, curl, printer, meja, dan rel tetap diam. Hanya artwork kartu ditransformasikan untuk membuat ilusi kartu seolah-olah menggulung bersama kertas.**
- Jangan menggerakkan seluruh lembar, paper mesh, atau background. Tidak ada simulasi fisika kertas.
- Transformasi artwork kontinu dari bidang datar melalui transisi kira-kira Y=1220–1300 ke muka curl kira-kira Y=1300–1436.
- Kartu terakhir tetap terlihat dalam kotak oranye muka curl; batas atas sekitar Y=1300 atau lebih ke bawah.
- Kartu sebelumnya yang berada di bawah/di belakang kartu terakhir tertutup badan printer progresif lalu hilang. Jangan menghilangkan semuanya serentak atau menghilangkan kartu terakhir.
- Artwork tidak boleh tampak seperti stiker datar yang hanya digeser, melayang, menembus body, seam, gap, overlap, atau putus perspektif.
- Gunakan Canvas 2D, transformasi artwork, clipping dan occlusion yang sederhana. Background master tidak diubah.
- Occlusion harus memakai bagian badan printer yang benar-benar terlihat pada aset resmi/disetujui. Jangan merekonstruksi lingkungan tersembunyi.
- Tidak diperlukan clean plate/backing/aset lingkungan baru. Aset model-generated tidak disetujui untuk produksi.
- Preview penilaian wajib memperlihatkan artwork nyata, bukan sekadar grid/surface diagnostic.

## 5. Validasi dan APK
- Preview PNG dari painter produksi pada posisi transformasi 0/25/50/75/100%; variasi nyata beberapa pola Free/Small T1–T6 (target semua jika siap, minimal 4–6 kasus). Sertakan contact sheet dan PNG resolusi penuh.
- Lulus CI/analyzer/test bukan penerimaan visual. Preview dinilai pengguna sebelum Task 1 dianggap diterima.
- Preview artwork-to-curl PNG-only, tanpa APK dan tanpa [device-eval].
- APK debug dibuat saat pengguna akan menguji gerakan/audio aktual di HP; satu run menghasilkan APK+PNG relevan dari satu SHA tervalidasi.
- Jangan klaim APK/performa berhasil sebelum artifact dan hasil uji perangkat diperiksa.
- Hindari Actions untuk perubahan docs-only dan eksperimen kecil yang dapat dicegah dengan audit.

## 6. Bisnis, antrean, dan LIVE
- Threshold default harga satu Gift: Small 1–49; Large 50–299; Very Large 300–499; Super 500+ Coins. Pengguna dapat mengubah batas lewat Pengaturan.
- Harga satuan menentukan tier/prioritas; combo tidak menaikkan harga satu gift.
- Katalog Coins Indonesia hanya menerima pasangan giftId dan harga positif per-unit yang cocok persis; region lain fail-closed; panelPriceVerified=false.
- Queue: Gift berbayar harga satuan tertinggi lebih dahulu; FIFO pada harga sama; Free setelah Gift berbayar yang menunggu; job aktif tidak dipotong.
- Kapasitas queue 1.000 total, maksimal Free 800, cadangan Gift 200. Jika penuh, job baru ditolak tanpa retry otomatis/penghapusan diam-diam.
- Join/Follow/Share/Comment: maksimal satu klaim per viewer/kategori/sesi LIVE. Like satu job setiap 100 total Like termasuk milestone yang terlewati.
- Lima toggle Free independen (Join/Follow/Share/Comment/Like), default OFF. Saat OFF, progres tetap dikonsumsi tetapi tidak membuat job/retroaktif.
- Data identitas mentah penonton dan teks komentar tidak keluar dari adapter; gunakan pseudonim yang disepakati.
- PirateTok 0.2.1 berada dalam adapter; engine/queue/UI hanya memakai model internal.
- commonMsgIdVerified=false wajib tetap sampai replay/stabilitas ID dibuktikan dan gate terpisah disetujui. Selama false, Gift LIVE tidak membuat PrintJob dan auto-print tetap nonaktif.

## 7. Video dan audio
- Video pendamping file pengguna yang diimpor/dikelola lewat Pengaturan pada M4 dan disimpan lokal; bukan konten permanen bawaan APK.
- Satu player/decoder aktif. Video default saat idle/Free; video tier berganti saat Gift benar-benar aktif. Audio video dibisukan.
- Profil impor disetujui: MP4/H.264 AVC Baseline, 16:9, 1280×720, 30 fps, target sekitar 2 Mbps; AAC-LC opsional. Non-16:9 memakai contain/letterbox; tanpa transcode otomatis.
- Suara printer natural dan sinkron. Rekaman LIVE bukan aset efek suara. Jangan menambahkan suara feed kertas yang menyiratkan kertas fisik bergerak.

## 8. Keputusan ditolak/dibekukan
- Peta mekanik v1 salah pada sambungan crossbar-slider; gunakan v2.
- Parameter motion_study_only dan GIF eksperimen bukan angka runtime.
- Run #71 translasi grid seragam ditolak visual; bekukan.
- Pendekatan B artwork-preprojected mesh dihentikan; jangan port.
- Pendekatan C paper-surface-first dibekukan setelah Run #83. Run #82 hanya membuktikan idle pixel reconstruction; Run #83 hanya menggeser UV di mesh layar tetap, bukan artwork-to-curl.
- Baseline d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 immutable; bukan workspace kerja baru.
- Jangan memakai source/run/APK dari repository lama atau akun yang ditangguhkan sebagai dasar gerakan.

Status branch/commit/Actions/artifact hanya di ACTIVE_WORK.md. Tambah keputusan hanya jika pengguna mengonfirmasi kebutuhan baru atau menolak hasil yang harus mencegah pengulangan.
