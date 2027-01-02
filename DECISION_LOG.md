# DECISION_LOG — PFP Printer Android

Dokumen ini berisi keputusan produk yang masih berlaku dan penolakan penting. Status pekerjaan/branch hanya di ACTIVE_WORK.md; spesifikasi lengkap di SPEC.md.

## 1. Milestone dan arsitektur
- Urutan proyek: M1 fondasi → M2 mesin cetak/gerak/media → M3 queue/consumer produksi → M4 integrasi LIVE dan pengelolaan video → M5 uji perangkat → M6 APK final.
- M1 selesai; M2 Task 1 Free/Gift Small masih aktif. Whole-sheet curl T1–T6 telah diterima, runtime dasar telah divalidasi, dan APK device-eval gerakan berhasil dibuat/diunggah pada Actions run #5. Gerakan masih menunggu review HP pengguna; audio dan player/catalog M2 belum selesai. Task 2 Gift Large+ dan Task 3 Dedication tetap menunggu penerimaan Task 1 secara keseluruhan. Branch/SHA/run/artifact dan langkah berikutnya hanya dirinci di ACTIVE_WORK.md.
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

## 4. Keputusan eksplisit pengguna — whole-sheet Free/Small curl (2 Januari 2027)

**Koreksi ini menggantikan seluruh interpretasi sebelumnya tentang kartu terakhir dan transformasi per-kartu.** Spesifikasi anti-salah-tafsir wajib dibaca: `TASK1_FREE_SMALL_CURL_INTERPRETATION.md`.

- T1/T2 berisi 4 kartu; T3/T4 berisi 5; T5/T6 berisi 6. Semua kartu berada di slot, ukuran, jarak, orientasi, dan tata letak V3 yang disetujui saat satu lembar penuh selesai dicetak.
- Gerak curl berlangsung satu kali setelah satu lembar penuh tercetak, bukan di antara kartu.
- Satu komposit raster yang memuat semua artwork kartu pada lembar dipetakan sebagai **satu permukaan utuh** dengan satu pemetaan global yang kontinu. Hubungan relatif antarkartu tetap terikat pada lembar. Jangan melakukan loop transformasi kartu satu per satu.
- Kartu-kartu pada posisi/baris bagian atas layout yang masih berada pada sisi curl menjadi kartu yang terlihat pada muka curl. Kartu-kartu di bawahnya berangsur tertutup/tergulung lalu menghilang. Jangan memilih kartu berdasarkan slot terakhir atau indeks array.
- Skala dan proporsi kartu dipertahankan semaksimal mungkin. Perspektif/foreshortening harus mengikuti satu kontur permukaan global secara konsisten, bukan mengecilkan kartu arbitrer atau memaksa masing-masing kartu masuk ke bidang curl.
- Tidak boleh ada kartu melayang di ruang bagian dalam printer, terpisah dari lembar, berpindah sendiri ke mulut printer, atau menembus badan printer.
- Background resmi, kertas/curl pada gambar, printer, meja, dan rel tetap diam. Ini ilusi 2D pada artwork, bukan simulasi kertas bergerak, deformasi fisik lembar, atau paper physics.
- Gunakan satu Canvas renderer/painter. Pemetaan raster boleh ditessellate sebagai bagian dari satu permukaan, tetapi bukan mengikuti batas kartu. Tidak ada renderer/controller/ticker kedua, clean plate, backing baru, atau aset lingkungan model-generated.
- **Preview utama yang wajib dinilai adalah enam GIF animasi T1–T6**, masing-masing dari lembar penuh sampai keadaan akhir curl, memakai artwork V3 nyata dan painter yang digunakan aplikasi. Sertakan still/contact sheet dan README sebagai pendamping. PNG statis bukan pengganti GIF.
- Preview Run #89 dan implementasi pada SHA `b338cd55b8879c92b610e6ac7b3ba5dfb4916ed5` ditolak secara konsep: tiap slot kartu ditransformasikan terpisah dan slot terakhir dipaksa ke curl. Jangan gunakan ulang algoritme atau asumsi tersebut.


