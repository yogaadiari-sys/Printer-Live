# START_HERE — PFP Printer Android

Dokumen ini adalah pintu masuk wajib untuk setiap sesi ChatGPT yang mengerjakan repository ini.

## Identitas proyek

- Repository: `yogaadiari-sys/Printer-Live`
- Branch aplikasi: `main`
- Branch dokumentasi: `project-notes`
- Status: pembangunan ulang dari nol. Tidak ada source code lama yang menjadi fondasi implementasi baru.
- Sumber kerja resmi artwork, layout, dan aset mekanisme yang sudah disediakan pengguna adalah Library ChatGPT, folder `/PFP Printer - Aset APK Baru`; video LIVE acuan berada di Library root. Semua aset artwork yang dibutuhkan untuk pekerjaan saat ini sudah tersedia di Library, sehingga tidak ada kebutuhan mencari atau mengambil aset dari tempat lain. Aset bawaan yang dipakai aplikasi harus diperiksa lalu dimasukkan ke repository/APK. Video pendamping tetap merupakan file milik pengguna yang diimpor melalui Pengaturan M4 dan disimpan lokal; jangan membundel video pengguna/fixture sebagai konten produk permanen.
- Bahasa catatan: Indonesia.

## Cara berkomunikasi dengan pengguna

- Selalu gunakan Bahasa Indonesia yang sederhana dan mudah dipahami orang yang tidak memahami pemrograman.
- Anggap pengguna sebagai orang awam. Jangan menganggap pengguna memahami istilah, singkatan, kode, atau cara kerja teknis.
- Jika istilah teknis memang perlu dipakai, jelaskan artinya dengan kalimat sehari-hari.
- Saat melaporkan pekerjaan, jelaskan apa yang berubah, apa manfaatnya, apa yang belum selesai, dan apakah ada keputusan yang perlu dibuat pengguna.
- Jangan meminta pengguna membaca kode atau log teknis untuk memahami masalah. Terangkan inti masalah dan pilihan yang tersedia.
- Ajukan satu pertanyaan paling penting dalam satu waktu; jangan mengulang pertanyaan yang sudah dijawab di catatan.

## Urutan wajib saat chat baru dimulai

Sebelum mengubah kode, menjalankan tes, membuat APK, atau memberi klaim tentang kondisi proyek:

1. Periksa repository dan branch yang benar-benar aktif. Jangan mengandalkan nama repository, commit, atau status dari ingatan chat.
2. Baca file ini (`START_HERE.md`).
3. Baca `CURRENT_STATE.md` untuk mengetahui HEAD, kondisi aplikasi, pekerjaan aktif, serta langkah berikutnya.
4. Baca bagian SPEC yang berkaitan dengan pekerjaan.
5. Buka bagian relevan di `DECISION_LOG.md` sebelum mengubah hal yang pernah diuji atau diputuskan.
6. Untuk pekerjaan mekanisme printer, baca `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`. Jangan gunakan `MECHANISM_MAPPING_v1.json`; file itu sudah ditandai usang karena titik sambung crossbar pada slider keliru.
7. Untuk setiap diskusi atau implementasi gerak M2, baca `M2_MOTION_DESIGN.md` pada branch `project-notes`. Dokumen tersebut menyimpan tiga task, alur Task 1 Free/Small yang sudah dikunci (zig-zag, satu kartu tuntas per event, urutan slot acak, satu feed per lembar), return sebelum feed, batas kotak oranye curl, syarat APK setiap run Task 1, syarat performa, acuan video, dan rincian teknis yang masih terbuka.
8. Periksa source code dan aset aktual yang menjadi dasar perubahan. Catatan tidak menggantikan pemeriksaan implementasi.

Jika branch `project-notes` atau repository tidak dapat dibaca, jangan menebak kondisi proyek dan jangan membuat perubahan berisiko. Jelaskan hambatan yang benar-benar ditemukan. Jangan meminta pengguna mengulang informasi yang sudah ada di catatan.

**Aturan kesinambungan utama:** `CURRENT_STATE.md` adalah titik sambung utama antar-chat. Setiap chat baru harus mengetahui dari sana apa yang sudah selesai, apa yang belum selesai, keputusan yang sudah disetujui, hal yang masih menunggu jawaban, dan satu langkah berikutnya. Memori percakapan hanya membantu; jangan menjadikannya pengganti kondisi GitHub yang terbaru.

## Titik sambung aktif — alur Task 1 Free/Small dikunci; lanjutkan rancangan teknis (2 Januari 2027)

- Repository resmi: `yogaadiari-sys/Printer-Live`; branch aplikasi `main`; branch kerja M2 `m2/engine-player-foundation-20270101`; branch catatan `project-notes`. Periksa HEAD live setiap chat baru; jangan mengandalkan SHA dari dokumen/chat.
- Saat diverifikasi sebelum checkpoint ini: HEAD `main` `da7b8dd32aacdece16fc22150015a20bf04905f7` (README/docs-only); HEAD M2 `40c493bc9db722150f525aff672908ae596ce8da` (README/docs-only); source/test M2 yang diformat dan divalidasi Run #53 tetap tree `2b2c87e4eb12b31543f365f11bbec9661e2f3532`. M2 belum digabung ke `main`.
- HEAD `project-notes` setelah sinkronisasi ini akan berubah; ambil nilai aktual melalui GitHub pada awal chat baru.
- M1 selesai. Jangan mengulang fondasi LIVE/PrintJob/database/segmentasi atau membangun ulang fondasi M2.
- M2 sudah memiliki satu `PrinterEngineCanvas`, satu controller/timebase/Ticker, satu `PrinterStage` Canvas, `SyntheticPrintJob`, arsip 32 aset, `PrinterArtworkComposer`, satu bridge Media3 ExoPlayer, satu audio manager, dan font yang dibutuhkan. Jangan menambah renderer/controller/Ticker/player/audio manager paralel.
- Komposisi statis Run #53 diterima pengguna. Run #53 lulus formatter, analyzer, dan 23 tes Flutter; tidak menghasilkan APK dan tidak menguji gerakan/performa perangkat.
- **Cakupan chat berikutnya: Task 1 Free/Gift Small saja.** Jangan membuka Task 2 Large+ atau Task 3 Dedication kecuali diminta.

### Keputusan alur Task 1 yang sudah jelas — JANGAN TANYAKAN ULANG

