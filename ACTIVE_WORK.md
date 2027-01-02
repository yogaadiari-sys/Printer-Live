# CHECKPOINT TERBARU — 2 Januari 2027, 23:00 WIB

**Sumber kebenaran:** branch kerja `m2/task1-artwork-to-curl-20270102` HEAD `23a1e20666fec4623f28e6c30221b7e675978985`. Branch `main` tidak disentuh. Kebijakan efisiensi Actions wajib di `SPEC.md` §16, `START_HERE.md`, dan `DECISION_LOG.md` §5.

## Status Actions terbaru
- **Run #118** — [SUCCESS](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320381544), SHA `ab044eb6ef296262a07384e96254591f5015ea39`. Formatter, whitespace check, analyzer, seluruh Flutter tests, frame render, GIF assemble/validation, dan upload berhasil. Artifact `pfp-task1-whole-sheet-curl-gifs-118`, ID `18474243109`, ukuran 41,530,698 bytes. ZIP diperiksa: 6 GIF T1–T6 (17 frames, 768×768, looping, 90 ms/frame), 18 still PNG (1536×1536; 0/50/100%), contact sheet, README.
- Run #118 merupakan preview kandidat; bukan persetujuan visual pengguna. Inspeksi T1 menunjukkan lembar bergerak melebar mengikuti perspektif dan bagian bawah tertutup progresif. Pada frame akhir, hanya bagian dari kartu baris atas yang tetap tampak pada muka curl; pusat kartu sudah tertutup. Gerak waktunya belum dikalibrasi terhadap durasi video secara presisi.
- **Run #119** — [FAILURE](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53320485720), SHA `e028e6df496794e95930cafe876fdbfccdeafd33`. Formatter/analyzer lolos, satu tes geometri whole-sheet gagal; GIF tidak dibuat. Penyebab penambahan tes yang mengharuskan titik pusat dua kartu atas tetap terlihat sampai frame akhir. Persyaratan itu terlalu ketat: yang harus tersisa adalah bagian kartu pada muka curl, bukan seluruh kartu atau pusatnya.
- **Run #120** — [IN PROGRESS](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53321306747), memvalidasi SHA terbaru `23a1e20666fec4623f28e6c30221b7e675978985`. Tes telah dikoreksi untuk memeriksa bagian atas kartu pada koordinat `y=360` tetap terpetakan di curl, sementara titik pusat kartu pada `(535.4,425.2)` dan `(939.3,416.3)` telah melewati batas dan tersembunyi. Belum ada hasil atau artifact sampai run selesai.
- Run #116–#117 mencatat kegagalan analyzer dan format yang seharusnya dicegah preflight. Run #114–#115 memperlihatkan masalah analyzer akibat salinan sumber Dart di dalam direktori build. Semua itu dicatat sebagai kegagalan historis; jangan rerun SHA lama.

## Status source dan batas validasi
- Renderer masih satu komposit raster whole-sheet, satu pemetaan perspektif global, dan satu kontur curl. Source renderer blob `e4b69bb9fde75bfd578eee1a4fdd63df78ab14ee`; test blob saat ini `e7d2491210b687629fff1acb1415594b52bba315`; workflow blob `18c8f14f6e68b4b00ae03e9de3c2ac11b7558fe7`.
- Titik atas pada `y=360` dipetakan ke area curl sekitar `y=1428` pada frame akhir. Titik pusat kartu di `y≈416–425` sudah di balik bibir printer. Ini sesuai perilaku “bagian kartu atas yang masih berada pada sisi curl tetap terlihat; bagian lain tertutup”.
- Lingkungan kerja tidak menyediakan Flutter/Dart CLI lokal. Karena itu formatter/analyzer/test lokal tidak dapat dijalankan di sini. Sebelum run #120, audit statis dan hitung geometri dilakukan; formatter, analyzer, dan tes terkonfirmasi melalui hosted run. Jangan catat preflight lokal sebagai lulus.
- Workflow melakukan formatting pada checkout runner sebelum analyzer/test. Ia tidak lagi menyalin file Dart ke `app/build`. Ini workaround untuk menjaga format konsisten, bukan pengganti preflight lokal saat Flutter tersedia.

