# M2 — Rancangan Gerak Printer (Tiga Task)

**Status: ALUR OPERASIONAL TASK 1 DIKUNCI; RANCANGAN TEKNIS GERAK MASIH HARUS DIFINALKAN / BELUM DISETUJUI UNTUK CODING**

Tanggal pencatatan: 2 Januari 2027  
Repository: `yogaadiari-sys/Printer-Live`  
Branch dokumentasi: `project-notes`  
Branch source M2: `m2/engine-player-foundation-20270101`

Dokumen ini adalah catatan khusus untuk pekerjaan gerakan M2. Baca sebelum melanjutkan diskusi, membuat rancangan final, atau mengubah source gerak. Tujuannya agar arahan pengguna tidak perlu dijelaskan ulang bila chat terputus.

## 1. Pembagian kerja menjadi tiga task gerakan

Pengguna meminta pekerjaan gerak dibagi berdasarkan tiga kelompok kartu. Ketiganya merupakan tiga profil/tugas gerak berbeda, **bukan** tiga mesin, renderer, controller, atau Ticker terpisah.

1. **Task 1 — Free / Gift Small**
2. **Task 2 — Gift Large+**
3. **Task 3 — Dedication**

Ketiga task tetap harus berjalan melalui fondasi M2 yang sama: satu `PrinterEngineCanvas`, satu controller/timebase/Ticker, satu `PrinterStage` Canvas, satu renderer, satu player/decoder, dan satu audio manager. Tidak boleh membangun tiga mesin paralel.

## 2. Posisi standby — DISETUJUI ULANG OLEH PENGGUNA

Pengguna menyatakan setuju dengan posisi standby yang telah dipetakan. Gunakan kembali posisi dan sambungan dari `MECHANISM_MAPPING.md` serta `MECHANISM_MAPPING_v2.json`; jangan meminta persetujuan ulang atau mengubah geometri.

Koordinat standby pada kanvas 1536×1536 yang sudah tercatat:
- Crossbar: (206, 215), ukuran 1125×41.
- Slider kiri: (107, 176), ukuran 113×119.
- Slider kanan: (1318, 178), ukuran 110×115.
- Printhead: (670, 200), ukuran 195×127.
- Printhead berada di tengah crossbar dan lampu mati.

Persetujuan standby/geometri ini **bukan** persetujuan terhadap lintasan kerja, urutan fase, kecepatan, akselerasi, durasi, jeda, atau batas gerak runtime. Namun pengguna sudah mewajibkan gerakan return printhead ke posisi standby setelah Task 1; detail lintasan dan timing return tetap harus dirancang serta disetujui.

## 3. Task 1 — Free / Gift Small

Pengguna meminta tepat tiga gerakan utama dengan urutan berikut.

### Gerakan 1 — cetak foto profil dan ornamen
- Printhead melakukan **lima sapuan** untuk mencetak foto profil, dari bagian atas menuju bagian bawah foto.
- Keluaran foto profil harus muncul sinkron dengan posisi/progres printhead.
- Ornamen pada area yang sama juga harus muncul bersama sapuan printhead: ketika sapuan melewati bagian atas, bagian atas foto dan ornamen terkait ikut terlihat; proses berlanjut ke bawah sampai foto serta ornamen seluruhnya muncul.
- Foto profil dan ornamen tidak boleh muncul lebih dahulu secara penuh lalu printhead menyusul. Reveal harus mengikuti gerakan cetak yang sedang berlangsung.
- **DIKONFIRMASI ULANG PENGGUNA 2 JANUARI 2027:** lima sapuan membentuk pola zig-zag turun secara bergantian: (1) kiri → kanan, (2) kanan → kiri, (3) kiri → kanan, (4) kanan → kiri, (5) kiri → kanan. Setiap lintasan berada lebih rendah daripada lintasan sebelumnya. **Kelima lintasan sama-sama mencetak** dan reveal mengikuti arah gerak printhead; tidak ada lintasan balik kosong/non-cetak di antara sapuan.
- Yang sudah dikunci baru jumlah lintasan dan pola arah/penurunan. Titik awal/akhir tepat, jarak antarlintasan, transisi turun, rentang lintasan terhadap area foto, kecepatan, dan timing tetap belum ditentukan.

### Gerakan 2 — cetak nama / username
- Printhead bergerak dari kiri ke kanan mengikuti tulisan.
- Gerakan dibuat sedikit tersendat/berdenyut agar terasa seperti sedang menulis atau mencetak karakter, bukan satu luncuran halus tanpa karakter.
- Reveal tulisan harus mengikuti gerakan printhead. Detail pola jeda mikro, akselerasi, dan lintasan karakter belum ditetapkan.