1. **Cetak foto/ornamen:** lima sapuan zig-zag turun: kiri→kanan, kanan→kiri, kiri→kanan, kanan→kiri, kiri→kanan. Semua lima arah mencetak dan reveal foto/ornamen mengikuti printhead. Tidak ada sapuan balik kosong.
2. **Tahapan tiap kartu:** satu event cetakan langsung menyelesaikan satu kartu utuh dengan urutan foto profil+ornamen → nama/username → bingkai. Printhead tidak boleh berpindah ke kartu lain di tengah proses kartu yang aktif.
3. **Slot acak:** template 4/5/6 kartu dipertahankan pada posisi yang telah disetujui. Urutan slot diacak sekali untuk setiap lembar dan setiap slot aktif dicetak tepat sekali; contoh template 4 kartu: 3→2→1→4. Pengacakan slot terpisah dari pemilihan template.
4. **Perilaku LIVE:** satu kartu yang masuk harus langsung diproses sampai selesai. Setelah itu sistem menunggu event selanjutnya; saat event datang, printhead menuju slot acak berikutnya. Sistem tidak menunggu 4/5/6 event terkumpul lebih dahulu.
5. **Kertas/feed:** tidak bergerak antar-kartu. Setelah seluruh slot lembar terisi, printhead kembali ke standby, kemudian kertas feed tepat satu kali. Feed membawa lembar penuh beserta kartu ke zona curl dan sekaligus menyiapkan lembar kosong berikutnya. Tidak ada feed parsial/otomatis saat lembar belum penuh.
6. Return printhead mendahului feed dan tidak overlap dengan feed. Kartu tetap melekat pada kertas, mengikuti perspektif/kelengkungan curl, dan berhenti di kotak oranye muka curl tanpa melewati batas atasnya.

### Fakta implementasi dan batas

- Source M2 terakhir yang divalidasi Run #53 belum mempunyai resolver gerak produksi, jalur feed, transform artwork mengikuti kertas, atau occlusion/deformasi curl. Background saat ini masih satu bitmap gabungan printer/kertas/curl; jangan menyatakan fitur gerak sudah diimplementasikan.
- Tidak ada kode/Actions/APK baru dari checkpoint konsultasi ini. Geometri dan layout yang disetujui tidak dibuka ulang.
- Detail teknik Task 1 masih harus dirancang: titik/lintasan zig-zag dan perpindahan antar-slot, pola micro-stutter tulisan, kelancaran sudut bingkai, lintasan return, pemisahan layer dan teknik mask/occlusion/deformasi curl, event lampu/audio, serta parameter timing/kecepatan dari nol.
- Risiko yang perlu dinilai: urutan slot acak dapat memperpanjang jarak perpindahan printhead; lembar yang belum penuh tidak akan maju ke curl sampai slot tersisa terisi. Jangan mengubah kebijakan itu tanpa persetujuan pengguna.
- Setiap run yang mengubah/menguji gerakan Task 1 wajib menghasilkan APK debug installable dari SHA yang sama. Bila preview visual ikut dinilai, PNG juga wajib dari run/SHA yang sama. Build APK bukan kebutuhan untuk perubahan dokumentasi-only.
- Tetap satu renderer Canvas, satu controller/timebase/Ticker, satu player/decoder, satu audio manager. Semua parameter gerak dibuat dari nol; video hanya referensi visual kualitatif. M3/M4 di luar cakupan; `commonMsgIdVerified=false`; Gift LIVE produksi dan auto-print tetap nonaktif.

### Langkah berikutnya di chat baru

Baca lagi `START_HERE.md`, `CURRENT_STATE.md`, bagian relevan `SPEC.md`, `DECISION_LOG.md`, `M2_MOTION_DESIGN.md`, `MECHANISM_MAPPING.md`, `MECHANISM_MAPPING_v2.json`, lalu audit source M2/assets/workflow aktual. Jangan mengulang pertanyaan yang sudah dijawab di atas. Lanjutkan merancang **teknik Task 1**, bedakan fakta dan usulan, tunjukkan kelebihan/risiko performa, dan minta persetujuan eksplisit sebelum coding atau menetapkan angka runtime.

## Aturan kerja yang tidak boleh dilanggar

### A. Tujuan utama adalah menyelesaikan aplikasi

- Utamakan source code, hasil cetak, animasi, stabilitas, dan APK yang dapat diuji.
- Dokumentasi dibuat secukupnya untuk menjaga kesinambungan; jangan menjadikan administrasi sebagai pekerjaan utama.
- Hindari micro-task buatan. Gabungkan perubahan yang saling bergantung menjadi satu rangkaian yang bisa diverifikasi.
- Jangan berhenti pada teori, log, atau tautan workflow ketika pengguna meminta APK untuk diuji.

### B. Jangan menebak

- Sebelum mengubah geometri, bingkai, mask, posisi layer, waktu gerakan, atau ukuran raster, periksa sumber aset, layout, kode, dan hasil visual yang relevan.
- Jangan mengarang angka ukuran atau durasi. Ukur dari sumber atau kalibrasi dengan hasil yang dapat ditinjau.
- Area visual printer menempati 50% dari tinggi area konten APK (area aplikasi di bawah status bar Android); lebarnya hampir memenuhi layar sesuai screenshot. Jangan menafsirkan angka 50% sebagai lebar panel.
- Bedakan fakta terverifikasi, asumsi sementara, dan hal yang belum diketahui.
- Jangan menyatakan tes, APK, atau pembaruan dokumentasi berhasil sebelum hasilnya benar-benar tersedia dan diperiksa.

### C. Arsitektur dan performa

- Pertahankan satu print queue, satu consumer, satu alur Canvas renderer, satu controller/timebase, dan satu ticker animasi.
- Pasangan template utama per tier sudah tercantum di `SPEC.md` bagian 13.3: Small `02_small_rose`/`03_small_ribbon`; Large `04_large_spotlight`/`05_large_comet`; Very Large `06_very_large_emerald`/`07_very_large_diamond`; Super `08_super_ruby_crown`/`09_super_ruby_flourish`. Free tetap `01_free_classic`; dedication Large+ memakai artwork tetap yang sesuai tier dan tidak ikut diacak.
- Untuk setiap kartu individual dari suatu tingkatan gift berbayar, pilih satu ID template dari pasangannya secara acak sederhana dan seimbang sekali saat kartu dibuat. Pengulangan template yang sama boleh terjadi; jangan menambah sistem anti-pengulangan atau mengacak ulang setiap frame.
- Pertahankan geometri khusus `04_large_spotlight` yang sudah disetujui: artboard 1640×1500, footer 390 px, baseline Follow 1436 px, Gratitude minimum 96 px; jangan menggantinya dengan angka berbeda yang ada dalam JSON ZIP v2. Bila `fit` menyebut min88, selaraskan ke min96.
- Konektor LIVE harus terpisah dari antrean dan mesin cetak melalui satu bentuk event internal yang stabil. Paket konektor tertentu hanya boleh digunakan di dalam adapter miliknya.
- Gunakan pendekatan paling sederhana yang memenuhi hasil visual. Default-nya adalah Canvas 2D dan raster siap gambar.
- Jangan menambah renderer, ticker, controller, queue, service, paket, shader, atau simulasi fisika paralel tanpa kebutuhan terukur.
- Jangan memproses ulang artwork, decode gambar, membaca JSON layout, atau membuat bitmap baru pada setiap frame.
- Batasi cache dan lepaskan resource gambar sementara saat tidak lagi diperlukan.
- Kehalusan animasi tidak boleh dibeli dengan konsumsi memori yang tidak terkendali.
- Sasaran performa adalah **pemakaian RAM/CPU serendah mungkin tanpa menurunkan kualitas visual, kejernihan artwork, ketepatan gerakan, atau kelancaran cetak**. Ini syarat mutlak untuk tiga task, return printhead, serta feed kertas/kartu sampai curl. Semua gerak memakai satu timeline/Ticker/renderer; tidak ada decode atau pembuatan bitmap besar per frame. Klaim performa wajib didukung pengukuran APK di perangkat sasaran. Jangan mengecilkan raster, mengurangi detail, memperpendek fase, atau menurunkan kualitas hanya demi angka RAM yang lebih kecil.
- Pilih metode yang paling sederhana, ringan, stabil, dan mudah dipelihara selama hasil visualnya tetap maksimal. Hilangkan pekerjaan berulang, gunakan ulang aset yang sudah disiapkan, batasi cache/resource, dan hentikan pekerjaan animasi saat idle sebelum mempertimbangkan teknologi yang lebih rumit.
- Optimasi harus berdasarkan audit source dan pengukuran. Catat beban yang benar-benar diukur; jangan menyebut aplikasi paling ringan atau menjanjikan performa sebelum APK diuji pada HP sasaran.

