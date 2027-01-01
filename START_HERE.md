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
7. Periksa source code dan aset aktual yang menjadi dasar perubahan. Catatan tidak menggantikan pemeriksaan implementasi.

Jika branch `project-notes` atau repository tidak dapat dibaca, jangan menebak kondisi proyek dan jangan membuat perubahan berisiko. Jelaskan hambatan yang benar-benar ditemukan. Jangan meminta pengguna mengulang informasi yang sudah ada di catatan.

**Aturan kesinambungan utama:** `CURRENT_STATE.md` adalah titik sambung utama antar-chat. Setiap chat baru harus mengetahui dari sana apa yang sudah selesai, apa yang belum selesai, keputusan yang sudah disetujui, hal yang masih menunggu jawaban, dan satu langkah berikutnya. Memori percakapan hanya membantu; jangan menjadikannya pengganti kondisi GitHub yang terbaru.

## Titik sambung aktif — komposer M2 ditambahkan, Run #50 gagal pada tes (1 Januari 2027)

- Repository: yogaadiari-sys/Printer-Live; branch aplikasi main; branch kerja M2 m2/engine-player-foundation-20270101; branch dokumentasi project-notes.
- HEAD main saat sinkronisasi: 65cc778c29ebfe55ba43872d269cc52df378eec8 (commit README saja); baseline source aplikasi M1 tetap 953b2aeb3d39ddf4deb386b5b65958fe7594072d. HEAD M2: 749953bbf071e8a5a614c26009a743a22d4bea3c (commit README saja); baseline source implementasi M2 tetap ccf5c3f6137c189b0d9a7c51916e37564ef6b243. HEAD project-notes selalu baca langsung.
- M1 selesai. Jangan mengulang audit M1, audit/pengadaan aset, atau fondasi engine M2.
- Satu jalur M2 sudah ada: PrinterEngineCanvas menggunakan kembali satu SingleTickerPrintController dan satu PrinterStage Canvas. Tes engine sebelumnya (Run #47) lulus untuk penggantian SyntheticPrintJob Free lalu Gift Large pada controller/Ticker yang sama.
- Komposer artwork baru berada di app/lib/engine/printer_artwork_composer.dart; tesnya di app/test/engine/printer_artwork_composer_test.dart. Komposer menyiapkan raster transparan 1536×1536 untuk lembar Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Avatar dinamis, nama, Gratitude/Follow, headline, pesan, dan penerima dimasukkan sebelum animasi.
- Komposer memakai WebP ornament, JSON master, serta quad V3/V2 yang disetujui. Frame/ring/separator menggunakan geometri dan warna master. Proyeksi dan komposisi tidak dilakukan saat paint per frame. Slot lembar diproses berurutan untuk membatasi puncak RAM.
- Pengguna sudah memilih maksimum dua baris untuk teks (Opsi A). Atur jarak dengan metrik tinggi huruf dan sela proporsional; jika tetap tak muat pada batas minimum layout, gagalkan komposisi daripada tumpang tindih. Jangan mengubah posisi, ukuran, atau batas minimum layout yang disetujui.
- Actions Run #50 (ID 53167372074) pada SHA ccf5c3f6137c189b0d9a7c51916e37564ef6b243: formatter PASS dan Flutter analyzer PASS; Flutter tests FAILED, 19 passed / 3 failed. Dua kegagalan adalah fixture nama terlalu panjang untuk batas dua baris pada minimum 66 px dan 68 px (komposer menolak dengan benar); satu tes integrasi Canvas timeout setelah 10 menit. BUILD_APK=false, build/upload dilewati, 0 preview dan 0 APK. Periksa log sebelum memperbaiki; jangan menurunkan batas font atau menganggap hasil visual diterima.
- BUILD_APK=false; tidak ada build APK, artifact, atau uji visual/perangkat dari batch ini. APK hanya dibuat bila dibutuhkan untuk evaluasi visual sesuai workflow.
- Tidak ada perubahan pada motion resolver, posisi dinamis, timeline produksi, atau parameter gerak. Semua gerak harus dirancang dari nol, dijelaskan, dan mendapat persetujuan eksplisit pengguna sebelum coding.
- Aset yang sudah disetujui tetap: Free/Small T1–T6 V3, Large+ V2, Dedication V2, latar statis resmi, empat komponen mekanisme PNG v4, mapping aktif hanya MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json. Kertas/curl/rel statis.
- Roboto Variable dan Roboto Serif Variable serta lisensi tersedia; bobot/axis final belum dikunci.
- Video pendamping dan suara printer final belum tersedia; bukan blocker. Pertahankan satu player/decoder dan satu audio manager.
- Gunakan satu SyntheticPrintJob untuk M2. Jangan membuat queue/consumer M3 atau UI importer M4. commonMsgIdVerified=false tetap wajib; jangan aktifkan Gift LIVE produksi atau auto-print.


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
- Sasaran performa adalah **pemakaian RAM/CPU serendah mungkin tanpa menurunkan kualitas visual, kejernihan artwork, ketepatan gerakan, atau kelancaran cetak**. Jangan mengecilkan raster, mengurangi detail, memperpendek fase, atau menurunkan kualitas hanya demi angka RAM yang lebih kecil.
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

**Penerapan pada pekerjaan aktif:** komposisi artwork M2 memerlukan penilaian visual, sehingga validasi komposer berikutnya yang disiapkan untuk persetujuan visual wajib menghasilkan PNG preview adegan printer/kertas beserta variasi template relevan. Run #50 dibuat sebelum aturan ini dicatat dan tidak menghasilkan preview; hasil tes otomatisnya tidak dapat dianggap sebagai penerimaan visual. Gerakan/audio M2 nantinya wajib menghasilkan APK uji pada run yang sama saat penilaian perangkat dibutuhkan.

### F. Sumber aset dan kesetiaan artwork

- Gunakan Library ChatGPT folder `/PFP Printer - Aset APK Baru` sebagai sumber kerja artwork, layout, dan aset mekanisme. Seluruh aset yang diperlukan untuk pekerjaan saat ini sudah tersedia di sana; jangan mencari sumber aset alternatif atau meminta pengguna mengulang penyediaannya. Catatan kesinambungan tetap berada di branch `project-notes`, bukan di Library. TikTok LIVE saat ini memakai `piratetok_live` 0.2.1 hanya di adapter `TikTokLiveConnector`; antrean, PrintJob, mesin cetak, dan renderer hanya menerima event internal yang sudah dinormalkan. Susun kontrak `LiveConnector` agar konektor lain kelak dapat menggantikan PirateTok dengan mengubah adapter dan pemetaan sumber, tanpa menulis ulang mesin cetak atau antrean. Aktifkan hanya satu konektor pada satu waktu; jangan membangun sistem plugin dinamis atau beberapa koneksi paralel. Penggantian konektor tetap memerlukan pemeriksaan, tes, dan umumnya APK baru.
- Aset visual yang sedang disetujui berada di Library folder `/PFP Printer - Aset APK Baru`: `PFP_Printer_Static_Background_With_Paper.png` (latar statis resmi dengan kertas dan curl menyatu), `01_crossbar.png`, `02_slider_left.png`, `03_slider_right.png`, `04_print_head.png`, serta paket `PFP_Printer_Dynamic_Transparent_v4.zip`.
- Pemetaan layout yang disetujui juga tersimpan di folder yang sama: Free/Small T1–T6 revisi v3 (PNG, GIF, JSON, bundle, dan enam PNG individual), Large+ v2, Dedication v2, GIF perbandingan, serta `README_Pemetaan_Layout_Disetujui.txt`. Seluruh template Free/Small V3 T1–T6 sudah disetujui pengguna; data pemetaan JSON v3 boleh menjadi dasar implementasi M2. Pertahankan posisi, ukuran, gap, dan geometri yang disetujui. Verifikasi APK hanya memeriksa ketepatan implementasi, bukan membuka ulang persetujuan desain.
- Video LIVE acuan ada di Library root sebagai `Screenrecorder-2026-12-10-05-44-04-957.mp4` (durasi sekitar 4 menit 26 detik).
- Kertas adalah bagian gambar latar statis resmi. Jangan membuat/menjalankan animasi kertas atau memakai aset kertas bergerak terdahulu.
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

Salin prompt berikut untuk melanjutkan pekerjaan dari kondisi repository terbaru. Prompt ini berlaku untuk chat baru maupun chat yang terputus; repository tetap sumber kebenaran utama.

~~~text
Lanjutkan pekerjaan proyek PFP Printer Android dari kondisi repository yang sekarang. Jangan memulai ulang proyek, jangan mengulang M1, dan jangan membuat ulang fondasi M2 yang sudah tersimpan. Kerjakan langsung sampai ada hasil terverifikasi; jangan berhenti pada rencana atau status tanpa mengerjakan bagian yang dapat dilakukan.

REPOSITORY RESMI
https://github.com/yogaadiari-sys/Printer-Live

Branch:
- main = baseline aplikasi M1.
- m2/engine-player-foundation-20270101 = branch kerja implementasi M2.
- project-notes = sumber catatan, SPEC, keputusan, status, dan handoff.

WAJIB SEBELUM MENGUBAH APA PUN
1. Periksa HEAD dan status terbaru branch main, m2/engine-player-foundation-20270101, dan project-notes langsung di GitHub. SHA di bawah hanya snapshot handoff dan harus diverifikasi ulang.
2. Baca project-notes/START_HERE.md, CURRENT_STATE.md, bagian relevan SPEC.md, dan bagian terbaru DECISION_LOG.md.
3. Periksa workflow .github/workflows/dart-core-validation.yml, BUILD_APK, seluruh diff/commit M2, source, test, aset, dan hasil Actions terbaru. Pastikan file/fitur yang diperlukan memang belum ada sebelum membuatnya.
4. Untuk mekanisme printer, baca MECHANISM_MAPPING.md dan MECHANISM_MAPPING_v2.json. Jangan memakai MECHANISM_MAPPING_v1.json.
5. Gunakan repository sebagai sumber kebenaran, bukan ingatan chat. Jangan meminta pengguna mengulang keputusan yang sudah tercatat.

SNAPSHOT TERAKHIR YANG SUDAH DIVERIFIKASI (1 JANUARI 2027)
- main HEAD (README-only): 65cc778c29ebfe55ba43872d269cc52df378eec8; source M1: 953b2aeb3d39ddf4deb386b5b65958fe7594072d.
- M2 HEAD (README-only): 749953bbf071e8a5a614c26009a743a22d4bea3c; source M2: ccf5c3f6137c189b0d9a7c51916e37564ef6b243.
- project-notes: baca HEAD terbaru langsung dari GitHub.
- M1 selesai. M2 aktif, belum digabung ke main.
- M2 sudah memiliki PrinterEngineCanvas yang menghubungkan satu SingleTickerPrintController/timebase/Ticker ke satu PrinterStage Canvas; SyntheticPrintJob; RuntimeAssetArchive; satu bridge Media3 ExoPlayer; satu pengelola audio; font Roboto Variable dan Roboto Serif Variable berlisensi; serta bundle runtime 32 aset.
- Komposer baru sudah ada: app/lib/engine/printer_artwork_composer.dart; tes: app/test/engine/printer_artwork_composer_test.dart. Komposer menyusun raster transparan 1536×1536 untuk Free/Small T1–T6, Gift Large+ 04–09, dan Dedication 10–12. Raster diteruskan ke PrinterStageFrame.preparedArtworkLayer. Ini komposisi statis; gerak/reveal produksi belum dibuat.
- Run #47 lulus untuk reuse satu Canvas/controller/Ticker pada dua SyntheticPrintJob berurutan. Jangan mengulang tes M1/Run #47 bila source yang diuji tidak berubah.
- Run #50 (ID 53167372074, SHA ccf5c3f6137c189b0d9a7c51916e37564ef6b243) selesai FAILURE: formatter PASS, Flutter analyzer PASS, tes 19 PASS / 3 FAIL. Dua kegagalan adalah fixture nama contoh yang tidak muat dalam dua baris pada minimum font 66 px (Free/Small) dan 68 px (Large+); komposer menolak secara benar. Satu tes integrasi 'one SyntheticPrintJob hands its prepared raster to the existing Canvas stage' timeout setelah 10 menit. Penyebab timeout belum diketahui. Build dan upload APK dilewati; artifact 0; tidak ada PNG preview atau APK. Run #50 bukan penerimaan visual.
- Workflow M2 terakhir yang diperiksa memakai BUILD_APK='false' dan belum mempunyai langkah ekspor preview PNG. Jangan jalankan test-only run berikutnya untuk pekerjaan yang memerlukan tinjauan visual sebelum pipeline preview disiapkan.

KEPUTUSAN YANG SUDAH DISETUJUI — JANGAN DITANYAKAN ULANG
- Free/Small T1–T6 V3, Large+ V2, dan Dedication V2 disetujui. Pertahankan posisi, ukuran, gap, quad, dan geometri. Jangan revisi desain tanpa instruksi.
- 04_large_spotlight: artboard 1640×1500, footer 390 px, Follow baseline 1436 px, Gratitude minimum 96 px.
- Gunakan latar printer/kertas resmi dan empat PNG mekanisme v4. Kertas, curl, dan rel statis. Mapping aktif hanya MECHANISM_MAPPING.md + MECHANISM_MAPPING_v2.json.
- Opsi A disetujui untuk teks dinamis: maksimal dua baris. Ukur metrik teks dan atur jarak proporsional agar tidak dempet/bertumpuk. Boleh mengecilkan font hanya sampai minimum layout. Jika tidak muat, gagalkan komposisi; jangan potong dengan elipsis dan jangan menurunkan minimum font. Fixture uji yang terlalu panjang harus diperbaiki, bukan aturan layout.
- Avatar dinamis, nama, Gratitude/Follow, headline, pesan Dedication, dan penerima dikomposisikan sebelum animasi. Pertahankan satu raster siap gambar dan renderer tunggal; jangan decode, baca JSON, atau merakit ulang artwork setiap frame.
- Semua gerak—lintasan, urutan fase, speed, acceleration, durasi, jeda, travel, batas, serta reveal—harus dirancang dari nol dan mendapat persetujuan eksplisit pengguna sebelum implementasi. Jangan mengambil parameter dari run/akun lama atau GIF studi.
- Satu player/decoder, satu audio manager. Video pendamping adalah file pengguna yang akan diimpor melalui Pengaturan M4; bukan konten permanen yang dibundel. Belum ada video pendamping/audio printer final; bukan alasan menghentikan fondasi.
- Jangan masuk M3 (queue/consumer produksi) atau M4 (UI importer/catalog) sebelum urutannya. commonMsgIdVerified=false harus tetap; jangan aktifkan Gift LIVE produksi atau auto-print.

ATURAN DELIVERABLE MUTLAK — BERLAKU UNTUK SEMUA CHAT/RUN/MILESTONE
- Bila pekerjaan/run memerlukan penilaian visual, run yang sama WAJIB menghasilkan preview PNG aktual yang dapat dibuka/diunduh pengguna. Untuk penempatan artwork, tampilkan adegan printer dan kertas utuh dengan artwork pada posisi sebenarnya; raster transparan saja bukan preview yang cukup. Sertakan semua variasi relevan dari pekerjaan yang diubah.
- Bila pekerjaan/run memerlukan penilaian gerakan atau audio di perangkat, run yang sama WAJIB menghasilkan APK debug yang dapat dipasang dan diuji. GIF/video gerakan aktual boleh menjadi bukti tambahan, bukan pengganti APK.
- Bila visual dan gerakan/audio sama-sama perlu dinilai, run yang sama WAJIB menghasilkan PNG preview DAN APK.
- Semua artifact harus berasal dari SHA source yang sama, dihasilkan dan diunggah oleh workflow, diperiksa benar-benar tersedia/dapat diunduh, lalu diberikan melalui tautan file langsung.
- Tes, formatter, analyzer, atau status CI sukses tidak menggantikan preview/APK dan tidak berarti pengguna sudah menerima hasil visual/gerakan/audio.
- Tentukan deliverable di preflight. Bila workflow belum mendukungnya, siapkan/audit workflow dahulu sebelum run. Tetap hemat Actions dengan satu batch koheren; jangan membuat APK untuk edit kecil yang tidak perlu uji perangkat.
- Saat visual statis saja yang dinilai, wajib PNG preview; APK tidak menggantikan preview. Saat gerakan/audio dinilai, wajib APK.

PEKERJAAN LANJUTAN TERDEKAT
1. Audit penyebab tiga kegagalan Run #50. Ganti fixture displayName yang tidak realistis dengan isi yang muat pada batas dua baris tanpa menurunkan minimum font; pertahankan tes negatif yang membuktikan teks yang mustahil muat ditolak tanpa overlap.
2. Diagnosis timeout tes integrasi Canvas berdasarkan lifecycle widget/Ticker, await komposisi, dan test harness. Jangan menambah timeout atau mengubah pola pump secara spekulatif. Temukan penyebab sebelum memperbaiki.
3. Siapkan generator/export preview PNG aktual pada pipeline yang sama: background printer/kertas resmi + stage + artwork yang dikomposisikan. Sertakan contoh representatif semua pola Free/Small T1–T6, Large+ 04–09, dan Dedication 10–12 yang relevan, dengan data fixture jelas ditandai. Preview harus berupa hasil renderer aktual, bukan gambar buatan/placeholder atau hanya raster layer.
4. Satukan perbaikan tes dan preview ke satu batch yang koheren, audit statis lengkap, lalu satu run Actions. Run tersebut harus menghasilkan dan mengunggah PNG preview yang dapat diunduh. Tidak perlu APK untuk penilaian komposisi statis ini.
5. Setelah komposisi statis dinilai, buat rancangan gerak dari nol untuk dibahas dan disetujui pengguna sebelum menulis profil gerak/resolver. Ketika gerakan atau audio benar-benar perlu diuji di HP, run yang sama wajib membuat dan mengunggah APK debug installable; sertakan PNG juga bila visual turut dinilai.

ATURAN ACTIONS DAN KUALITAS KERJA
- Audit seluruh perubahan sebelum push/run; kumpulkan seluruh masalah yang diketahui sebelum satu run gabungan.
- Jangan membuat commit/run kecil berturut-turut untuk formatter, analyzer, dan tes. Jangan mengulang tes yang sudah lulus pada source tak berubah.
- Jangan memakai Actions sebagai formatter interaktif. Jika alat lokal tidak tersedia, lakukan audit statis dan jujur bahwa runtime belum terbukti.
- Cek run, artifact, dan log aktual sebelum menyatakan hasil. Jangan membuat klaim visual, gerakan, audio, performa, atau uji perangkat tanpa bukti yang sesuai.
- Gabungkan perubahan yang saling bergantung; hindari micro-task buatan. Jangan mengubah source main saat mengerjakan M2.
- Setelah batch stabil, simpan checkpoint GitHub dan selaraskan CURRENT_STATE/DECISION_LOG/SPEC/START_HERE/README bila relevan agar chat berikutnya tidak mengulang pekerjaan.
- Gunakan Bahasa Indonesia sederhana; jelaskan risiko dan keterbatasan secara langsung. Jangan meminta pengguna melakukan terminal/Git manual di Android.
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