### Gerakan 3 — cetak bingkai
Urutan lintasan yang diminta:
1. Mulai dari pojok kiri atas bingkai.
2. Bergerak ke pojok kanan atas.
3. Bergerak turun ke pojok kanan bawah.
4. Bergerak ke kiri menuju pojok kiri bawah.
5. Bergerak naik kembali ke pojok kiri atas, yaitu titik awal.

Karakter gerak:
- Cepat, terasa seperti gerakan memutar/menelusuri bingkai.
- Tidak boleh ada jeda berhenti pada sudut-sudut bingkai; perubahan arah harus berlangsung menyambung.
- Bingkai muncul mengikuti printhead menelusuri lintasannya, dan merupakan bagian terakhir setelah foto/ornamen serta nama.
- Jumlah putaran, profil tikungan, dan parameter geraknya belum ditetapkan.

### Gerakan 4 — return printhead ke standby (WAJIB bagian Task 1)
- Return dilakukan **setelah seluruh slot pada satu lembar selesai dicetak**, bukan setelah setiap kartu.
- Printhead/rakitan kembali ke posisi standby yang sudah disetujui. Return ini dilakukan **sebelum** kertas mulai bergerak; return dan feed tidak overlap.
- Gerakan return wajib masuk ke APK uji Task 1. Karakter gerak mengikuti video referensi, tetapi lintasan tepat, akselerasi, dan timing dibuat dari nol dan belum ditetapkan.

### Siklus lembar dan urutan slot kartu — KEPUTUSAN PENGGUNA DIKUNCI 2 JANUARI 2027

- Satu lembar Free/Gift Small memakai template aktif berkapasitas **4, 5, atau 6 kartu**. Aturan pemilihan pasangan template yang telah disetujui di SPEC tetap berlaku dan tidak diubah.
- Sistem membuat **satu urutan acak slot untuk satu lembar** sebelum pencetakan kartu pada lembar tersebut dimulai. Setiap slot aktif muncul tepat satu kali dalam urutan itu. Contoh lembar 4 kartu: slot 3 → 2 → 1 → 4. Untuk lembar 5 atau 6 kartu, prinsip pengacakannya sama.
- Pengacakan urutan slot berbeda dari pemilihan template: posisi dan susunan kartu pada template tidak berubah; yang berubah hanya urutan kartu mana yang dicetak dahulu.
- **Satu event cetakan yang masuk langsung mencetak satu kartu sampai selesai seluruh tahapnya:** foto profil dan ornamen → nama/username → bingkai. Printhead tidak boleh berpindah ke kartu lain di tengah proses kartu aktif.
- Setelah satu kartu selesai, sistem menunggu event cetakan berikutnya. Ketika event berikutnya datang, printhead berpindah ke slot berikutnya dalam urutan acak dan mencetak satu kartu penuh lagi. Jangan menunggu 4/5/6 event terkumpul sebelum mulai mencetak; satu event harus langsung diproses sampai tuntas.
- **Kertas tidak bergerak di antara kartu.** Kertas dan semua kartu yang sudah dicetak tetap pada lembar yang sama selama slot-slot berikutnya diisi.
- Setelah seluruh slot aktif pada lembar tersebut selesai dicetak: (1) printhead/rakitan kembali ke standby, lalu (2) kertas bergerak **tepat satu kali**. Gerakan feed ini membawa lembar penuh beserta kartu-kartunya menuju zona curl dan sekaligus menyiapkan/menghadirkan lembar kosong untuk siklus berikutnya. Return dan feed dilakukan berurutan, bukan bersamaan.
- Selama satu lembar belum penuh, tidak ada feed otomatis, feed parsial, atau feed di antara kartu. Bila hanya satu kartu yang masuk, kartu itu tetap dicetak sampai selesai lalu sistem menunggu cetakan berikutnya pada lembar yang sama.
- Konsekuensi yang harus diterima: bila event berikutnya tidak pernah datang, lembar tetap belum penuh dan tidak bergerak ke curl/lembar baru tidak dimajukan. Pengacakan slot juga dapat membuat jarak perpindahan printhead lebih jauh dibanding urutan berurutan; lintasan harus tetap mengikuti urutan acak, bukan diam-diam mengubahnya menjadi urutan terdekat.

## 4. Task 2 — Gift Large+