## 4.1 Penerimaan preview visual whole-sheet curl — 2 Januari 2027

Pengguna menyatakan setuju terhadap enam GIF T1–T6 yang dihasilkan Run #120 pada SHA `23a1e20666fec4623f28e6c30221b7e675978985`, artifact `18474209338`.

- **Diterima:** satu komposit raster seluruh artwork Free/Small pada satu permukaan global; pelebaran perspektif lembar; kontur curl sesuai background statis; kartu pada posisi atas masih menyisakan bagian terlihat pada muka curl; kartu di bawah tertutup progresif; tidak ada transformasi per kartu.
- Hasil ini menjadi baseline visual yang diterima. Jangan membuat ulang atau membuka ulang penilaian GIF tanpa bug konkret atau perubahan source yang mengubah perilaku visual tersebut.
- Penerimaan ini **hanya** mencakup subdeliverable visual artwork-to-curl. Ini bukan penerimaan seluruh Task 1, lintasan/speed/acceleration printhead, gerak crossbar-slider, return, timeline cetak, audio, performa HP, atau APK.
- Timing GIF 17 frame × 90 ms hanya parameter preview, bukan timing runtime yang disetujui.

## 5. Validasi, efisiensi Actions, dan APK
- Preview visual Task 1 wajib enam GIF animasi T1–T6 dari satu komposit artwork lembar pada painter produksi; sertakan still 0/50/100%, contact sheet dan README. Preview ini GIF-only; tidak memerlukan APK.
- Sebelum setiap GitHub Actions run, audit WAJIB seluruh diff dan kode hasil kerja. Periksa source secara menyeluruh, termasuk import, API, tipe/null-safety, async, lifecycle, koordinat, integrasi antar-file, tes, workflow YAML, path trigger, dan output artifact.
- Jalankan lokal sebelum push: `git diff --check`, formatter check, analyzer, tes terdampak, seluruh test suite bila workflow menjalankannya, serta generator/validasi artifact yang diperlukan. Jangan memindahkan pemeriksaan yang dapat dilakukan lokal ke Actions.
- Jika ada error yang bisa diketahui/diperbaiki lokal, jangan menjalankan workflow. Perbaiki dan ulangi preflight. Setiap perubahan setelah preflight membatalkan hasil pemeriksaan sebelumnya.
- Satukan perubahan terkait dalam satu batch dan satu SHA; jalankan satu workflow gabungan setelah preflight. Docs-only tidak memakai Actions. Jangan menggunakan Actions untuk menguji setiap perubahan kecil atau hipotesis.
- Setelah run gagal, baca log dahulu. Jangan rerun SHA yang sama untuk error kode; perbaiki semua penyebab, preflight ulang, lalu jalankan satu run baru. Retry tanpa perubahan hanya untuk masalah infrastruktur/transien yang terbukti.
- CI sukses bukan penerimaan visual dan bukan bukti performa HP. Artifact harus diperiksa isi, tipe, jumlah, dimensi/frame, unduhan, dan SHA-nya.
- APK debug hanya dibuat ketika pengguna perlu menilai gerakan aktual printer saat mencetak dan/atau kualitas/sinkronisasi audio melalui HP. Bukan untuk GIF, still, layout, atau pemeriksaan kode. Validasi, APK, PNG diagnostik, dan upload harus berasal dari satu SHA dalam satu run.
- Gate [device-eval] sudah diimplementasikan pada workflow M2 dan berhasil dijalankan pada Actions run #5, SHA 00775d130609181c9d6d591976cb5d88ec630f00. APK debug dan PNG diagnostik T1–T6 berasal dari SHA tervalidasi yang sama. APK Run #5 hanya mencakup review gerakan; audio printer belum terintegrasi. Status, ukuran, expiry, dan tautan artifact terkini ada di ACTIVE_WORK.md.
- Jangan klaim APK/performa berhasil sebelum artifact dan hasil uji perangkat diperiksa.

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