## Langkah berikutnya
1. Ambil hasil dan log Run #120. Jika gagal, tentukan assertion/penyebab persis sebelum mengubah kode; jangan rerun SHA yang sama.
2. Bila sukses, unduh dan inspeksi keenam GIF pada SHA terbaru, bukan mengandalkan artifact #118. Bandingkan urutan gerak, arah perpindahan, perspektif, kontur, clipping, dan occlusion terhadap video referensi.
3. Minta penilaian visual pengguna; Task 1 belum diterima sampai GIF terbaru disetujui.
4. APK tidak diperlukan untuk Task 1 GIF. Build APK hanya ketika pengguna perlu menilai gerakan printer aktual saat mencetak dan kualitas/sinkronisasi audio di HP. Workflow saat ini belum mengimplementasikan gate `[device-eval]`; jangan mengklaim APK tersedia.
5. Jangan lanjut ke Task 2/3 sebelum Task 1 diterima.

---

# ACTIVE_WORK — PFP Printer Android

Checkpoint dokumentasi: 2 Januari 2027. Repository dan branch aktif adalah sumber kebenaran. Perbarui checkpoint setelah setiap batch implementasi/validasi yang mengubah status.

## Status
- M1 selesai dan wajib dipertahankan.
- Fokus aktif: M2 Task 1 Free/Gift Small, khusus koreksi ilusi visual lembar penuh ke curl.
- Preview Run #89 tidak diterima dan **tidak valid secara konsep** setelah klarifikasi eksplisit pengguna 2 Januari 2027. Jangan menjadikannya acuan visual atau melanjutkan algoritmenya.
- Task 1 belum diterima. Task 2 Gift Large+, Task 3 Dedication, queue/consumer produksi, dan integrasi LIVE menunggu penerimaan Task 1.
- Belum ada permintaan uji gerakan/audio aktual di HP; APK tidak dibuat untuk preview visual.

## Branch dan checkpoint
| Item | Nilai | Keterangan |
|---|---|---|
| Repository | yogaadiari-sys/Printer-Live | Repository resmi. |
| Source M1 | main @ d588b510fdca233ef6fb659fe047720992bd9477 | Jangan mengubah source aplikasi M1. Perubahan README boleh dokumentasi saja. |
| Branch kerja | m2/task1-artwork-to-curl-20270102 @ 23a1e20666fec4623f28e6c30221b7e675978985 | HEAD terkonfirmasi dari checkout Run #116. Kode whole-sheet global terbaru belum lolos analyzer; jangan gunakan Run #111 sebagai status validasi kode ini. |
| Branch docs | project-notes | Dokumen otoritatif berada di root branch ini. |
| Spesifikasi koreksi | TASK1_FREE_SMALL_CURL_INTERPRETATION.md | Prioritas tertinggi untuk perilaku curl Task 1. |
| Baseline lama | m2/task1-paper-surface-rebuild-20270102 @ d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Immutable. Jangan port eksperimen 15×11/165 titik. |
| Eksperimen C | m2/task1-approach-c-paper-surface-first-20270102 @ b1dc65523c87cd22167cab1117c005c4c0981b1a | Dibekukan; jangan port. |
| Run #82 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791 | Validasi idle teknis saja; bukan penerimaan Task 1. |
| Run #83 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53295990430 | UV-only pada mesh tetap; bukan solusi artwork-to-curl. |
| Run #89 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53305107533 | Formatter/analyzer/11 test sukses, tetapi preview dan algoritme ditolak karena kartu ditransformasikan per slot dan slot terakhir dipaksa ke curl. Artefak hanya arsip histori. |