Urutan dasar sama dengan Task 1:
1. Cetak foto profil dan ornamen.
2. Cetak tulisan nama/username.
3. Cetak bingkai terakhir.

Perbedaan yang diminta:
- Gift Large+ mempunyai tulisan tambahan di bawah bingkai.
- Gerakan menulis nama/username pada Gerakan 2 juga digunakan untuk tulisan di bawah bingkai.
- Lintasan disesuaikan dengan lebar tulisan tambahan yang lebih besar; tidak boleh memaksakan panjang sapuan Free/Small bila teks membutuhkan rentang yang lebih lebar.
- Karakter geraknya tetap sedikit tersendat seperti menulis, dengan reveal sinkron terhadap printhead.
- Detail apakah nama di area lain juga ada pada template tertentu harus mengikuti isi komposisi template yang sebenarnya; jangan membuat elemen baru atau mengubah layout yang telah disetujui.
- Bingkai tetap menjadi tahap terakhir sesuai arahan pengguna.

## 5. Task 3 — Dedication

- Dedication memiliki profil gerak tersendiri, bukan menyalin tiga gerakan Task 1.
- Pengguna menunjuk bagian video referensi yang memperlihatkan **satu lembar dengan isi utama berupa tulisan**, bukan lembar yang berisi susunan beberapa kartu foto/gift.
- Gerakan Dedication diminta kurang lebih mengikuti karakter contoh video tersebut.
- Pemeriksaan video menemukan bagian lembar teks yang reveal-nya berlangsung berurutan dari teks bagian atas menuju baris-baris bawah. Printhead/rakitan terlihat berpindah mengikuti progres penulisan ke bagian yang lebih bawah.
- Ini hanya deskripsi visual kualitatif untuk menyamakan pemahaman. Urutan baris final, arah sapuan per baris, pola perpindahan antarbaris, bentuk akselerasi, jeda, dan batas gerak masih perlu dibahas bersama pengguna.

Video referensi yang diperiksa:
`/Screenrecorder-2026-12-10-05-44-04-957.mp4` (Library root). Bagian lembar teks/Dedication dapat dikenali dari satu halaman yang didominasi tulisan kutipan dan teks tambahan, bukan susunan kartu portrait. Jangan menganggap setiap bagian video sebagai Dedication; gunakan lembar teks tersebut sebagai referensi visual yang dimaksud pengguna.

## 6. Kecepatan dan sinkronisasi reveal

Arahan pengguna:
- Gerakan yang diinginkan **cepat**, kurang lebih seperti kecepatan yang terlihat dalam video referensi.
- Video hanya menjadi pembanding visual/kualitatif untuk rasa cepat dan karakter gerak. Jangan menyalin angka, durasi, frame count, lintasan, atau timing video ke runtime.
- Belum ada angka kecepatan, percepatan, durasi, jeda, travel, batas gerak, atau jumlah sapuan runtime yang disetujui.

Ketentuan reveal:
- Hasil cetak wajib sinkron dengan gerakan printhead.
- Khusus foto profil, reveal berjalan dari bagian atas ke bawah melalui lima sapuan zig-zag bergantian; setiap sapuan mencetak saat bergerak ke kiri atau ke kanan.
- Ornamen pada area foto muncul bersama bagian foto yang sedang dilewati printhead, sampai keseluruhan foto dan ornamen selesai terlihat.
- Nama/username muncul mengikuti gerakan menulis kiri-ke-kanan.
- Bingkai muncul paling akhir ketika printhead menelusuri lintasan bingkai.
- Task 2 mengikuti aturan yang sama, termasuk tulisan di bawah bingkai.
- Task 3 mengikuti urutan reveal tulisan Dedication yang akan disepakati berdasarkan pemahaman video.

Seluruh gerakan mekanisme, feed kertas, pergeseran kartu menuju curl, reveal, lampu, suara, serta perpindahan fase harus berasal dari satu timebase. Tidak boleh ada ticker atau timer terpisah untuk reveal maupun kertas. Lingkungan printer, meja, dan rel pemandu tetap statis; kertas bergerak selama fase feed dan artwork kartu yang telah tercetak harus mengikuti lembar yang sama sampai area curl. Urutan dan overlap return printhead terhadap feed kertas masih harus dipastikan dalam rancangan; kedua gerak wajib tersedia pada alur Task 1.

## 7. Lampu, suara, standby, return, dan media