### D. GitHub Actions dan penggunaan sumber daya

**SYARAT MUTLAK — hemat GitHub Actions dan lindungi akun pengguna.** Penggunaan Actions harus seminimal mungkin. Pengguna secara khusus meminta agar workflow yang berulang dan tidak perlu tidak dibuat, karena pemakaian berlebihan dikhawatirkan berisiko pada akun GitHub. Jangan menganggap hal ini sekadar preferensi.

- **Dilarang mengirim perubahan setengah jadi hanya untuk memicu Actions.** Jangan membuat commit kecil berturut-turut untuk memperbaiki formatter, lalu analyzer, lalu tes, bila masalah-masalah tersebut bisa ditemukan dan dibereskan dalam satu audit sebelum run.
- Sebelum satu run, buat inventaris pengujian: tandai mana yang sudah lulus pada SHA yang tidak berubah, mana yang belum pernah diuji, mana yang gagal, dan mana yang memang memerlukan LIVE nyata/perangkat. Jangan ulangi tes yang sudah lulus kecuali source terkait berubah.
- Gabungkan seluruh tes otomatis tambahan yang masih relevan dan dapat diuji tanpa data LIVE/perangkat ke dalam satu batch source/test yang koheren. Jalankan formatter, analyzer, seluruh tes root, serta analyzer/tes paket vendor dalam satu workflow gabungan yang sudah ada. Jangan membuat workflow atau run khusus untuk satu tes kecil.
- Selesaikan peninjauan source, penulisan seluruh tes yang direncanakan, pemeriksaan format, import, dependency, konfigurasi, dan audit statis **sebelum** menjalankan Actions. Jangan gunakan Actions sebagai formatter interaktif atau alat untuk menemukan kesalahan sintaks/format yang dapat dicegah sebelumnya.
- Satu batch yang sudah siap hanya boleh memicu satu run validasi gabungan. Jangan membuat run duplikat, paralel, atau diagnostik. Branch `project-notes` tidak boleh memicu workflow aplikasi.
- Bila ada kegagalan nyata, baca seluruh log dan kumpulkan semua penyebab yang diketahui. Perbaiki bersama-sama, tambahkan tes regresi yang relevan, audit ulang semua perubahan, baru jalankan satu validasi gabungan berikutnya. Jangan melakukan percobaan satu-per-satu.
- Run tambahan hanya dibenarkan bila ada perubahan source baru yang diperlukan setelah kegagalan yang benar-benar ditemukan, atau ada gerbang teknis/perangkat yang berbeda dan tidak mungkin digabungkan. Alasan run tambahan harus dicatat; bukan untuk mencoba-coba.
- Jangan menyatakan jumlah run lebih hemat sebagai jaminan tidak akan terjadi suspend. Penyebab suspend akun terdahulu tidak boleh ditebak; disiplin ini adalah pengamanan wajib untuk menghindari pemakaian Actions yang tidak perlu dan mengurangi risiko pembatasan akun.
- GitHub Actions **boleh dan dapat digunakan** ketika memang menjadi cara yang diperlukan atau satu-satunya cara praktis untuk menjalankan tes/build. Jangan menganggap Actions terlarang. Yang dilarang adalah menjalankan workflow secara serampangan sebelum source siap diperiksa.
- Kesalahan yang wajib dicegah: memakai run Actions untuk menemukan kesalahan kode yang sebenarnya sudah bisa diketahui dari pemeriksaan source, struktur folder, dependensi, konfigurasi, atau tes sebelum tombol Run ditekan.
- Sebelum setiap workflow, lakukan **gerbang pemeriksaan awal (preflight)** berikut pada commit yang akan diuji:
  1. Pastikan repository, branch, dan SHA commit yang akan dijalankan benar. Periksa seluruh perubahan pada commit/batch tersebut, bukan hanya file terakhir yang diedit.
  2. Periksa pohon file dan seluruh hubungan source: semua import mengarah ke file yang ada; paket lokal dan path dependency benar; tidak ada kelas/fungsi yang dirujuk tetapi belum dibuat; nama file dan huruf besar-kecil path sesuai.
  3. Periksa `pubspec.yaml`, versi SDK, dependency, lockfile bila digunakan, script, konfigurasi Android, dan seluruh file yang dirujuk workflow. Pastikan perintah, working directory, output, serta lokasi artifact masuk akal.
  4. Baca file workflow yang benar-benar akan dipakai. Periksa trigger, branch/path filter, versi action, versi SDK, permission, secret yang diperlukan, urutan job, kondisi build, dan lokasi artifact. Pastikan satu perubahan tidak memicu dua workflow atau dua run yang sama melalui kombinasi `push`, `pull_request`, dan trigger lain.
  5. Lakukan audit kode secara statis terlebih dahulu. Bila Dart/Flutter tersedia, jalankan formatter, analyzer, dan tes relevan secara lokal. Selesaikan semua masalah yang sudah diketahui sebelum memakai Actions.
  6. Bila alat lokal tidak tersedia, jangan berpura-pura sudah menjalankan tes. Tetap lakukan audit source dan konfigurasi sampai tidak ada blocker yang terlihat. Catat dengan jelas bahwa hasil runtime masih belum diketahui; Actions boleh dipakai untuk membuktikan bagian runtime tersebut.