- Run #110: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53309476995 — formatter, analyzer, 12 tes, ekspor 6 GIF T1–T6, pemeriksaan GIF, dan unggah artifact sukses. Artifact ID 18469588957. Ini preview awal sebelum perubahan kurva terbaru; gunakan hanya sebagai pembanding, bukan GIF final.
- Run #111: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53311686227 — sukses pada SHA lama 2cc9818df8d145b21cec48abda6155df73e2c006. Artifact ID 18471321492 hanya arsip pembanding dari algoritme sebelumnya; bukan bukti bahwa kode HEAD sekarang benar atau diterima visual.
- Run #116: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53317166985 — **FAILURE** pada SHA 783aa559a04110f6fec91debe0a3f0cb4573011f. Formatter dan whitespace check sukses, tetapi analyzer gagal pada `printer_artwork_to_curl_preview_test.dart:144-145`: `curlEnd` masih nullable ketika properti `.dy` dan `.dx` diakses. Tes serta ekspor GIF dilewati; artifact preview tidak dihasilkan. Penyebab berasal dari commit terakhir yang menghapus null assertion yang masih diperlukan setelah `expect(curlEnd, isNotNull)`. Ini kesalahan kode yang semestinya tertangkap preflight lokal; jangan rerun sebelum perbaikan dan audit penuh.
- Run #112–#115 juga mencatat kegagalan formatter/analyzer yang dapat dicegah melalui pemeriksaan lokal. Jangan mengulangi pola commit kecil berurutan yang memicu satu run per push.
- Run #89 tetap ditolak secara konsep seperti dijelaskan di atas.

Branch B, Run #71, branch archive/rejected, baseline lama, dan eksperimen C dipertahankan sebagai sejarah; jangan hapus, reset, lanjutkan, atau port. Verifikasi HEAD branch langsung di GitHub sebelum coding. Main/M1 harus tetap tidak berubah.

## Koreksi desain yang wajib dipakai

Baca dokumen lengkap **TASK1_FREE_SMALL_CURL_INTERPRETATION.md** dan bagian 6 pada **M2_MOTION_DESIGN.md**.

- T1/T2 memiliki 4 kartu, T3/T4 memiliki 5 kartu, T5/T6 memiliki 6 kartu. Semua kartu berada pada slot V3 yang telah disetujui saat satu lembar penuh selesai dicetak.
- Yang menjalani ilusi curl adalah satu komposit raster seluruh artwork lembar, memakai satu pemetaan permukaan kontinu dan global. Dilarang mentransformasikan setiap kartu sebagai objek terpisah.
- Kartu pada posisi/baris atas layout menjadi kartu yang tersisa terlihat pada curl. Kartu yang posisinya di bawah berangsur tergulung/tertutup lalu menghilang. Jangan memakai asumsi slot terakhir/kartu terakhir.
- Seluruh layout tetap terikat pada satu lembar. Tidak boleh ada kartu melayang di dalam printer, berpindah sendiri ke mulut printer, saling bertumpuk, atau mengecil arbitrer.
- Ukuran/proporsi dijaga; perspektif dan foreshortening harus berasal dari kontur curl yang sama dan konsisten terhadap semua artwork.
- Background resmi, gambar kertas/curl, printer, meja dan rel tetap diam. Ini ilusi 2D pada artwork, bukan simulasi fisik kertas atau penggantian scene.

## Fondasi aplikasi dan aset
- M1 tetap source of truth pada main. Workspace M2 dibuat terpisah dari main; jangan menyentuh UI/settings/database/entrypoint M1 untuk memperbaiki Task 1.
- Fondasi yang sudah dipilih secara selektif: runtime asset archive, Free/Small artwork composer, satu Canvas stage, timeline/controller sintetis, bundle runtime 32 file, dan font resmi.
- Pertahankan background PFP_Printer_Static_Background_With_Paper.png, mekanisme v4, dan mapping/layout Free/Small V3 yang disetujui.
- Jangan memakai Mekanisme Printer di Atas Meja Kayu.png atau pfp_paper_surface_layers.zip sebagai backing/runtime art.
- Jangan mengaktifkan queue/consumer produksi, media bridge, audio manager, player, atau APK sebelum milestone/gate yang relevan.