- Pertahankan keputusan yang sudah ada: lampu mati pada standby dan perjalanan non-cetak; lampu hanya menyala selama fase pencetakan yang sesuai.
- Suara mekanis harus mengikuti fase dan gerakan aktual melalui satu audio manager. Audio final belum tersedia; jangan mengarang atau menganggap sampel final sudah ada.
- Video pendamping tetap merupakan file milik pengguna yang kelak diimpor melalui Pengaturan M4, bukan video permanen bawaan aplikasi. Satu ExoPlayer/decoder tetap dipakai.
- **Return printhead ke standby:** dilakukan setelah semua slot pada lembar terisi dan sebelum feed; tidak dilakukan di antara kartu dan tidak overlap dengan feed. Lintasan dan timing tepat mengikuti karakter visual video tetapi dibuat dari nol.
- **Feed kertas dan kartu menuju curl:** hanya sekali setelah satu lembar penuh selesai dicetak dan mekanisme kembali ke standby. Semua kartu yang sudah tercetak tetap menjadi bagian dari lembar itu dan bergerak bersama kertas menuju serta memasuki zona curl. Feed sekaligus menyiapkan lembar kosong berikutnya. Tidak ada feed di antara kartu atau feed parsial pada lembar yang belum penuh.
- **Posisi akhir kartu di curl — WAJIB:** setelah tergulung, kartu berhenti dan diam pada area oranye bertanda `MUKA CURL / LENGKUNG DEPAN` pada peta geometri pengguna. Seluruh kartu harus mengikuti kontur serta perspektif muka curl secara realistis; tidak boleh terlihat seperti gambar datar/tempelan, melayang, menembus permukaan, atau berubah bentuk secara aneh.
- Batas atas posisi akhir adalah garis oranye paling atas dari kotak `MUKA CURL / LENGKUNG DEPAN` (sekitar Y=1300 pada peta 1536×1536). Posisi akhir tidak boleh melewati garis tersebut ke arah atas. Zona transisi lengkung di atasnya sekitar Y=1220–1300 dan berbeda dari kotak muka curl; muka curl berada kira-kira Y=1300–1436. Kartu yang diam harus berada di dalam batas muka curl.
- Arahan video ini adalah target perilaku visual. Jangan menyalin angka waktu, jumlah frame, atau angka kecepatan video secara langsung ke runtime; profil akan dirancang dan dikalibrasi pada APK.

## 8. Fakta implementasi M2 saat ini

- `PrinterEngineCanvas`, `SingleTickerPrintController`, `PrintTimeline`, dan `PrinterStage` sudah tersedia dan terhubung.
- `PrinterStageFrameResolver` masih merupakan callback/titik sambung; belum ada lintasan/pose/reveal produksi.
- `PrinterStageFrame` sudah menyediakan posisi empat komponen, satu raster artwork transparan siap gambar, `revealClip`, dan input glow lampu.
- **Belum ada jalur gerak kertas/kartu:** `PrinterStageImages` saat ini memuat `PFP_Printer_Static_Background_With_Paper.png` sebagai satu gambar latar; `PrinterStage` menggambarnya utuh dan `PrinterStageFrame` belum menyediakan transform/clip untuk feed kertas atau occlusion curl. Karena itu gerak kartu sampai curl belum tersedia di source/APK saat ini, walaupun secara teknis dapat dibuat dalam renderer Canvas yang sama.
- Video referensi telah ditinjau ulang pada bagian gerak feed/curl dan return. Secara visual, lembar serta hasil cetak berlanjut ke area depan yang melengkung, sementara rakitan printhead kembali ke area parkir atas. Ini acuan visual kualitatif, bukan sumber parameter waktu.
- Peta tambahan pengguna (1536×1536) menandai zona transisi lengkung sekitar Y=1220–1300 dan kotak `MUKA CURL / LENGKUNG DEPAN` sekitar Y=1300–1436. Garis oranye atas kotak muka curl (sekitar Y=1300) menjadi batas tertinggi posisi akhir kartu. Ini batas visual 2D dari gambar, bukan ukuran fisik 3D.
- Artwork sudah disiapkan sebelum animasi melalui `PrinterArtworkComposer`; jangan membangun ulang artwork setiap frame.
- Source/test M2 terakhir yang divalidasi Run #53 tetap `2b2c87e4eb12b31543f365f11bbec9661e2f3532`. Run #53 lulus formatter, analyzer, dan 23 tes Flutter, tetapi tidak menguji gerakan atau menghasilkan APK.

## 9. Persyaratan performa mutlak