- Jika semua gerbang awal lolos dan Actions diperlukan, setelah inventaris tes lengkap jalankan **satu workflow gabungan pada satu SHA yang sudah diperiksa**. Satu batch koheren cukup satu run validasi; seluruh tes baru yang dapat dijalankan otomatis harus sudah dimasukkan sebelum run. Jangan membuat run paralel/duplikat atau run untuk tes yang sudah lulus pada source yang tidak berubah. Bila build APK memang dibutuhkan, masukkan sebagai tahap workflow yang sama hanya bila dependensi dan konfigurasi build-nya sudah siap.
- Jika workflow gagal, buka job dan langkah yang gagal, baca log penyebab sebenarnya, cocokkan dengan source/config yang dijalankan, lalu perbaiki seluruh penyebab yang sudah diketahui dalam commit baru. Jangan mengulang SHA yang sama tanpa perubahan dan alasan teknis yang jelas. Ulangi hanya setelah preflight dilakukan lagi.
- Setelah workflow berhasil, periksa status setiap job dan artifact yang dihasilkan. Pastikan file APK benar-benar tersedia, ukurannya masuk akal, dan dapat diunduh sebelum menyebutnya sebagai hasil. Simpan SHA commit, tautan run, hasil tes/build, serta nama artifact di catatan proyek.
- Jangan menjalankan workflow hanya untuk memperbarui dokumentasi. Branch `project-notes` tidak boleh memicu build atau tes aplikasi.
- Jangan menjalankan workflow pada source yang belum diaudit hanya karena ingin cepat mengetahui apakah kode bisa dikompilasi. Kecepatan tidak menggantikan pemeriksaan kesiapan.
- Build APK hanya ketika dibutuhkan untuk evaluasi perangkat, diminta pengguna, atau menjadi deliverable tahap tersebut. Hindari build berulang untuk perubahan kecil.
- Untuk workflow utama, push biasa tetap memicu validasi. `BUILD_APK: 'false'` berarti build dilewati. Saat APK dibutuhkan, ubah `BUILD_APK` menjadi `'true'` di workflow branch yang dipakai lalu push perubahan tersebut; build dan upload otomatis menjadi bagian run yang sama. Kembalikan sakelar ke `'false'` setelahnya. Periksa artifact sebelum membagikan APK.
- Hindari workflow yang terpicu pada perubahan dokumentasi/non-aplikasi atau oleh beberapa trigger yang menggandakan run. Bila workflow belum ada atau konfigurasi yang ada belum cocok, periksa dan siapkan workflow yang benar terlebih dahulu; jangan menekan Run pada workflow yang tidak sesuai.

### E. ATURAN MUTLAK — deliverable wajib untuk setiap jenis penilaian

Aturan ini berlaku untuk **semua chat, semua sesi, semua branch, dan semua milestone** PFP Printer Android. Jangan menunggu pengguna mengingatkan atau meminta preview/APK lagi.

1. **Jika suatu perubahan/run memerlukan penilaian visual oleh pengguna, run tersebut WAJIB menghasilkan preview visual yang dapat dibuka/diunduh pengguna.** Minimal PNG hasil render aktual dari implementasi dan aset/layout yang sedang diuji. Preview harus menampilkan konteks yang memang perlu dinilai—misalnya printer utuh, kertas, posisi artwork, dan template—bukan hanya screenshot source code, log, koordinat, atau raster transparan yang terpisah bila yang perlu dinilai adalah hasil di atas kertas.
2. Preview harus mewakili hasil implementasi yang sebenarnya, memakai aset dan geometri repository yang disetujui serta data contoh/fixture yang jelas ditandai. Sertakan semua variasi relevan yang sedang dinilai; untuk perubahan template/komposisi, jangan hanya menampilkan satu contoh bila perubahan mencakup beberapa template atau pola. Raster transparan boleh disertakan sebagai bahan teknis tambahan, bukan pengganti preview adegan lengkap ketika penempatannya di printer/kertas perlu dinilai.
3. **Jika suatu perubahan/run memerlukan penilaian gerakan atau audio pada perangkat, run yang sama WAJIB menghasilkan APK debug yang benar-benar dapat dipasang dan diuji pengguna.** APK harus memuat jalur uji yang memungkinkan gerakan/audio yang dimaksud diuji tanpa bergantung pada Gift LIVE produksi atau data eksternal yang belum tersedia. Untuk audio, jangan menganggap file berhasil dibundel atau terdengar hanya karena analyzer/tes lulus.
4. Jika satu batch membutuhkan penilaian visual sekaligus gerakan/audio, run yang sama wajib mengunggah **preview visual DAN APK uji**. Preview tidak menggantikan APK; APK tidak menggantikan preview.
5. Deliverable harus dihasilkan oleh pipeline/run yang memvalidasi source yang sama, lalu diunggah sebagai artifact yang bisa diunduh. Sebelum menyatakan siap dinilai, pastikan artifact benar-benar tersedia, nama/jenis/ukuran masuk akal, dapat diunduh, dan cocok dengan SHA source yang diuji. Berikan tautan langsung ke file, bukan hanya tautan halaman Actions atau repository.
6. **Tes otomatis, formatter, analyzer, log, atau status CI sukses tidak pernah menggantikan penilaian visual/perangkat yang diminta.** Jangan menyatakan pekerjaan visual/gerakan/audio selesai atau diterima sebelum pengguna mendapat deliverable yang diwajibkan dan hasilnya dinilai.
7. Rencanakan jenis deliverable sebelum run. Masukkan tahap render preview dan/atau build APK ke workflow gabungan yang sama sebelum memicu Actions. Jika workflow belum mampu menghasilkan deliverable yang diwajibkan, perbaiki dan audit workflow terlebih dahulu dalam batch yang sama; jangan menjalankan test-only run lalu menunda preview/APK ke run terpisah yang sebenarnya sudah dapat dipersiapkan.
8. Tetap hemat Actions: gabungkan perubahan dan variasi relevan dalam satu batch/run yang siap. Ketentuan deliverable ini **bukan** izin membuat APK atau run berulang untuk setiap perubahan kecil. Run validasi kode biasa yang tidak memerlukan penilaian visual/perangkat boleh melewati preview/APK.
9. Untuk penilaian gerakan, GIF/video capture aktual boleh disertakan sebagai bukti tambahan, tetapi **APK yang dapat diuji tetap wajib**. GIF hanya boleh disebut sebagai gerakan aktual bila benar-benar direkam dari implementasi yang sedang diuji; slideshow layout statis bukan animasi printer.
10. Laporkan dengan jelas jenis penilaian yang diperlukan, artifact yang dihasilkan, SHA source, apa yang benar-benar diuji, serta batasan yang masih ada. Bila preview atau APK gagal dibuat/diunggah, statusnya belum siap dinilai; jelaskan blocker dan jangan mengganti deliverable dengan klaim tes lulus.

