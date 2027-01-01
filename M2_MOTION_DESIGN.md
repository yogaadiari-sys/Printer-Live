# M2 — Rancangan Gerak Printer

**Status Task 1:** alur operasional dan perilaku yang diminta pengguna sudah dikunci. Siap menjadi titik mulai Task 1 pada chat baru; jangan mengulang konsultasi kebutuhan dasarnya. Source M2 belum mempunyai implementasi gerak produksi. Persetujuan akhir tetap diperlukan hanya untuk detail teknik/parameter runtime yang memang belum diputuskan.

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
- Saat lembar memasuki zona tekukan, kartu harus mengikuti bentuk, kontur, dan perspektif permukaan curl. Tidak boleh terlihat seperti stiker/tempelan datar, melayang, menembus kertas, terpotong mendadak, atau berubah bentuk secara aneh.
- Posisi akhir kartu diam di dalam kotak oranye **MUKA CURL / LENGKUNG DEPAN** pada peta pengguna 1536×1536.
- Zona transisi lengkung sekitar Y=1220–1300. Muka curl sekitar Y=1300–1436. Batas tertinggi kartu yang terlihat di muka curl adalah garis oranye atas sekitar Y=1300; kartu tidak boleh melewati batas itu ke arah atas.
- Setelah mencapai posisi akhir, kartu berhenti dan tetap diam di curl. Tidak ada feed lanjutan setelah itu.

Koordinat tersebut adalah batas visual 2D dari peta pengguna, bukan ukuran fisik radius/kedalaman 3D. Video menunjukkan karakter gerak kertas dan curl; jangan menyalin angka waktu/frame dari video.

## 7. Sinkronisasi, lampu, dan audio

- Satu timebase/timeline mengendalikan posisi printhead, crossbar-slider, reveal foto/ornamen, reveal nama, reveal bingkai, feed kertas/kartu, lampu, dan pemicu suara.
- Reveal tidak mempunyai timer sendiri dan tidak bergantung pada jumlah frame. Area yang sudah tercetak tetap terlihat setelah printhead lewat.
- Geometri gerak dan clipping mengikuti area kartu sebenarnya pada layout yang diproyeksikan ke kertas, bukan kotak generik yang keluar dari bidang cetak.
- Lampu mati saat standby dan gerak non-cetak; lampu aktif hanya ketika printhead benar-benar menghasilkan cetakan/reveal.
- Efek suara harus dipicu pada transisi fase melalui satu audio manager, bukan dipanggil tiap frame. Suara printer final yang natural/realistis belum tersedia; audio insidental dari screen recording LIVE bukan aset efek printer dan bukan alasan menghentikan gerak Task 1.
- Temuan percakapan mengenai audio saat itu: manager baru mendukung load/play-once/stop, belum loop suara motor; status kesiapan sampel native Android dan Dart juga belum sepenuhnya sinkron. Re-audit source ketika audio diintegrasikan. Jangan membuat audio manager kedua.

## 8. Teknis yang sudah dibahas — pisahkan fakta dari metode yang belum disetujui

### Fakta source M2 saat audit percakapan
- Sudah ada `PrinterEngineCanvas`, `SingleTickerPrintController`, `PrintTimeline`, `PrinterStage`, `PrinterArtworkComposer`, `SyntheticPrintJob`, satu bridge Media3 ExoPlayer, dan satu audio manager.
- `PrinterStageFrameResolver` belum memiliki profil gerak produksi.
- `PrintTimeline` menghitung progres dari waktu berlalu, bukan jumlah frame; model saat itu memakai segmen berurutan tanpa overlap.
- `PrinterStageFrame` menyediakan rect mekanisme, satu raster artwork siap gambar, reveal clip, dan lampu; belum ada transform feed kertas, transform artwork yang ikut kertas, atau occlusion/deformasi curl.
- Latar runtime masih satu bitmap gabungan printer, kertas, dan curl.
- `PrinterArtworkComposer` menyusun foto/avatar, ornamen, nama, dan bingkai menjadi satu raster kartu. Reveal per tahap perlu dipisahkan melalui layer/mask yang disiapkan sebelum animasi, atau solusi ekuivalen yang benar-benar dapat menahan layer tahap berikutnya agar belum terlihat. Jalur/mask harus tersedia untuk posisi kartu pada setiap slot fisik T1–T6 sesuai layout yang diproyeksikan; jangan membuat asumsi satu kartu selalu berada di tengah lembar.
- Komposer lembar saat ini menerima daftar kartu dalam urutan fisik slot dan memetakan indeks daftar ke slot fisik. Urutan acak cetak harus disimpan terpisah sebagai daftar `printOrder` berisi ID slot; jangan menyusun ulang daftar artwork fisik sehingga isi kartu masuk ke lokasi yang salah.
- APK uji belum mempunyai layar/tombol debug yang menghubungkan `SyntheticPrintJob` ke `PrinterEngineCanvas`; pada audit percakapan `main.dart` masih menampilkan layar Pengaturan. APK Task 1 perlu jalur uji debug/manual, tanpa LIVE, queue produksi, atau auto-print.

