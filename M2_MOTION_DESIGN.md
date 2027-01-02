# M2 — Rancangan Gerak Printer

> ## Status kerja terkini — 2 Januari 2027: PAPER-FIRST
>
> Task 1 wajib diselesaikan dalam dua tahap berurutan. **Tahap A: geometri kertas** adalah satu-satunya fokus saat ini. Tahap B: gerakan mencetak tetap terkunci sampai seluruh subtask A0–A7 dalam TASK1_PAPER_GEOMETRY.md selesai dan PNG-nya disetujui pengguna.
>
> Grid utama adalah gambar pengguna di Library /PFP Printer - Aset APK Baru/Task1_Paper_Surface_Grid_Reference.webp (WEBP RGB 1536×1536), bukan model delapan penampang yang dibuat pada percobaan terbaru. Pengguna menduga underside curl pada bagian paling bawah perlu lebih menjorok ke dalam; jangan mengubah dugaan ini menjadi angka tanpa overlay.
>
> Artwork/komposisi statis Run #53 tetap dipertahankan. Baseline 40c493 memiliki PrinterArtworkComposer yang membuat raster transparan terpisah dari background dan PrinterStage menggambar keduanya terpisah. Terapkan mesh yang sama kepada kertas dan raster artwork; jangan membuat ulang desain.
>
> Catatan implementasi Task 1 pada §8–§11 di bawah adalah sejarah/profil percobaan lama, bukan bukti bahwa gerakan atau mesh kertas saat ini diterima. Sesudah pemulihan baseline, branch M2 tidak boleh dianggap memiliki gerakan cetak Task 1 yang diterima. Ikuti urutan dan gate pada dokumen geometri kertas.
>
> Run #64 (53219021836) gagal analyzer sebelum test/PNG; tidak menghasilkan APK maupun PNG valid. Tahap geometri tetap PNG-only. Jangan menjalankan APK atau menambahkan [device-eval] sekarang.


**Status Task 1:** alur operasional pengguna tetap dikunci. Evaluasi Run #58 **DITOLAK**. Screenshot perangkat menunjukkan APK dapat dibuka, tetapi tombol simulasi memicu Flutter exception `setState() or markNeedsBuild() called during build`; akar masalahnya adalah callback fase awal memanggil `setState` layar induk ketika descendant `PrinterEngineCanvas` masih dibangun. Perbaikan lifecycle ditambahkan dengan menunda notifikasi fase awal ke post-frame dan menjaga satu controller/Ticker.

Preview PNG Run #58 ditolak karena seam sambungan kertas, proporsi kartu yang ceper/melebar saat feed, dan curl yang terasa seperti tempelan. Occlusion sebagian kartu oleh bibir curl pada tahap akhir justru **disengaja dan diharapkan** bila kontur serta proporsi tetap meyakinkan.

**Urutan kerja yang disetujui pengguna:** geometri permukaan kertas → kontinuitas segmen/kertas → pemetaan perspektif artwork → transisi/curl dan occlusion → gerak feed → validasi gerak printhead/mekanisme. Sampai geometri dinilai melalui PNG, lakukan validasi PNG-only; jangan membangun APK karena belum ada gerakan yang diminta untuk dinilai. APK dibuat nanti pada satu run gabungan dengan PNG ketika pengguna siap melakukan penilaian gerak di perangkat.

**Sumber pemahaman:** dua percakapan yang diberikan pengguna, yaitu `Audit Task 1 PFP (1).pdf` (22 halaman) dan `Lanjutkan Proyek M2 (1).pdf` (25 halaman). Catatan ini menyelaraskan urutan kronologis dan koreksi pengguna dari keduanya. Instruksi pengguna yang lebih baru di percakapan Audit Task 1 mengoreksi interpretasi satu arah yang lebih lama di percakapan Lanjutkan Proyek M2.

## 1. Batas pekerjaan