**Penerapan pada checkpoint aktif (Run #53):** artifact pfp-m2-visual-previews-53 (ID `18413843545`) berisi 15 PNG full-scene dan contact sheet. Pengguna menyatakan komposisi statis tersebut diterima dan disetujui pada 2 Januari 2027. Tidak perlu menampilkan ulang atau meminta approval kedua. Run #53 tetap tidak menghasilkan APK dan tidak menguji gerakan/audio/performa pada perangkat; penilaian gerakan/audio kelak wajib menghasilkan APK debug installable dari run yang sama (serta PNG bila visual ikut dinilai).

### F. Sumber aset dan kesetiaan artwork

- Gunakan Library ChatGPT folder `/PFP Printer - Aset APK Baru` sebagai sumber kerja artwork, layout, dan aset mekanisme. Seluruh aset yang diperlukan untuk pekerjaan saat ini sudah tersedia di sana; jangan mencari sumber aset alternatif atau meminta pengguna mengulang penyediaannya. Catatan kesinambungan tetap berada di branch `project-notes`, bukan di Library. TikTok LIVE saat ini memakai `piratetok_live` 0.2.1 hanya di adapter `TikTokLiveConnector`; antrean, PrintJob, mesin cetak, dan renderer hanya menerima event internal yang sudah dinormalkan. Susun kontrak `LiveConnector` agar konektor lain kelak dapat menggantikan PirateTok dengan mengubah adapter dan pemetaan sumber, tanpa menulis ulang mesin cetak atau antrean. Aktifkan hanya satu konektor pada satu waktu; jangan membangun sistem plugin dinamis atau beberapa koneksi paralel. Penggantian konektor tetap memerlukan pemeriksaan, tes, dan umumnya APK baru.
- Aset visual yang sedang disetujui berada di Library folder `/PFP Printer - Aset APK Baru`: `PFP_Printer_Static_Background_With_Paper.png` (latar statis resmi dengan kertas dan curl menyatu), `01_crossbar.png`, `02_slider_left.png`, `03_slider_right.png`, `04_print_head.png`, serta paket `PFP_Printer_Dynamic_Transparent_v4.zip`.
- Pemetaan layout yang disetujui juga tersimpan di folder yang sama: Free/Small T1–T6 revisi v3 (PNG, GIF, JSON, bundle, dan enam PNG individual), Large+ v2, Dedication v2, GIF perbandingan, serta `README_Pemetaan_Layout_Disetujui.txt`. Seluruh template Free/Small V3 T1–T6 sudah disetujui pengguna; data pemetaan JSON v3 boleh menjadi dasar implementasi M2. Pertahankan posisi, ukuran, gap, dan geometri yang disetujui. Verifikasi APK hanya memeriksa ketepatan implementasi, bukan membuka ulang persetujuan desain.
- Video LIVE acuan ada di Library root sebagai `Screenrecorder-2026-12-10-05-44-04-957.mp4` (durasi sekitar 4 menit 26 detik).
- Gambar latar resmi menjadi dasar posisi awal. Lingkungan printer/meja/rel tetap statis; pada fase feed, kertas dan artwork kartu bergerak bersama menuju curl. Kartu berhenti tergulung di kotak oranye `MUKA CURL / LENGKUNG DEPAN`, tidak melewati batas atas kotak, dan wajib mengikuti kontur/perspektif curl secara realistis. Jangan memakai aset kertas bergerak lama tanpa audit.
- Rel kiri dan kanan adalah bagian latar statis, bukan aset bergerak. Empat aset dinamis hanya crossbar, slider kiri, slider kanan, dan printhead. Crossbar masuk ke lubang besar kedua slider dan terpasang melalui dua kuping hitam pada printhead. Crossbar+dua slider bergerak bersama mengikuti rel statis; panjang batang mengikuti jarak slider saat rakitan turun. Printhead bergerak kiri-kanan sepanjang crossbar. Peta yang disetujui: `MECHANISM_MAPPING.md` dan `MECHANISM_MAPPING_v2.json`.
- PNG dinamis v4 telah diperiksa sebagai gambar RGBA dengan transparansi alpha. Jangan menggunakan versi draft terdahulu atau menghasilkan ulang aset ini tanpa permintaan pengguna.
- Periksa dimensi, transparansi, urutan layer, ruang warna, dan geometri sebelum mengintegrasikan aset.
- Artwork, font, dan komponen mekanik yang telah disetujui untuk menjadi aset bawaan aplikasi harus dibundel dalam repository/APK setelah izin publikasi dipastikan; runtime tidak bergantung pada penyimpanan eksternal atau koneksi internet untuk memuat aset tersebut. Video pendamping berbeda: file dipilih pengguna, diimpor pada M4, dan disimpan lokal di data aplikasi; tidak dibundel sebagai video produk default. Fixture M2 dikecualikan dari APK rilis.
- Jangan gunakan Noto sebagai pilihan otomatis: pengguna sebelumnya menggantinya karena terlalu tipis dan tidak jelas ketika dicetak. APK lama yang sudah diperiksa justru membundel Roboto Serif Variable (normal + italic) dan Roboto Variable. Rekomendasi awal adalah memakai kembali dua keluarga tersebut, dengan bobot tebal untuk teks cetak; rincian dan statusnya ada di `SPEC.md` bagian audit tipografi. Ukuran minimum Gratitude 96 px tetap keputusan terpisah dari pilihan keluarga font.
- Untuk `04_large_spotlight`, pertahankan font minimum Gratitude 96 px yang sudah disetujui. Jika `min_font_size_px` dan teks `fit` dalam JSON tidak konsisten (JSON v2 saat ini menulis 96 vs `min_88`), gunakan batas numerik 96 dan selaraskan aturan fit saat normalisasi.
- Bingkai harus mempertahankan piksel dan geometri artwork asli. Jangan menggantinya dengan stroke buatan atau angka ketebalan perkiraan.
- Periksa apakah bingkai sudah ada di artwork/layer sebelum menggambar elemen tambahan agar tidak terjadi bingkai ganda.

### G. Visibilitas repository dan materi sensitif

- Pengguna telah memilih repository tetap **public** pada 31 Desember 2026. Pertahankan pilihan ini; jangan menanyakan ulang atau mengubah visibilitas tanpa instruksi baru.
- Sebelum menyalin aset dari Library ke repository/APK, pastikan aset tersebut memang boleh dipublikasikan. Aset yang jelas merupakan materi milik/pasokan pengguna dapat dipakai sesuai izin pengguna; jika ada tanda bahwa aset milik pihak ketiga atau dibatasi lisensinya, periksa dan minta konfirmasi sebelum memasukkannya.
- Jangan pernah commit keystore, file signing privat, password, token, API key, atau kredensial. Jangan menaruhnya di source, catatan, log, atau artifact publik.
- Jika signing secret kelak diperlukan untuk build, gunakan penyimpanan secret yang sesuai hanya setelah pengguna menyetujui alur rilisnya; jangan membuat workflow atau secret setup sekadar untuk persiapan.

### H. Proporsi tampilan aplikasi

- Ikuti susunan dan proporsi pada screenshot referensi yang diberikan pengguna: header aplikasi di bagian atas, area visual printer sebagai bagian utama dan terbesar, area video pendamping berformat 16:9 di bawahnya, lalu area kontrol di bagian bawah.
- Jam, ikon notifikasi, baterai, sinyal, dan ikon sistem di paling atas adalah tampilan Android, bukan elemen aplikasi. Jangan menggambarnya ulang di dalam aplikasi.
- Judul PFP PRINTER dan indikator hubungan/koneksi di header adalah bagian aplikasi.
- Tombol "Simulasikan Gift Large" pada screenshot hanya alat pengujian sementara, bukan tombol final yang wajib dipertahankan. Teks pesan kegagalan di sebelahnya juga merupakan pesan pengujian, bukan tampilan produksi.
- Jangan menggunakan ukuran piksel screenshot sebagai ukuran tetap. Pertahankan perbandingan tinggi, lebar, dan posisi antarbagian secara responsif pada ukuran layar Android yang berbeda.
- Jangan mendesain ulang susunan layar tanpa persetujuan pengguna. Bila fungsi atau isi area video pendamping belum jelas dari aset/referensi, periksa dahulu atau tanyakan sebelum mengubahnya.

### I. Video pendamping dan suara printer

- Area video pendamping berada di bawah area printer, rasio 16:9. Saat idle video default berulang; saat gift diproses video mengikuti pekerjaan aktif; setelah selesai kembali ke default.
- Pemetaan utama video pendamping telah disetujui berdasarkan tier gift: Small, Large, Very Large, dan Super. Jangan meminta persetujuan ulang untuk dasar pemetaan ini.
- Persetujuan tier tidak menentukan file video mana, waktu pergantian, perlakuan beberapa gift menunggu, atau suara asli video.
- Suara printer harus natural dan sinkron terhadap fase gerakan: printhead, proses cetak, slider/rel; suara kertas hanya bila ada sumber yang tepat dan sesuai keputusan.
- Video pendamping dan efek suara printer adalah dua sumber berbeda. Audio bawaan rekaman referensi tidak otomatis layak menjadi efek printer.
- Media harus ringan: satu pemutar aktif, satu pengelola suara sederhana, tidak memproses media setiap frame, dan tidak memuat seluruh koleksi ke memori.
- Status aset, keputusan yang sudah disetujui, dan pertanyaan yang masih terbuka tercantum di CURRENT_STATE.md. Chat/tugas berikutnya yang menangani media harus memeriksa isi file aktual sebelum memilihnya.

## Alur kerja sederhana untuk setiap rangkaian perubahan

1. **Periksa:** baca kode, aset, keputusan terdahulu, dan bukti masalah.
2. **Rencanakan:** tentukan satu perubahan terpadu dan cara membuktikan hasilnya.
3. **Implementasikan:** pilih solusi paling ringan dan paling mudah dipelihara.
4. **Verifikasi:** jalankan pemeriksaan lokal dan tes yang relevan.
5. **CI bila diperlukan:** setelah preflight source dan workflow lolos, gunakan satu run Actions bila itu jalur yang tersedia/tepat; jangan gunakan run untuk mencari kesalahan yang bisa dicegah sebelumnya.
6. **Serahkan hasil:** APK untuk setiap penilaian visual yang membutuhkan pengguna, ditambah ringkasan temuan dan hasil pemeriksaan.
7. **Catat:** perbarui hanya dokumen yang memang berubah.

## Aturan pembaruan catatan

- `CURRENT_STATE.md`: perbarui setelah ada kemajuan nyata, perubahan status, hasil pengujian penting, atau blocker.
- `DECISION_LOG.md`: tambahkan hanya keputusan, hasil eksperimen, atau pendekatan yang harus diingat.
- `SPEC.md`: ubah hanya jika kebutuhan produk atau metode teknis yang disepakati berubah.
- `START_HERE.md`: ubah hanya jika aturan kerja tetap berubah.
- Jangan membuat catatan harian, daftar klik, atau laporan panjang yang tidak membantu sesi berikutnya.

Setelah perubahan dokumentasi, periksa kembali isi branch `project-notes`. Jangan menyatakan catatan sinkron jika penulisan atau verifikasi salah satu file gagal.

## Prinsip akhir

Bangun aplikasi yang realistis, ringan, stabil, dan mudah dikembangkan. Pilih solusi sederhana yang bisa benar-benar diterapkan dan diuji. Jika suatu pendekatan ternyata terlalu rumit, mahal, berat, atau tidak terbukti bekerja, hentikan dan cari alternatif yang lebih sederhana sebelum memperluas implementasi.


---

## Aturan bisnis antrean dan disiplin milestone

Aturan produk tidak boleh berhenti pada konsep "satu queue". Implementasi wajib mengikuti aturan rinci pada bagian "Gift, coin, dan antrean cetak" di `SPEC.md`.

Aturan yang sudah dipastikan pengguna:
- Gift bernilai koin lebih besar harus mendapat prioritas cetak lebih tinggi daripada gift bernilai lebih kecil.
- Antrean tetap memakai satu queue dan satu consumer; prioritas tidak boleh dibuat dengan membuka consumer paralel.
- Nilai ambang koin dan mapping gift harus berasal dari tabel/ketentuan yang diverifikasi, bukan angka tebakan.
- Event yang sama tidak boleh menghasilkan cetakan ganda.

Urutan resmi yang disetujui pengguna adalah M1 → M2 → M3 → M4 → M5 → M6 dengan batas kerja dan hubungan antar-tahap pada `SPEC.md`. Jangan melompat milestone atau mengerjakan ulang bagian yang sudah diselesaikan tahap sebelumnya. Setiap chat harus memakai roadmap ini dan status aktual pada `CURRENT_STATE.md`.

### Aturan agar pekerjaan tidak dipecah berlebihan

- Jangan mengubah setiap fungsi, kelas, atau file menjadi task/milestone sendiri.
- Kelompokkan pekerjaan yang saling bergantung menjadi satu rangkaian implementasi yang koheren dan dapat diuji.
- Dalam satu milestone, kerjakan sekaligus bagian-bagian yang secara teknis saling membutuhkan, lalu evaluasi dengan kriteria milestone.
- Pecah hanya bila ada batas nyata: dependensi belum tersedia, hasil visual perlu persetujuan pengguna, risiko regresi tinggi, atau suatu tahap memang harus dibuktikan sebelum tahap berikutnya.
- Jangan berhenti di tengah rangkaian hanya untuk membuat laporan status. Lanjutkan sampai deliverable dan gerbang milestone tercapai selama masih aman dan dapat diverifikasi.
- Satu milestone boleh terdiri dari beberapa commit yang bermakna, tetapi jumlah commit bukan ukuran kemajuan.
- Setelah milestone diterima, baru pindah fokus ke milestone berikutnya. Jangan membuka banyak milestone sekaligus.

Saat memulai chat, baca status milestone aktif dari `CURRENT_STATE.md`. Jangan meminta pengguna mengulang roadmap atau aturan yang sudah ditulis.


## Protokol wajib konfirmasi saat tidak yakin

Aturan ini berasal langsung dari pengguna dan wajib diikuti setiap chat.

1. Jika chat bingung, tidak yakin, menemukan dua kemungkinan makna, atau tidak memiliki bukti yang cukup, jangan memilih sendiri. Setelah memeriksa catatan, kode, aset, dan bukti yang tersedia, wajib minta konfirmasi pengguna sebelum mengambil keputusan pada bagian tersebut.
2. Sebelum bertanya, baca catatan, periksa repository/aset/bukti yang tersedia, dan gunakan informasi yang sudah diberikan pengguna. Jangan bertanya ulang untuk hal yang sudah jelas atau sudah dijawab.
3. Hentikan hanya bagian pekerjaan yang terdampak ketidakpastian; bagian lain yang tidak bergantung padanya boleh diteruskan. Jangan meneruskan bagian yang belum jelas dengan asumsi atau nilai sementara.
4. Ajukan satu pertanyaan langsung yang paling penting dengan pilihan sederhana bila memang membantu. Jelaskan akibat dari pilihan tersebut menggunakan bahasa sehari-hari.
5. Jangan menganggap diam, jawaban untuk topik lain, atau persetujuan umum sebagai persetujuan terhadap perubahan desain/aturan bisnis yang belum dibahas.
6. Untuk keputusan implementasi rutin yang sudah jelas dibatasi SPEC dan tidak mengubah hasil/perilaku, gunakan metode paling sederhana yang terbukti. Bila masih ragu apakah pilihan itu sesuai SPEC, wajib konfirmasi sebelum menerapkannya.
7. Jika ada beberapa pendekatan yang secara material berbeda, jelaskan perbedaan dan rekomendasi teknisnya, lalu minta konfirmasi. Jangan memilih diam-diam hanya agar pekerjaan terlihat maju.

## Template prompt untuk chat baru atau chat yang terputus

Salin prompt berikut untuk melanjutkan proyek ini. Prompt berlaku untuk chat baru maupun chat yang terputus; selalu periksa repository dan artefak aktual sebelum bekerja.

~~~text
Lanjutkan proyek PFP Printer Android dari kondisi repository terbaru. Jangan memulai ulang proyek, jangan mengulang M1, jangan membuat ulang fondasi M2, dan jangan mengulang kesalahan/run yang sudah tercatat. Kerjakan langsung bagian berikutnya yang memang dapat dilakukan, tetapi jangan melewati gerbang persetujuan pengguna.

REPOSITORY RESMI
https://github.com/yogaadiari-sys/Printer-Live

BRANCH
- main: baseline source aplikasi M1.
- m2/engine-player-foundation-20270101: branch implementasi M2.
- project-notes: sumber kebenaran catatan, SPEC, keputusan, status dan handoff.

WAJIB DI AWAL
1. Periksa HEAD ketiga branch langsung dari GitHub. SHA di prompt ini hanya snapshot dan wajib diverifikasi ulang.
2. Baca project-notes/START_HERE.md, CURRENT_STATE.md, bagian relevan SPEC.md, DECISION_LOG.md, MECHANISM_MAPPING.md, dan MECHANISM_MAPPING_v2.json.
3. Periksa README pada main dan branch M2, workflow .github/workflows/dart-core-validation.yml, seluruh perubahan source/test M2 sejak checkpoint, hasil Actions terbaru, serta artifact Run #53.
4. Jangan mengandalkan ingatan chat bila repository menunjukkan keadaan berbeda. Jangan menanyakan ulang keputusan yang sudah tertulis dan disetujui.

CHECKPOINT TERAKHIR YANG SUDAH DIVERIFIKASI (2 JANUARI 2027)
- M1 selesai dan tidak perlu diulang.
- M1 source baseline: `953b2aeb3d39ddf4deb386b5b65958fe7594072d` pada `main`.
- M2 HEAD setelah README/docs sync: `40c493bc9db722150f525aff672908ae596ce8da`. Source/test tree yang sudah diformat dan divalidasi Run #53: `2b2c87e4eb12b31543f365f11bbec9661e2f3532`. Verifikasi HEAD aktual sebelum memakai SHA ini.
- Run #51 dan #52 gagal pada analyzer akibat kesalahan tes preview yang belum diperiksa dengan benar; jangan mengulang eksperimen tersebut.
- Run #53 ID 53171363760, SHA pemicu 1c76e81c3cde6fbad6103f2888f7cfb4f9922516: formatter PASS, Flutter analyzer PASS, 23 tes Flutter PASS. Format yang divalidasi disinkronkan ke source/test tree 2b2c87e4eb12b31543f365f11bbec9661e2f3532.
- Artifact: pfp-m2-visual-previews-53, ID 18413843545, 18.637.772 byte. Berisi 15 PNG full scene 1536×1624 (Free/Small T1–T6, Large+ 04–09, Dedication 10–12), contact sheet 1536×2707, dan README. Run/artifact: https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53171363760.
- BUILD_APK=false. APK tidak dibuat. Run #53 hanya membuktikan format/analyzer/tes dan menghasilkan preview statis; tidak membuktikan gerakan, audio, performa, atau uji HP.
- Komposisi statis Run #53 telah DITERIMA pengguna pada 2 Januari 2027. Penerimaan ini tidak mencakup gerakan, audio, performa, atau uji perangkat.

LANGKAH PERTAMA CHAT INI
1. Mulai sesi khusus rancangan Task 1 saja; jangan mengulang klarifikasi lima scan karena sudah dikonfirmasi.
2. Selesaikan desain foto lima scan, tulisan nama yang sedikit tersendat, bingkai terakhir, return printhead ke standby, serta feed kertas/kartu hingga posisi akhir curl.
3. Pastikan batas akhir kartu: diam di dalam kotak oranye `MUKA CURL / LENGKUNG DEPAN`, tidak melewati batas oranye atas, dan mengikuti kontur/perspektif curl secara realistis.
4. Jangan coding atau menetapkan parameter sampai rancangan Task 1 disetujui eksplisit. Setiap run yang mengerjakan gerak Task 1 wajib menghasilkan APK debug; bila visual ikut dinilai, run yang sama menghasilkan PNG dan APK. Jangan membuka Task 2/3 kecuali diminta.

KEPUTUSAN DAN BATAS YANG SUDAH DISETUJUI
- Free/Small T1–T6 V3, Large+ 04–09 V2, Dedication 10–12 V2, gambar latar resmi sebagai posisi awal, lingkungan printer/meja/rel statis, feed kertas/kartu menuju curl, empat komponen mekanisme PNG v4, mapping mekanik v2 dan geometri standby tetap berlaku. Jangan membuka ulang atau mengubah geometri tanpa instruksi.
- 04_large_spotlight: artboard 1640×1500, footer 390 px, Follow baseline 1436 px, Gratitude minimum 96 px.
- Teks dinamis maksimal dua baris (Opsi A). Boleh mengecilkan hanya sampai batas minimum layout; bila tetap tidak muat, gagalkan komposisi. Jangan memotong dengan elipsis atau membiarkan teks bertumpuk.
- Komposisi artwork, avatar, frame/ring dan teks disiapkan sebelum animasi. Pertahankan satu raster siap gambar dan satu renderer; jangan decode/parse/compose ulang pada setiap frame.
- Arsitektur tetap satu PrinterEngineCanvas, satu controller/timebase/Ticker, satu PrinterStage Canvas, satu player/decoder, satu audio manager.
- Mekanik yang sudah disetujui terbatas pada geometri/anchor dan hubungan sambungan. Semua lintasan runtime, urutan fase, speed, acceleration, durasi, jeda, travel/batas, dan reveal dibuat dari nol serta dibahas dengan pengguna. APK lama, run eksperimen lama, run dari akun/repository terdahulu, dan angka pada GIF/JSON motion study tidak boleh dipakai sebagai acuan parameter runtime. Jangan menganggap SCAN/run lama disetujui.
- Jika membuat rancangan gerakan, jelaskan urutan mekanis dan reveal per kelompok kartu (Free/Small, Gift Large+, Dedication), sinkronisasi satu timebase, lampu, suara, dan kondisi standby/return. Pisahkan fakta dari opsi rancangan. Tawarkan rekomendasi teknis beserta kelemahannya, lalu minta persetujuan eksplisit sebelum coding atau mengunci angka.
- Video pendamping adalah file milik pengguna yang akan diimpor melalui Pengaturan M4; bukan konten permanen bawaan APK. Video/audio final belum tersedia. Pertahankan satu player/decoder dan satu audio manager.
- Jangan masuk M3 (queue/consumer produksi) atau M4 (UI importer video) lebih awal. commonMsgIdVerified=false tetap wajib; tidak ada Gift LIVE produksi atau auto-print.

GITHUB ACTIONS DAN DELIVERABLE
- Audit seluruh source, import/path, dependency, tes, workflow, dan jenis artifact sebelum push. Jangan gunakan Actions sebagai alat untuk menemukan kesalahan format/sintaks.
- Jangan membuat commit/run kecil berturut-turut. Gabungkan perubahan yang saling bergantung, lalu jalankan satu workflow gabungan pada satu SHA setelah preflight lengkap. Jangan ulangi tes yang sudah lulus pada source yang tidak berubah.
- Perubahan README saja dan dokumentasi di project-notes tidak memerlukan Actions.
- Setiap run implementasi/perbaikan/validasi gerakan Task 1 wajib menghasilkan APK debug installable pada run yang sama untuk uji langsung pengguna. APK mencakup gerakan Task 1, return printhead, serta feed/kartu sampai curl. Untuk Task 2/3 dan penilaian gerak/audio lainnya, APK wajib pada run yang sama ketika evaluasi perangkat diminta. Jika visual turut dinilai, hasilkan PNG preview dan APK pada run yang sama.
- Penilaian visual statis wajib PNG preview aktual dari renderer. Tes otomatis lulus tidak berarti desain diterima.
- APK build normal tetap OFF (BUILD_APK=false) sampai tahap uji perangkat membutuhkan APK. Jangan membangun APK untuk sekadar menilai komposisi statis.
- Setelah perubahan stabil, perbarui CURRENT_STATE/DECISION_LOG/README dan template handoff. Verifikasi semua file yang ditulis kembali dari GitHub. Jangan menyebut handoff selesai sebelum HEAD dan isi catatan diverifikasi.

PRINSIP KERJA
- Bahasa Indonesia sederhana; jelaskan temuan dan risiko secara langsung.
- Pengguna memakai Android dan tidak diminta melakukan terminal/Git manual.
- Jangan mengulang pertanyaan yang sudah dijawab atau pekerjaan yang sudah tersimpan.
- Bila ada ketidakpastian material, periksa dulu semua sumber. Tanyakan hanya hal yang benar-benar belum diputuskan.
- Jangan mengimplementasikan gerakan sampai rancangan gerak telah disetujui pengguna.
~~~

## Prosedur kesinambungan dan handoff antarchat

### Saat memulai setiap chat

- Baca branch/head aktual dari GitHub; jangan menganggap ingatan chat lebih benar daripada repository.
- Ikuti urutan wajib baca di atas.
- Catat milestone aktif dan satu langkah berikutnya dari `CURRENT_STATE.md`.
- Bedakan keputusan yang sudah disetujui dengan hal yang masih terbuka; jangan menanyakan ulang keputusan yang sudah disetujui.
- Periksa apakah ada perubahan terbaru di repository sejak sesi sebelumnya.
- Setelah pemeriksaan awal, jelaskan kepada pengguna dengan bahasa sederhana titik terakhir proyek dan pekerjaan yang akan dilanjutkan.
- Jika pengguna hanya meminta proyek dilanjutkan dan tidak memberi pekerjaan baru, langsung kerjakan langkah berikutnya yang tertulis di `CURRENT_STATE.md` selama tidak ada keputusan material yang menunggu pengguna.
- Jangan mulai ulang pekerjaan yang sudah tersimpan dan terverifikasi.

### Selama pekerjaan

- Simpan perubahan yang sudah menjadi satu batch koheren dan cukup stabil ke branch aplikasi. Hindari commit untuk setiap edit kecil.
- Jika sesi panjang atau mendekati batas chat, buat checkpoint setelah batch yang stabil; tulis dengan jujur apakah batch sudah lengkap, parsial, atau belum diuji.
- Jangan mengandalkan perubahan yang hanya ada di konteks percakapan atau belum tersimpan di GitHub.
- Jangan menggabungkan pekerjaan yang gagal/merusak ke status diterima. Simpan kode yang belum aman di area kerja terpisah bila diperlukan.

### Sebelum mengakhiri sesi atau berpindah chat

- Pastikan perubahan kode yang ingin dipertahankan sudah tersimpan pada branch yang tepat.
- Perbarui `CURRENT_STATE.md` dengan milestone, status pekerjaan, branch dan HEAD/commit aktual, file utama yang berubah, tes yang benar-benar dijalankan, APK yang benar-benar tersedia beserta hasil uji, blocker, dan satu langkah berikutnya.
- Tambahkan `DECISION_LOG.md` hanya untuk keputusan penting yang diterima/ditolak atau pelajaran baru.
- Perbarui `SPEC.md` hanya bila persyaratan/metode yang disetujui berubah.
- Perbarui `START_HERE.md` hanya bila aturan tetap berubah.
- Baca ulang file yang diperbarui dari GitHub untuk memastikan commit berhasil. Jangan menyatakan handoff selesai sebelum verifikasi ini.
- Jika pekerjaan belum selesai, tandai statusnya sebagai IN PROGRESS/BLOCKED/NOT TESTED; jangan menyebut selesai.
- Tulis satu langkah berikutnya yang paling berguna dan daftar singkat keputusan yang masih menunggu pengguna. Jangan membuat daftar tugas kecil-kecil.
- Chat berikutnya harus bisa melanjutkan dari repository tanpa meminta pengguna menjelaskan ulang riwayat.

### Bila chat terputus mendadak

Checkpoint terakhir yang sudah tersimpan di GitHub menjadi dasar kelanjutan. Chat berikutnya harus:
1. membaca CURRENT_STATE;
2. memeriksa HEAD dan perubahan terbaru;
3. memeriksa apakah ada output/test yang disebutkan namun belum tersedia;
4. melanjutkan langkah berikutnya yang tercatat, bukan mengulang dari awal.

Jika perubahan terakhir belum tersimpan, jangan mengklaim perubahan tersebut ada. Rekonstruksi hanya dari bukti yang tersedia dan minta bantuan pengguna hanya untuk bagian yang benar-benar hilang.