- Performa ringan adalah syarat wajib untuk seluruh tiga task, return printhead, dan feed kertas/kartu. Kualitas artwork, detail, kejernihan, perspektif, dan kelancaran gerak tidak boleh dikorbankan untuk menghemat RAM/CPU.
- Pertahankan satu renderer Canvas, satu controller/timebase/Ticker, satu player/decoder, dan satu audio manager. Gerak kertas dan kartu harus menjadi bagian dari timeline/job yang sama, bukan animasi atau ticker terpisah.
- Decoding, pemisahan/persiapan aset, komposisi kartu, pembuatan mask/geometri dasar, dan pemetaan awal harus selesai sebelum gerak dimulai. Dilarang decode file, membangun ulang artwork/teks, membuat bitmap besar, melakukan loop manipulasi piksel CPU, atau memuat aset dari disk setiap frame.
- Saat frame berjalan, pekerjaan dibatasi pada perhitungan posisi/progres dari timeline dan penggambaran raster/cache yang telah siap dengan transformasi serta clip yang diperlukan. Gunakan ulang geometri/clip statis sejauh memungkinkan. Hindari simulasi fisika penuh, shader berat, blur berulang, dan efek yang tidak memberi peningkatan visual terukur.
- Gambar latar resmi tetap sumber visual. Pemisahan lingkungan statis, bidang kertas, dan penutup/occlusion curl harus mempertahankan komposit posisi awal agar cocok dengan preview yang telah diterima. Detail teknik final belum dikunci; harus dipilih setelah audit serta pengukuran.
- Kartu pada curl membutuhkan penyesuaian perspektif/lengkungan. Pilih deformasi/mesh/strip/clip paling sederhana yang terlihat benar dan tetap ringan; jumlah subdivisi atau teknik final belum dikunci. Menggeser raster datar saja memang lebih murah, tetapi berisiko tampak mengambang atau menembus permukaan dan tidak boleh dipakai bila hasil visualnya gagal.
- Klaim performa hanya boleh dibuat setelah APK debug diuji pada perangkat sasaran. Ukur frame drop/jank, CPU, RAM, dan kestabilan ketika mekanisme, feed kertas, player, serta audio berjalan bersama. Jika metode terpilih berat, sederhanakan implementasi/geometri tanpa mengurangi kualitas yang terlihat; jangan mengecilkan resolusi artwork sebagai jalan pintas.
- **APK wajib pada setiap run Task 1:** setiap GitHub Actions run yang mengimplementasikan, mengubah, memperbaiki, atau memvalidasi gerakan Task 1 wajib menghasilkan APK debug yang bisa dipasang dan diuji di HP dari SHA source yang sama. APK harus memuat lima scan foto, gerakan menulis nama, penelusuran bingkai, return printhead ke standby, dan jalur uji feed kertas/kartu sampai berhenti di curl. Dilarang menjalankan run Task 1 motion yang hanya berisi tes/analyzer tanpa APK. Jika aspek visual juga dinilai, PNG preview harus dihasilkan pada run yang sama bersama APK. Aturan ini tidak berlaku pada perubahan dokumentasi-only yang tidak mengubah atau menjalankan Task 1.

## 10. Hal yang belum disetujui — jangan diisi dengan tebakan

- Titik awal/akhir, jarak turun, jarak antarlintasan, transisi antar-sapuan, serta cara reveal menyatu di ujung lintasan zig-zag.
- Detail gerakan menulis yang sedikit tersendat: bentuk gerak mikro dan transisi antarhuruf.
- Jumlah putaran bingkai dan bentuk tikungan tanpa berhenti di sudut.
- Urutan/lintasan tepat untuk baris-baris teks Dedication.
- Lintasan return printhead/rakitan setelah seluruh lembar selesai dan sebelum feed, termasuk jalur mekanik, transisi, kecepatan, dan durasi.
- Lintasan feed tunggal setelah lembar penuh, transform artwork yang ikut bergerak, bentuk masuk/keluar zona curl, clipping/occlusion, dan deformasi perspektif pada muka curl; posisi akhir harus berada di kotak muka curl tanpa melewati batas oranye atas.
- Lintasan perpindahan printhead antar-slot acak ketika event cetakan berikutnya datang.
- Pemisahan layer latar/kertas/curl yang mempertahankan tampilan awal, metode render paling ringan, serta hasil pengukuran performa APK.
- Profil akselerasi, kecepatan, durasi, jeda, travel, batas gerak, lampu per subfase, dan event audio.
- Strategi uji serta parameter final yang harus dikalibrasi melalui APK debug di perangkat; APK Task 1 harus menguji cetak, return ke standby, feed kertas/kartu, dan posisi akhir diam di curl.