- Fokus pengerjaan sekarang hanya **Task 1 — Free / Gift Small**.
- Jangan mulai Task 2 Gift Large+ atau Task 3 Dedication, kecuali pengguna memintanya.
- Jangan mengulang M1, komposisi statis Run #53, layout T1–T6 V3, geometri mekanisme, anchor, atau posisi standby yang sudah diterima.
- Fondasi bersama tetap satu `PrinterEngineCanvas`, satu controller/timebase/Ticker, satu `PrinterStage` Canvas renderer, satu player/decoder, dan satu audio manager.
- Tidak masuk M3 queue/consumer produksi atau M4 UI importer video. `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.

## 2. Geometri standby — DISETUJUI

Gunakan `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json` pada branch `project-notes` sebagai sumber tunggal geometri, anchor, sambungan mekanik, dan posisi standby. Jangan meminta persetujuan ulang atau mengubah geometri.

Pada standby: crossbar-slider berada di posisi parkir atas, printhead berada di tengah crossbar, dan lampu mati. Rel samping/lingkungan tetap statis. Panjang crossbar mengikuti jarak pusat lubang slider kiri dan kanan; dua ujung tetap masuk ke lubang slider serta duduk pada dua kuping printhead. Saat rakitan bergerak naik/turun, sambungan dan perspektif ini harus tetap benar. Printhead bergerak kiri-kanan sepanjang crossbar sebagai sumbu gerak terpisah.

## 3. Task 1 — urutan cetak satu kartu

**Ini keputusan eksplisit pengguna. Jangan diganti menjadi scan satu lembar sekaligus.**

Setiap event cetak yang masuk langsung memulai dan menuntaskan **satu kartu penuh** dalam urutan:
1. Foto profil dan ornamen.
2. Nama/username.
3. Bingkai.

Printhead tidak boleh pindah ke kartu lain di tengah salah satu tahap tersebut. Foto tidak boleh dicetak dulu pada beberapa kartu lalu nama/bingkai menyusul belakangan. Setelah satu kartu selesai, barulah sistem menunggu event berikutnya dan melanjutkan ke slot yang ditentukan oleh urutan acak lembar.

Satu kartu yang masuk tetap harus langsung diproses walaupun hanya satu event yang datang. Sistem **tidak** boleh menunggu 4/5/6 event terkumpul sebelum mulai mencetak. Kedatangan event berikutnya tidak memotong atau menginterupsi kartu yang sedang dicetak.

### 3A. Foto profil dan ornamen — lima sapuan zig-zag aktif

Koreksi terakhir pengguna memperjelas bahwa **kedua arah sapuan mencetak**. Urutannya:
1. kiri → kanan, mencetak;
2. kanan → kiri, tetap mencetak;
3. kiri → kanan, mencetak;
4. kanan → kiri, tetap mencetak;
5. kiri → kanan, mencetak.

Lima lintasan bergerak turun bertahap. Setiap lintasan berada pada jalur yang lebih rendah daripada sebelumnya. Tidak ada perjalanan balik kosong ke sisi awal di antara lima lintasan.

Foto profil dan ornamen di area foto muncul bersama dan hanya pada bagian yang sedang dilewati lintasan printhead/nozzle. Ketika printhead menyapu bagian atas, bagian foto dan ornamen yang bersesuaian ikut terlihat; proses berlanjut mengikuti seluruh lima lintasan sampai foto dan ornamen selesai. Tidak boleh menampilkan foto/ornamen penuh lebih dahulu lalu printhead menyusul.

**Koreksi terhadap catatan lebih lama:** jangan memakai interpretasi lima sapuan semuanya kiri→kanan dengan return kosong. Pengguna kemudian menegaskan zig-zag turun dan bahwa gerak kanan-ke-kiri juga aktif mencetak.

### 3B. Nama / username

- Dilakukan setelah foto profil dan ornamen selesai.
- Printhead bergerak dari kiri ke kanan mengikuti area tulisan.
- Karakter gerak sedikit tersendat/berdenyut agar terlihat seperti proses menulis atau mencetak karakter, bukan satu luncuran polos.
- Tulisan muncul secara progresif mengikuti gerak printhead; jangan muncul penuh lebih dahulu.
- Tidak ada gerak mundur acak. Bentuk micro-stutter, titik lintasan karakter, dan timing tepat belum ditetapkan pengguna.

### 3C. Bingkai

- Bingkai merupakan tahap terakhir pada kartu tersebut.
- Jalur dimulai dari pojok kiri atas → pojok kanan atas → kanan bawah → kiri bawah → kembali ke kiri atas.
- Gerak cepat, terasa seperti menelusuri/memutar bingkai, dan menyambung tanpa berhenti di setiap sudut.
- Reveal bingkai harus mengikuti lintasan printhead.
- Ukuran, posisi, dan bentuk bingkai bersumber dari artwork/layout yang sudah disetujui. Jangan mengganti desain bingkai atau membuat bingkai tambahan.
- Profil tikungan, kecepatan, jumlah putaran bila ada, dan lintasan detail belum ditetapkan.

## 4. Template, urutan slot acak, dan siklus lembar

- Free/Small memakai template aktif T1–T6: kapasitas 4, 5, atau 6 slot. Layout dan posisi fisik kartu tidak berubah.
- Buat satu urutan acak slot untuk setiap lembar sebelum pencetakan lembar itu dimulai. Setiap slot aktif digunakan tepat satu kali. Urutan baru hanya dibuat untuk lembar berikutnya.
- Contoh urutan yang diberikan dalam percakapan:
  - 4 slot: 3 → 2 → 1 → 4.
  - 5 slot: 4 → 1 → 5 → 2 → 3.
  - 6 slot: 5 → 2 → 6 → 1 → 4 → 3.
- Pengacakan ini berlaku untuk Free dan Gift Small.
- Nomor slot selalu menunjuk lokasi asli pada layout. Jangan memindahkan atau menukar posisi kartu pada template agar mengikuti urutan cetak. Jangan mengubah urutan acak menjadi urutan jarak terdekat meskipun perpindahan printhead menjadi lebih panjang.
- Pengacakan urutan slot berbeda dari pemilihan template T1/T2, T3/T4, atau T5/T6 yang sudah ditetapkan sebelumnya.

**Satu siklus adalah satu lembar penuh, bukan satu kartu:**
1. Event pertama datang → cetak satu kartu penuh pada slot pertama dari urutan acak.
2. Setelah tuntas → tunggu event berikutnya. Kertas tetap diam.
3. Event berikutnya datang → cetak kartu penuh pada slot acak selanjutnya.
4. Ulangi sampai semua slot aktif pada lembar itu terisi.
5. Jika lembar belum penuh, tidak ada feed parsial atau otomatis. Jika event berikutnya tidak pernah datang, lembar tetap terbuka dan tidak bergerak ke curl.
6. Setelah semua slot terisi, printhead/rakitan kembali ke posisi standby, baru kertas feed tepat satu kali untuk membawa lembar penuh ke area curl sekaligus menghadirkan lembar kosong berikutnya.

**Jangan mengembalikan printhead ke standby atau mengumpankan kertas di antara kartu pada lembar yang sama.** Return/feed adalah penutup siklus satu lembar penuh.

## 5. Return printhead setelah lembar penuh — DISETUJUI

Pengguna menyetujui urutan: **printhead/rakitan selesai kembali ke posisi standby terlebih dahulu, kemudian feed kertas dimulai; keduanya tidak overlap.**

- Return adalah bagian wajib Task 1, bukan ditunda ke task lain.
- Lampu cetak mati saat return.
- Hasil akhirnya wajib mengembalikan printhead ke tengah crossbar dan rakitan crossbar-slider ke posisi standby, dengan gerak rakitan mengikuti rel serta sambungan mapping v2.
- Perpindahan horizontal printhead dan gerak naik rakitan harus membentuk gerak mekanis yang wajar. Tidak boleh tampak seperti printhead meloncat/teleport ke posisi atas. Urutan rinci antara pemusatan horizontal printhead dan gerak naik rakitan belum dipastikan pengguna; cocokkan karakter geraknya dengan video referensi.
- Posisi akhir sama persis dengan standby yang sudah disetujui; tidak ada perubahan geometri, ukuran, anchor, atau sambungan.
- Video referensi menjadi acuan karakter visual gerak return. Lintasan detail, percepatan, durasi, dan angka runtime tidak disalin dari video.

## 6. Feed kertas, kartu, dan hasil akhir curl — WAJIB

- Setelah return standby selesai, kertas bergerak maju mengikuti perilaku pada video referensi.
- Kertas dan seluruh kartu/artwork yang sudah tercetak harus bergerak sebagai satu lembar. Kartu tidak boleh memiliki gerak terpisah dari kertas.
- Feed membawa lembar penuh/kartu menuju curl dan sekaligus menyiapkan lembar kosong berikutnya. Satu kali feed per lembar penuh; tidak ada feed antar-kartu atau saat lembar belum penuh.
- Lingkungan printer, meja, dan rel pemandu tetap diam. Yang bergerak adalah kertas beserta seluruh artwork yang telah tercetak.
- Saat lembar memasuki zona tekukan, kartu harus mengikuti bentuk, kontur, dan perspektif permukaan curl. Sebagian kartu boleh tertutup bibir curl secara bertahap ketika masuk ke lengkungan; occlusion tersebut memang bagian dari perilaku yang diinginkan, bukan clipping rusak dengan sendirinya. Yang tidak boleh terjadi adalah kartu tampak seperti stiker/tempelan datar, melayang, menembus kertas, terpotong pada batas yang tidak mengikuti curl, atau berubah proporsi secara aneh.
- Posisi akhir kartu diam di dalam kotak oranye **MUKA CURL / LENGKUNG DEPAN** pada peta pengguna 1536×1536.
- Zona transisi lengkung sekitar Y=1220–1300. Muka curl sekitar Y=1300–1436. Batas tertinggi kartu yang terlihat di muka curl adalah garis oranye atas sekitar Y=1300; kartu tidak boleh melewati batas itu ke arah atas.
- Setelah mencapai posisi akhir, kartu berhenti dan tetap diam di curl. Tidak ada feed lanjutan setelah itu.

Koordinat tersebut adalah batas visual 2D dari peta pengguna, bukan ukuran fisik radius/kedalaman 3D. Video menunjukkan karakter gerak kertas dan curl; jangan menyalin angka waktu/frame dari video.

### 6A. Geometri-first dan batas performa — instruksi pengguna 2 Januari 2027

- Geometri permukaan kertas harus dibuktikan lebih dahulu sebelum speed/timing atau gerak runtime dinilai. Pertahankan gambar latar, batas page, anchor, layout, dan geometri curl yang sudah ditentukan.
- Gunakan satu Canvas 2D dan mesh beresolusi terbatas yang dibangun dari koordinat material kertas. Segmen kosong baru dan lembar tercetak harus berbagi model permukaan serta titik sambung yang sama. Jangan gunakan physics engine atau menambah renderer/controller/Ticker/queue.
- Kalkulasi geometri harus ringan: lookup/interpolasi koordinat, vertex mesh terbatas, reuse tekstur/raster yang sudah disiapkan; tidak ada decode, komposisi artwork, atau pembuatan bitmap besar setiap frame.
- Pada tahap ini, keluaran yang diminta hanya PNG diagnostik. Tidak membuat APK sampai pengguna siap menilai gerakan aktual pada perangkat.
- Proporsi kartu tetap wajar di bidang datar dan transisi curl. Kartu boleh tertutup bibir curl secara progresif pada tahap akhir; itu perilaku yang disetujui, bukan clipping rusak jika mengikuti kontur yang benar.

## 7. Sinkronisasi, lampu, dan audio

- Satu timebase/timeline mengendalikan posisi printhead, crossbar-slider, reveal foto/ornamen, reveal nama, reveal bingkai, feed kertas/kartu, lampu, dan pemicu suara.
- Reveal tidak mempunyai timer sendiri dan tidak bergantung pada jumlah frame. Area yang sudah tercetak tetap terlihat setelah printhead lewat.
- Geometri gerak dan clipping mengikuti area kartu sebenarnya pada layout yang diproyeksikan ke kertas, bukan kotak generik yang keluar dari bidang cetak.
- Lampu mati saat standby dan gerak non-cetak; lampu aktif hanya ketika printhead benar-benar menghasilkan cetakan/reveal.
- Efek suara harus dipicu pada transisi fase melalui satu audio manager, bukan dipanggil tiap frame. Suara printer final yang natural/realistis belum tersedia; audio insidental dari screen recording LIVE bukan aset efek printer dan bukan alasan menghentikan gerak Task 1.
- Temuan percakapan mengenai audio saat itu: manager baru mendukung load/play-once/stop, belum loop suara motor; status kesiapan sampel native Android dan Dart juga belum sepenuhnya sinkron. Re-audit source ketika audio diintegrasikan. Jangan membuat audio manager kedua.

## 8. Source M2: hasil audit sebelumnya dan implementasi saat ini

### Temuan audit sebelum implementasi Task 1

Saat audit awal, `PrinterStageFrameResolver` belum memiliki profil gerak produksi; `PrinterStageFrame` hanya menyediakan satu raster artwork dan reveal clip; latar runtime masih berupa satu bitmap gabungan printer/kertas/curl; belum ada transform feed, deformasi curl, atau layar debug yang menjalankan `SyntheticPrintJob` melalui `PrinterEngineCanvas`. Komposer menyusun foto/avatar, ornamen, nama, dan bingkai menjadi satu raster gabungan. Temuan ini menjelaskan keadaan sebelum implementasi, bukan keadaan source terbaru.

### Implementasi baseline pada validated source SHA `3040e1516d011c7c53e086d5b8c463f047f968d9`

- `PrinterTask1MotionPlan` membangun geometri per kartu berdasarkan mapping kertas dan template fisik. Daftar kartu di komposer tetap dalam urutan slot fisik; daftar urutan cetak terpisah agar kartu tidak berpindah lokasi fisik.
- `PrintTimeline` dan `SingleTickerPrintController` yang sudah ada dipakai untuk fase gerak: perpindahan ke foto, lima sapuan, turnaround, perpindahan ke nama, penulisan nama, perpindahan ke bingkai, bingkai, return, dan feed. Tidak dibuat controller/Ticker kedua.
- `PrinterTask1FrameResolver` membangun reveal clip foto/ornamen, nama, dan bingkai dalam satu `PrinterStage` painter. Raster artwork disiapkan sebelum animasi; frame hanya memakai raster dan path yang dibutuhkan untuk reveal.
- Pola nama baseline memakai 14 langkah progres dengan easing pada tiap langkah. Progres tetap monoton; tidak ada gerak mundur acak.
- Jalur bingkai baseline mengikuti perimeter clockwise dari empat sudut frame. Path dasar di source berupa sisi-sisi perimeter yang tersambung; karakter sudut dan kelancaran perlu diperiksa secara visual.
- Posisi printhead menggunakan anchor nozzle dari aset head resmi. Perhitungan crossbar/slider memakai anchor bore dan mengikuti rel; lampu standby OFF dan menyala saat fase reveal cetak.
- `PrinterPaperSurface` memisahkan latar resmi menjadi lingkungan tetap, tekstur kertas, dan lip curl. Saat feed, satu layer lembar (kertas + artwork yang telah disiapkan) dipetakan ke mesh Canvas `Vertices` berukuran 12×18; lip curl berada di depan sebagai occlusion. Feed memakai progres timeline yang sama, tanpa ticker atau renderer tambahan.
- `PrinterTask1DebugScreen` menjalankan skenario sintetis untuk kapasitas 4/5/6. Satu kartu selesai lalu kontrol menunggu event berikutnya. Fixture ini tidak terhubung ke LIVE, queue produksi, atau auto-print.
- Tes Task 1 memeriksa arah lima sapuan, return sebelum satu feed, template/kapasitas T1–T6, dan validasi slot. Tes preview mengekspor frame Canvas untuk sapuan foto, feed 72%, dan feed 100%.

### Parameter gerak yang sekarang berada di source — provisional

| Fase | Baseline source |
|---|---:|
| Perpindahan ke awal foto | 620 px/detik |
| Sapuan foto/ornamen | 680 px/detik |
| Turun antar-sapuan | 760 px/detik; durasi turnaround dibatasi 95–240 ms |
| Perpindahan ke nama | 650 px/detik |
| Penulisan nama | 520 px/detik |
| Perpindahan ke bingkai | 650 px/detik |
| Bingkai clockwise | 1.050 px/detik |
| Return standby | 620 px/detik; durasi dibatasi 560–1.300 ms |
| Paper feed | 480 px/detik; durasi dibatasi 900–2.200 ms |

Nilai tersebut adalah baseline implementasi untuk evaluasi, bukan nilai yang telah dikalibrasi atau disetujui secara visual oleh pengguna. Jangan menganggap lulus analyzer/tes/build berarti timing, kecepatan, akselerasi, atau bentuk gerak telah final.

### Metode yang dipakai dan batas penerimaannya

Source saat ini memakai satu Canvas 2D, pemisahan environment/paper/lip, dan mesh `Vertices` lokal 12×18 untuk feed/curl. Itu adalah metode yang saat ini diimplementasikan, tetapi bukan bukti bahwa pengguna telah menyetujui algoritme tersebut sebagai desain visual final. Alternatif ekstrem—menggeser kartu datar melewati curl sehingga tampak seperti stiker, atau simulasi fisika penuh tanpa manfaat terukur—tetap tidak diinginkan. Pertahankan metode paling sederhana yang lolos penilaian visual dan pengukuran perangkat, dan jangan mengubah background resmi hanya untuk menghilangkan detail yang memang sudah ada di aset sumber.

## 9. Validasi, performa, dan deliverable wajib

- Run #58 (Actions ID `53205670164`) selesai SUCCESS pada sisi CI. Trigger SHA `587b51b19c71a47333b375f88652152c8269a245`; formatter membuat commit source terformat `3040e1516d011c7c53e086d5b8c463f047f968d9`. Analyzer, seluruh tes Flutter, pemeriksaan SHA, dan build APK debug menggunakan source SHA tersebut.
- Artifact dari run yang sama: `pfp-printer-debug-58` (ID `18428188130`) dan `pfp-m2-visual-previews-58` (ID `18428465971`). PNG yang dihasilkan: `task1-photo-sweep.png`, `task1-paper-curl.png` (72%), dan `task1-paper-curl-final.png` (100%). [Run #58](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53205670164).
- SHA-256 APK debug Run #58: `88547fa41f055f03c0da1a0e2934120ce6843bec6f19ac91eed770a3ee423046`.
- **Evaluasi pengguna pada 2 Januari 2027 menolak hasil Run #58:** pengguna sudah mengunduh APK dan melaporkan APK gagal saat dicoba; tahap/gejala belum diterangkan. Pengguna menilai preview PNG yang dihasilkan `ancur` dan menolak kualitas visualnya. Jangan menulis bahwa APK telah berjalan, berhasil digunakan, atau bahwa preview diterima.
- Ketiga PNG Run #58 serta APK-nya kini berstatus **artefak gagal/rejected untuk evaluasi pengguna**. Simpan sebagai bukti diagnostik saja; jangan gunakan PNG tersebut sebagai visual target, dasar kalibrasi, atau contoh curl/scan yang diterima.
- Workflow M2 memformat source terlebih dahulu dan membuat commit jika ada perubahan. Setelah itu analyzer, tes, APK, dan PNG harus memakai satu source SHA committed yang sama, yaitu `VALIDATED_SOURCE_SHA`; SHA pemicu GitHub Actions bisa berbeda ketika commit format otomatis dibuat. Langkah pemeriksaan memastikan HEAD sama dengan validated SHA dan working tree/index bersih.
- Setiap run yang mengubah atau memvalidasi gerakan Task 1 wajib menghasilkan APK debug dan PNG diagnostik dari validated source SHA yang sama bila visual ikut dinilai. Dokumentasi-only tidak memerlukan Actions.
- Analyzer dan tes yang lulus membuktikan konsistensi statis serta tes yang tersedia; keduanya tidak membuktikan APK berfungsi di perangkat, naturalitas gerak, kualitas visual, kelancaran, CPU/RAM, atau kestabilan.
- Parameter source, path, mask, deformasi mesh, dan timing Run #58 tetap provisional. Penyebab kegagalan APK maupun visual belum diketahui; tunggu gejala pengguna, lalu lakukan audit source/artefak terarah sebelum mengubah kode.
- Pertahankan satu renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Tidak boleh ada komposisi ulang atau pembuatan bitmap besar tiap frame; jangan menambah mesin/queue paralel.

## 10. Diagnosis dan evaluasi yang masih diperlukan

Run #58 belum lolos evaluasi pengguna. Langkah pertama bukan melanjutkan kalibrasi berdasarkan preview lama, melainkan memahami gejala gagal APK dan bagian PNG yang dinilai rusak. Rincian gejala belum tersedia; jangan mengarang penyebab. Daftar di bawah tetap merupakan kriteria pemeriksaan setelah kegagalan awal diisolasi, bukan bukti bahwa implementasi sekarang sudah benar:

- Apakah lima sapuan pada setiap posisi slot terlihat menyapu area foto/ornamen secara penuh, tanpa menyisakan celah atau membuka area terlalu dini.
- Apakah perpindahan antar-slot acak tetap wajar secara mekanis dan tidak menimbulkan reveal tidak sengaja.
- Apakah pola micro-stutter 14 langkah terasa seperti tulisan alami pada panjang nama yang berbeda dan tetap monotonic.
- Apakah path perimeter bingkai, khususnya di sudut, terasa tersambung dan cepat tanpa jeda yang tampak.
- Apakah return printhead dan rakitan crossbar-slider terlihat sebagai satu gerak mekanis wajar menuju standby; urutan pemusatan horizontal terhadap gerak naik belum dipastikan secara rinci.
- Apakah feed 72% dan 100% mempertahankan kontinuitas lembar, tekstur, perspektif, dan occlusion bibir curl untuk semua posisi kartu serta semua kapasitas 4/5/6.
- Apakah feed final berhenti pada posisi yang benar, seluruh kartu tetap berada dalam batas visual curl, dan tidak ada bagian yang melayang/menembus.
- Apakah speed, duration, acceleration, travel range, dan transition baseline di §8 perlu disetel berdasarkan uji HP. Angka runtime tidak boleh diambil dari GIF motion study, rekaman lama, APK/experiment lama, atau branch/akun lama.
- Ukur jank/frame pacing, CPU, RAM, temperatur bila tersedia, dan kestabilan pada HP sasaran; hasil CI sendiri tidak memberi data perangkat.

## 11. Titik sambung pekerjaan berikutnya

Implementasi Task 1 ada di source SHA `3040e1516d011c7c53e086d5b8c463f047f968d9`, tetapi APK dan PNG dari Run #58 ditolak pengguna. Pekerjaan selanjutnya harus melanjutkan dengan diagnosis, bukan menganggap source tersebut sebagai hasil visual yang diterima atau memulai ulang seluruh fondasi.

1. Baca penjelasan pengguna tentang bagaimana APK Run #58 gagal dan apa yang rusak pada PNG. Jangan menyimpulkan lebih dulu apakah APK gagal dipasang, dibuka, crash, atau gerakannya gagal.
2. Cocokkan laporan itu dengan branch M2 dan source aktual, workflow, log/artefak Run #58, serta tiga PNG dari validated SHA yang sama. Identifikasi bukti spesifik yang menjelaskan kegagalan.
3. Tentukan apakah masalah berasal dari proses build/package, entry point debug, painter/reveal, proyeksi feed/curl, geometri, atau beberapa bagian sekaligus—hanya setelah bukti source dan gejala mendukungnya. Jangan menebak atau melakukan tweak parameter secara acak.
4. Setelah akar masalah dipahami, susun satu batch perbaikan yang koheren. Jangan mengubah layout T1–T6, aset resmi, mapping mekanisme v2, anchor, atau standby yang sudah disetujui kecuali pengguna secara eksplisit mengubah keputusan tersebut.
5. Validasi berikutnya wajib menghasilkan APK debug dan PNG diagnostik pada satu run serta satu committed `VALIDATED_SOURCE_SHA`. Jangan menjalankan ulang Run #58 atau meminta pengguna memasang artifact yang sama.
6. Perbarui `CURRENT_STATE.md` berdasarkan hasil yang benar-benar diverifikasi. Task 2 Gift Large+, Task 3 Dedication, M3, dan M4 tetap di luar cakupan sampai diminta.

Jangan membuka kembali keputusan alur cetak atau desain statis Run #53. Jangan mencatat parameter provisional seolah sudah menjadi keputusan pengguna. `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.

