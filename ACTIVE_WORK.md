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
| Branch kerja | m2/task1-artwork-to-curl-20270102 @ 2cc9818df8d145b21cec48abda6155df73e2c006 | Workspace M2 dari main. Transformasi slot-per-slot sudah diganti dengan satu pemetaan whole-sheet global; Run #111 memvalidasi kurva global terbaru. |
| Branch docs | project-notes | Dokumen otoritatif berada di root branch ini. |
| Spesifikasi koreksi | TASK1_FREE_SMALL_CURL_INTERPRETATION.md | Prioritas tertinggi untuk perilaku curl Task 1. |
| Baseline lama | m2/task1-paper-surface-rebuild-20270102 @ d43810dc1cf1eacbaeb17efb5ec14c58d73eeb65 | Immutable. Jangan port eksperimen 15×11/165 titik. |
| Eksperimen C | m2/task1-approach-c-paper-surface-first-20270102 @ b1dc65523c87cd22167cab1117c005c4c0981b1a | Dibekukan; jangan port. |
| Run #82 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53290243791 | Validasi idle teknis saja; bukan penerimaan Task 1. |
| Run #83 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53295990430 | UV-only pada mesh tetap; bukan solusi artwork-to-curl. |
| Run #89 | https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53305107533 | Formatter/analyzer/11 test sukses, tetapi preview dan algoritme ditolak karena kartu ditransformasikan per slot dan slot terakhir dipaksa ke curl. Artefak hanya arsip histori. |

- Run #110: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53309476995 — formatter, analyzer, 12 tes, ekspor 6 GIF T1–T6, pemeriksaan GIF, dan unggah artifact sukses. Artifact ID 18469588957. Ini preview awal sebelum perubahan kurva terbaru; gunakan hanya sebagai pembanding, bukan GIF final.
- Run #111: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53311686227 — **SUCCESS** pada SHA 2cc9818df8d145b21cec48abda6155df73e2c006. Formatter, analyzer, 12 tes, render 102 frame resolusi penuh, encoder GIF, pemeriksaan enam GIF, dan unggah artifact seluruhnya sukses. Artifact ID 18471321492, `pfp-task1-whole-sheet-curl-gifs-111`, 40.5 MB. Berisi enam GIF T1–T6 (17 frame, 768×768, loop), 18 still PNG 0/50/100%, contact sheet, dan README.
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
3. Audit semua GIF untuk layout tetap, kartu atas yang terlihat di curl, kartu bawah yang menghilang progresif, kontur/perspektif, ukuran kartu, paper clipping, dan tidak adanya artwork di ruang mesin. Pastikan kurva tidak meratakan kartu secara seragam atau mengubah proporsi secara arbitrer.
4. Jalankan formatter, analyzer, test, dan upload GIF dalam satu Actions run untuk satu SHA. BUILD_APK=false.
5. Minta penilaian visual pengguna. Jangan menyatakan Task 1 selesai berdasarkan CI.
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

## Status preview terkini — Run #111
- Enam GIF dari SHA 2cc9818df8d145b21cec48abda6155df73e2c006 sudah dihasilkan dan diperiksa. Contact sheet mencakup T1–T6; frame awal/tengah/akhir T1/T3/T5/T6 juga diperiksa.
- Pemeriksaan struktur: setiap GIF 17 frame, 768×768, looping; artefak menyertakan still 0/50/100% per template, contact sheet, dan README.
- Penilaian teknis: satu komposit sheet dipetakan secara global; layout V3 tidak diubah, kartu tidak ditransformasikan satu per satu, dan kartu bawah menghilang saat batas gulung melewatinya. Kartu baris atas tetap tampak di curl. Ini belum berarti persetujuan visual pengguna.
- **Task 1 tetap belum diterima.** GIF Run #111 adalah preview untuk pemeriksaan visual pengguna; jangan lanjut ke Task 2/3 sebelum penerimaan.