### Metode teknis yang pernah diusulkan — belum merupakan persetujuan metode final
Percakapan membahas pendekatan 2D pada satu Canvas:
- pisahkan lingkungan printer yang diam dari layer kertas bergerak, dan pulihkan area latar yang sebelumnya tertutup kertas agar tidak ada lubang/bekas potongan;
- ikat raster kartu pada transform kertas yang sama;
- gunakan transformasi perspektif pada bidang datar, lalu pemetaan/deformasi lokal yang telah dipersiapkan di zona curl;
- gunakan clip/mask dan layer penutup depan curl untuk occlusion sehingga bagian kartu yang berada di balik lengkungan tertutup secara alami;
- siapkan raster, mask, geometri, dan jalur sebelum animasi; jangan decode atau membuat bitmap besar pada setiap frame.

Dua pendekatan ekstrem yang ditolak dalam diskusi teknis: menggeser satu kartu datar melewati curl (risiko terlihat seperti tempelan/menembus) dan simulasi fisika kertas penuh (kompleks/berpotensi berat). Pendekatan Canvas 2D dengan deformasi lokal adalah kandidat yang dibahas, **belum dicatat sebagai persetujuan final pengguna terhadap algoritme/struktur layer tertentu**. Implementasi harus memilih metode paling sederhana yang lolos penilaian visual dan pengukuran.

## 9. Performa dan deliverable wajib

- APK harus ringan tanpa mengurangi kualitas visual, detail/ketajaman artwork, perspektif curl, atau kelancaran gerak. Ini syarat mutlak dan tanggung jawab implementasi.
- Pertahankan satu renderer, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Jangan membuat sistem animasi kertas atau queue/consumer kedua.
- Persiapkan artwork, jalur/mask, dan geometri sebelum animasi; pakai ulang raster/cache. Tidak ada decode, komposisi ulang, atau pembuatan bitmap besar tiap frame. Hindari simulasi fisika penuh tanpa manfaat yang terukur.
- Jangan mengklaim APK ringan sebelum diuji langsung pada HP. Ukur frame drop/jank, CPU, RAM, dan kestabilan; kualitas tidak boleh dikurangi untuk mengejar angka performa.
- Setiap GitHub Actions run yang mengerjakan implementasi, perubahan, perbaikan, atau validasi gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama, berisi seluruh alur Task 1 sampai feed/curl. Tidak boleh ada motion run yang hanya menghasilkan formatter/analyzer/tes tanpa APK.
- Jika visual ikut dinilai, run yang sama wajib menghasilkan PNG preview dan APK dari SHA yang sama. Audit seluruh source/tes/import/dependency/workflow dan sakelar `BUILD_APK` sebelum satu run gabungan. Dokumentasi-only tidak memerlukan Actions.

## 10. Detail yang belum ditetapkan pengguna

Berikut bukan pertanyaan kebutuhan dasar; ini batas implementasi yang harus diselesaikan dengan pengukuran aset/source dan persetujuan hanya bila berdampak material:
- koordinat/titik mulai dan akhir setiap jalur pada lima scan, jarak vertikal antarlintasan, dan transisi turun pada pembalikan zig-zag;
- lintasan perpindahan antar-slot acak tanpa reveal yang tidak disengaja;
- pola micro-stutter nama yang terasa seperti menulis tetapi tidak bergerak mundur acak;
- bentuk tikungan bingkai yang terus menyambung pada sudut;
- profil return gabungan printhead ke tengah dan rakitan ke standby;
- transform feed yang menggerakkan satu lembar, pemetaan lokal kartu pada area tekukan, mask/occlusion curl, serta posisi berhenti yang seluruhnya berada di dalam muka curl;
- timing, percepatan, kecepatan, jarak, durasi, dan batas runtime. Nilai tidak boleh diambil dari video, GIF motion study, atau eksperimen/run terdahulu.

## 11. Titik mulai chat baru dan gerbang coding

Task 1 **siap dimulai pada chat baru**. Chat baru harus:
1. Memeriksa HEAD live dan membaca status terbaru repository; jangan mengulang audit/keputusan M1 atau mengulang pertanyaan dasar yang sudah dijawab di dokumen ini.
2. Memakai urutan per kartu, lima sapuan zig-zag aktif, tulisan, bingkai, slot acak per lembar, satu kartu tuntas per event, return sebelum feed, dan feed sekali setelah lembar penuh sebagai persyaratan tetap.
3. Melanjutkan pekerjaan teknis pada source M2 yang ada, termasuk memeriksa cara pemisahan layer/reveal, mapping slot fisik vs urutan cetak, latar/kertas/curl, dan jalur APK uji debug. Jangan memulai rancangan generik lagi.
4. Menyelesaikan hanya keputusan teknik/parameter yang benar-benar belum ditetapkan di §10. Dua PDF secara eksplisit mensyaratkan rancangan teknis lengkap disetujui sebelum angka runtime atau kode gerak ditetapkan; jangan diam-diam menganggap metode yang pernah diusulkan asisten telah disetujui.
5. Setelah persetujuan teknis yang tersisa diperoleh, implementasikan Task 1 secara koheren pada branch M2 dan uji melalui APK debug sesuai §9.

M3 dan M4 tetap di luar cakupan. `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.