## Pekerjaan aktif dan urutan berikutnya
1. Gunakan satu komposit raster artwork seluruh lembar dan satu pemetaan permukaan global. Implementasi awal whole-sheet sudah ada; formula kurva terbaru menggunakan quarter-arc untuk mempertahankan skala lokal dekat garis singgung dan memforeshorten secara progresif menuju bibir curl. Jangan mengembalikan transformasi per-kartu.
2. Bangun enam GIF animasi T1–T6 dari artwork nyata melalui painter Canvas yang sama dengan aplikasi. Run #110 sudah membuktikan jalur ekspor enam GIF berhasil; validasi ulang GIF dari kurva terbaru pada Run #111 dan periksa frame awal/tengah/akhir sebelum dibagikan.
3. Audit ulang pemetaan dan kontur terhadap video referensi. Jangan menganggap homography/kurva kandidat benar hanya karena tes geometri sederhana lolos. Periksa pergeseran horizontal, perubahan ukuran, bentuk kartu pada muka curl, kontinuitas, clipping, dan urutan occlusion. Kartu pada posisi atas harus menjadi yang bertahan di muka curl; bagian bawah menghilang progresif.
4. Perbaiki analyzer failure Run #116 dan audit seluruh diff. Jalankan formatter check, analyzer, tes yang relevan/seluruh suite, serta render/validasi enam GIF secara lokal sebelum commit pemicu.
5. Setelah preflight lulus, kirim satu batch pada satu SHA dan lakukan satu Actions run untuk tes + enam GIF. Tidak ada APK untuk gate GIF ini.
6. Periksa semua GIF/artifact sebelum meminta penilaian visual. Jangan menyatakan Task 1 selesai berdasarkan CI.
6. Sesudah Task 1 diterima, lanjutkan integrasi gerak printhead/return/timeline Task 1. Jangan mulai Task 2 atau Task 3 lebih awal.

## Gate GIF
- GIF adalah media utama preview, bukan kumpulan PNG statis.
- Enam template T1–T6 wajib tercakup; jangan hanya menguji satu contoh.
- GIF berasal dari hasil komposisi Free/Small V3 yang nyata dan painter Canvas yang digunakan aplikasi, bukan mockup yang disusun terpisah.
- Frame harus cukup untuk menilai kontinuitas, arah gerak, bentuk kartu, dan occlusion. Tambahkan still/contact sheet untuk perbandingan, bukan sebagai pengganti GIF.
- Preview visual tidak memerlukan APK. APK debug hanya dibuat saat pengguna diminta menguji gerakan/audio nyata di HP.

## Arsitektur/performa
- Satu Canvas renderer, satu controller/timebase/Ticker, satu artwork pipeline.
- Komposisi artwork, font/layout, asset decode, dan kalkulasi parameter statis disiapkan/cache sebelum animasi.
- Tidak ada transformasi per kartu, paper physics, bitmap besar baru per frame, renderer/ticker/controller paralel, atau decode gambar/JSON per frame.
- Tes engine async memakai test() biasa dan Canvas(PictureRecorder), bukan testWidgets/tester.runAsync.
- Lulus test/CI tidak sama dengan penerimaan visual dan bukan bukti performa HP.

## Arsip status sebelumnya — digantikan checkpoint terbaru di bagian awal dokumen
- Run #111 adalah arsip preview dari SHA lama, bukan hasil kode aktif. GIF-nya tidak boleh dianggap sebagai output final maupun bukti algoritme terbaru.
- Run #116 gagal pada analyzer akibat `curlEnd` nullable diakses langsung pada baris 144–145 test. Tidak ada GIF baru yang dihasilkan. Penyebab sudah diketahui dan wajib diperbaiki sebelum Actions berikutnya.
- Preflight lokal wajib dilakukan untuk seluruh diff: whitespace, formatter check, analyzer, tes terkait/seluruh suite yang dipakai workflow, dan generator + validasi enam GIF. Periksa kode yang dibuat sebelum workflow, bukan sesudahnya.
- **Task 1 tetap belum diterima.** Jangan lanjut ke Task 2/3 sebelum pengguna menerima hasil visual Task 1.