## 11. Gerbang sebelum implementasi

1. Keputusan alur operasional Task 1 kini sudah jelas: lima scan zig-zag dua arah, satu kartu dituntaskan per event, urutan slot acak per lembar, dan feed tunggal setelah lembar penuh. Jangan mengulang klarifikasi yang sudah dijawab.
2. Lengkapi **rancangan teknis Task 1 saja**: lintasan antarslot, lintasan detail zig-zag, gerakan tulisan/nama, bingkai, return setelah lembar penuh, serta feed/kartu sampai curl.
3. Audit pilihan teknik Canvas/mask/deformasi dan risiko performa; jelaskan fakta, usulan, kelebihan, kelemahan, serta cara APK akan diukur. Jangan menjanjikan performa sebelum hasil perangkat tersedia.
4. Dapatkan persetujuan eksplisit pengguna atas rancangan teknis Task 1 lengkap sebelum coding atau penguncian parameter runtime.
5. Baru setelah itu implementasikan resolver/profil dan feed kertas pada fondasi M2 yang ada. Jangan membuat mesin, renderer, controller, Ticker, player, audio manager, atau komposer artwork baru.
6. Setiap run yang mengerjakan kode/validasi gerakan Task 1 wajib menghasilkan APK debug installable pada run yang sama, termasuk ketika hanya memperbaiki sebagian gerakan Task 1. APK harus mencakup lima scan zig-zag, tulisan, bingkai, perpindahan antar-slot, return printhead ke standby, serta feed/kartu sampai curl. Sertakan PNG pada run yang sama bila aspek visual juga dinilai.

M3 (queue/consumer produksi) dan M4 (UI importer video) tetap di luar cakupan. `commonMsgIdVerified=false` wajib dipertahankan; Gift LIVE produksi dan auto-print tetap nonaktif.


## 12. Checkpoint terbaru — alur slot acak dan feed sekali per lembar diterima — 2 Januari 2027

### Keputusan pengguna yang sudah dikunci
- Lima sapuan foto/ornamen adalah zig-zag turun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. **Semua arah mencetak**; tidak ada lintasan balik kosong.
- Satu event cetakan langsung menyelesaikan satu kartu penuh: foto+ornamen, nama, lalu bingkai. Tidak boleh berpindah ke kartu lain sebelum satu kartu selesai.
- Slot kartu pada template 4/5/6 diacak satu kali untuk setiap lembar; setiap slot aktif dipakai tepat sekali. Contoh: 3→2→1→4 pada template 4 kartu. Pemilihan template tetap mengikuti aturan pasangan yang sudah disetujui dan terpisah dari pengacakan slot.
- Setelah satu kartu tuntas, tunggu event cetakan berikutnya; saat event berikutnya datang printhead bergerak ke slot acak berikutnya. Jangan menunggu seluruh lembar terkumpul untuk memulai pencetakan.
- Tidak ada feed di antara kartu. Setelah semua slot pada satu lembar terisi, printhead kembali ke standby, kemudian kertas bergerak tepat satu kali untuk membawa lembar penuh/kartu ke curl dan menghadirkan lembar kosong berikutnya. Return mendahului feed dan keduanya tidak overlap.
- Jika lembar belum penuh, kertas tidak bergerak dan tidak ada feed parsial/otomatis.

### Yang belum selesai (rancangan teknis, bukan ketidakjelasan alur pengguna)
- Titik/koordinat lintasan, jarak sapuan, transisi zig-zag, lintasan antar-slot acak, pola micro-stutter nama, kurva sudut bingkai, lintasan return, dan bentuk/timing feed belum ditetapkan.
- Layer latar/kertas/curl perlu dipersiapkan agar komposit awal tetap sama; teknik mask/occlusion dan deformasi perspektif/kurva curl masih perlu dipilih setelah audit aset/source.
- Lampu tetap mati pada standby/perjalanan non-cetak dan menyala pada fase pencetakan; detail event audio mengikuti gerak, tetapi audio final belum tersedia.
- Semua lintasan/timing dibuat dari nol. Video hanya acuan visual kualitatif; jangan menyalin durasi, speed, frame count, atau lintasan.
- Tidak ada source code yang diubah, tidak ada APK/Actions dijalankan dalam checkpoint dokumentasi ini. Rancangan teknis Task 1 harus disetujui sebelum coding.